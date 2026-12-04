import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rent_management_app/database/local/database_providers.dart';
import 'package:rent_management_app/features/authentication/data/auth_repository.dart';
import 'package:rent_management_app/models/owner_model.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    database: ref.watch(appDatabaseProvider),
    hasher: ref.watch(passwordHasherProvider),
    sessionStore: ref.watch(secureKeyValueStoreProvider),
  );
});

/// Manages the currently authenticated property owner's session.
class AuthNotifier extends AsyncNotifier<OwnerModel?> {
  @override
  Future<OwnerModel?> build() {
    return ref.watch(authRepositoryProvider).restoreSession();
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? recoveryQuestion,
    String? recoveryAnswer,
    String preferredLocale = 'en',
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).registerOwner(
            fullName: fullName,
            email: email,
            password: password,
            phone: phone,
            recoveryQuestion: recoveryQuestion,
            recoveryAnswer: recoveryAnswer,
            preferredLocale: preferredLocale,
          ),
    );
    if (state.hasError) {
      final err = state.error!;
      state = const AsyncData(null);
      Error.throwWithStackTrace(err, StackTrace.current);
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final owner = await ref.read(authRepositoryProvider).login(
          email: email,
          password: password,
        );
    state = AsyncData(owner);
  }

  Future<void> updateProfile({
    required String fullName,
    String? phone,
    int? defaultDueDay,
    String? preferredLocale,
  }) async {
    final current = state.value;
    if (current == null) return;
    final updated = await ref.read(authRepositoryProvider).updateProfile(
          ownerId: current.ownerId,
          fullName: fullName,
          phone: phone,
          defaultDueDay: defaultDueDay,
          preferredLocale: preferredLocale,
        );
    state = AsyncData(updated);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final current = state.value;
    if (current == null) return;
    final updated = await ref.read(authRepositoryProvider).changePassword(
          ownerId: current.ownerId,
          currentPassword: currentPassword,
          newPassword: newPassword,
        );
    state = AsyncData(updated);
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(null);
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, OwnerModel?>(
  AuthNotifier.new,
);

/// Active owner ID used to strictly isolate all property, tenant, and financial queries.
final currentOwnerIdProvider = Provider<String?>((ref) {
  return ref.watch(authProvider).value?.ownerId;
});
