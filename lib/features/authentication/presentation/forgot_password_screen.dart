import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/core/utils/validators.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_error_mapper.dart';
import 'package:rent_management_app/features/authentication/presentation/auth_provider.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';

/// Offline password reset screen verifying the owner's hashed recovery question.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _answerController = TextEditingController();
  final _newPasswordController = TextEditingController();
  String? _recoveryQuestion;
  bool _isBusy = false;

  @override
  void dispose() {
    _emailController.dispose();
    _answerController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  Future<void> _lookupAccount() async {
    if (!(_emailFormKey.currentState?.validate() ?? false)) return;
    setState(() => _isBusy = true);
    try {
      final question = await ref
          .read(authRepositoryProvider)
          .getRecoveryQuestionForEmail(_emailController.text);
      setState(() => _recoveryQuestion = question);
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mapAuthErrorMessage(e, l10n))),
        );
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _resetPassword() async {
    if (!(_resetFormKey.currentState?.validate() ?? false)) return;
    setState(() => _isBusy = true);
    try {
      await ref.read(authRepositoryProvider).resetPasswordWithRecovery(
            email: _emailController.text,
            recoveryAnswer: _answerController.text,
            newPassword: _newPasswordController.text,
          );
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.authPasswordResetSuccess)),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mapAuthErrorMessage(e, l10n))),
        );
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.authForgotPasswordTitle)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: _recoveryQuestion == null
                  ? Form(
                      key: _emailFormKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              labelText: l10n.authEmailLabel,
                              prefixIcon: const Icon(Icons.email_outlined),
                            ),
                            validator: (v) => AppValidators.email(
                              v,
                              emptyError: l10n.valEmailEmpty,
                              invalidError: l10n.valEmailInvalid,
                            ),
                          ),
                          const SizedBox(height: 18),
                          FilledButton(
                            onPressed: _isBusy ? null : _lookupAccount,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              child: Text(l10n.authFindAccountButton),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Form(
                      key: _resetFormKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.authRecoveryQuestionLabel,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _recoveryQuestion!,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _answerController,
                            decoration: InputDecoration(
                              labelText: l10n.authRecoveryAnswerLabel,
                            ),
                            validator: (v) => AppValidators.requiredField(
                              v,
                              l10n.valRequired,
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _newPasswordController,
                            obscureText: true,
                            decoration: InputDecoration(
                              labelText: l10n.authNewPasswordLabel,
                            ),
                            validator: (v) => AppValidators.password(
                              v,
                              emptyError: l10n.valPasswordEmpty,
                              minLengthError: l10n.valPasswordMinLength,
                            ),
                          ),
                          const SizedBox(height: 18),
                          FilledButton(
                            onPressed: _isBusy ? null : _resetPassword,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              child: Text(l10n.authResetPasswordButton),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
