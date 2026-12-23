import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:rcu_movil_unsaac/features/auth/data/firebase_auth_error_mapper.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/entities/app_user.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/entities/auth_failure.dart';
import 'package:rcu_movil_unsaac/features/auth/domain/repositories/auth_repository.dart';

/// Implementación real de [AuthRepository] sobre Firebase Auth + Cloud Firestore.
///
/// La identidad (email/contraseña/UID) vive en Firebase Authentication, mientras
/// que los atributos institucionales (`role`, `office`, `assignedArea`) se leen
/// desde `users/{uid}` en Cloud Firestore.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    fb.FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? fb.FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final fb.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AppUser? _cachedUser;

  @override
  AppUser? get currentUser => _cachedUser;

  @override
  Stream<AppUser?> get authStateChanges {
    return _auth.authStateChanges().asyncMap((fbUser) async {
      if (fbUser == null) {
        _cachedUser = null;
        return null;
      }
      final hydrated = await _hydrateUser(fbUser);
      _cachedUser = hydrated;
      return hydrated;
    });
  }

  Future<AppUser> _hydrateUser(fb.User fbUser) async {
    try {
      final doc = await _firestore.collection('users').doc(fbUser.uid).get();
      final data = doc.data();
      return AppUser(
        uid: fbUser.uid,
        email: fbUser.email ?? '',
        displayName: (data?['displayName'] as String?) ??
            fbUser.displayName ??
            (fbUser.email?.split('@').first ?? 'Usuario UNSAAC'),
        role: UserRole.fromString(data?['role'] as String?),
        office: (data?['office'] as String?) ?? 'UNSAAC - Cusco',
        assignedArea: data?['assignedArea'] as String?,
      );
    } catch (_) {
      // Si aún no existe documento o no hay red, mantiene mínimo privilegio (requester).
      return AppUser(
        uid: fbUser.uid,
        email: fbUser.email ?? '',
        displayName: fbUser.displayName ??
            (fbUser.email?.split('@').first ?? 'Usuario UNSAAC'),
        role: UserRole.requester,
      );
    }
  }

  @override
  Future<AppUser> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final fbUser = credential.user;
      if (fbUser == null) {
        throw const AuthException(
          reason: AuthFailureReason.unknown,
          message: AuthMessages.unknown,
        );
      }
      final user = await _hydrateUser(fbUser);
      _cachedUser = user;
      return user;
    } on fb.FirebaseAuthException catch (e) {
      throw FirebaseAuthErrorMapper.fromCode(e.code);
    }
  }

  @override
  Future<AppUser> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
    required String office,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final fbUser = credential.user;
      if (fbUser == null) {
        throw const AuthException(
          reason: AuthFailureReason.unknown,
          message: AuthMessages.unknown,
        );
      }
      await fbUser.updateDisplayName(displayName.trim());

      // Regla de seguridad: toda cuenta nueva nace con rol `requester` (mínimo privilegio).
      await _firestore.collection('users').doc(fbUser.uid).set({
        'displayName': displayName.trim(),
        'email': email.trim(),
        'role': UserRole.requester.name,
        'office': office.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      final user = AppUser(
        uid: fbUser.uid,
        email: email.trim(),
        displayName: displayName.trim(),
        role: UserRole.requester,
        office: office.trim(),
      );
      _cachedUser = user;
      return user;
    } on fb.FirebaseAuthException catch (e) {
      throw FirebaseAuthErrorMapper.fromCode(e.code);
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    _cachedUser = null;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on fb.FirebaseAuthException catch (e) {
      throw FirebaseAuthErrorMapper.fromCode(e.code);
    }
  }

  @override
  Future<AppUser> updateProfile({
    required String displayName,
    required String office,
  }) async {
    final fbUser = _auth.currentUser;
    if (fbUser == null || _cachedUser == null) {
      throw const AuthException(
        reason: AuthFailureReason.userNotFound,
        message: AuthMessages.userNotFound,
      );
    }
    await fbUser.updateDisplayName(displayName.trim());
    await _firestore.collection('users').doc(fbUser.uid).set(
      {
        'displayName': displayName.trim(),
        'office': office.trim(),
      },
      SetOptions(merge: true),
    );
    _cachedUser = _cachedUser!.copyWith(
      displayName: displayName.trim(),
      office: office.trim(),
    );
    return _cachedUser!;
  }
}
