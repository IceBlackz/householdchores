import 'dart:async';
import 'package:pocketbase/pocketbase.dart';
import '../constants/app_constants.dart';
import '../models/app_user.dart';
import 'pocketbase_service.dart';

enum AuthFailure { invalidCredentials, unreachable, tooManyAttempts, other }

class AuthException implements Exception {
  const AuthException(this.failure, this.message);
  final AuthFailure failure;
  final String message;
  @override
  String toString() => message;
}

/// Singleton auth service. Uses PocketBaseService().client so auth state
/// is shared with ChoreService — never holds its own PocketBase instance.
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  PocketBase get _pb => PocketBaseService().client;

  bool get isLoggedIn => _pb.authStore.isValid;
  String? get currentUserId => _pb.authStore.record?.id;

  bool get isCurrentUserAdmin {
    final record = _pb.authStore.record;
    if (record == null) return false;
    return AppUser.fromRecord(record).isAdmin;
  }

  bool get isCurrentUserCleaner {
    final record = _pb.authStore.record;
    if (record == null) return false;
    return AppUser.fromRecord(record).hasCleanerRole;
  }

  String? get currentUserName {
    final record = _pb.authStore.record;
    if (record == null) return null;
    return AppUser.fromRecord(record).displayName;
  }

  Future<void> login(String email, String password) async {
    try {
      await _pb.collection(Collections.users).authWithPassword(email, password);
    } on ClientException catch (e) {
      if (e.statusCode == 400) {
        throw const AuthException(
          AuthFailure.invalidCredentials,
          'Incorrect email or password.',
        );
      } else if (e.statusCode == 429) {
        throw const AuthException(
          AuthFailure.tooManyAttempts,
          'Too many attempts.',
        );
      } else if (e.statusCode == 0) {
        throw const AuthException(
          AuthFailure.unreachable,
          'Cannot connect to the server.',
        );
      }
      throw AuthException(
        AuthFailure.other,
        e.response['message']?.toString() ?? e.toString(),
      );
    }
  }

  /// Renews a saved login. Returns false when the server no longer accepts it.
  /// Keeps the session when the server cannot be reached.
  Future<bool> restoreSession() async {
    if (!isLoggedIn) return false;
    final pb = _pb;
    try {
      await pb
          .collection(Collections.users)
          .authRefresh()
          .timeout(const Duration(seconds: 8));
      return true;
    } on ClientException catch (e) {
      if (e.statusCode != 401 && e.statusCode != 403 && e.statusCode != 404) {
        return true;
      }
      pb.authStore.clear();
      return false;
    } on TimeoutException {
      return true;
    }
  }

  void logout() => _pb.authStore.clear();

  AppUser? getCurrentUser() {
    final record = _pb.authStore.record;
    if (record == null) return null;
    return AppUser.fromRecord(record);
  }
}
