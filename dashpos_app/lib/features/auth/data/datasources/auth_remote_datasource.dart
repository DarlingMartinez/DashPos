import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/auth_session_entity.dart';
import '../../domain/entities/business_entity.dart';
import '../../domain/entities/invitation_code_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../models/business_model.dart';
import '../models/invitation_code_model.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthSessionEntity?> getCurrentSession();

  Future<AuthSessionEntity> login({
    required String email,
    required String password,
  });

  Future<AuthSessionEntity> registerBusiness({
    required String businessName,
    required String email,
    required String password,
    required String displayName,
    required String currency,
    String? nit,
    String? logoUrl,
    String? primaryColor,
    String? secondaryColor,
  });

  Future<InvitationCodeEntity> validateInvitationCode(String code);

  Future<AuthSessionEntity> registerCashier({
    required InvitationCodeEntity invitationCode,
    required String displayName,
    required String email,
    required String password,
  });

  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({
    required this._firebaseAuth,
    required this._firestore,
  });

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  @override
  Future<AuthSessionEntity?> getCurrentSession() async {
    final currentUser = _firebaseAuth.currentUser;
    if (currentUser == null) {
      return null;
    }
    return _loadSessionForUser(currentUser);
  }

  @override
  Future<AuthSessionEntity> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('No fue posible iniciar sesión.');
      }
      return await _loadSessionForUser(user);
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e, isRegistration: false);
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    }
  }

  @override
  Future<AuthSessionEntity> registerBusiness({
    required String businessName,
    required String email,
    required String password,
    required String displayName,
    required String currency,
    String? nit,
    String? logoUrl,
    String? primaryColor,
    String? secondaryColor,
  }) async {
    User? createdAuthUser;
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      createdAuthUser = credential.user;
      if (createdAuthUser == null) {
        throw const AuthFailure('No fue posible crear la cuenta.');
      }

      await createdAuthUser.updateDisplayName(displayName.trim());

      final now = DateTime.now();
      final businessRef = _firestore.collection('businesses').doc();
      final businessId = businessRef.id;

      final business = BusinessModel(
        businessId: businessId,
        name: businessName.trim(),
        logoUrl: _cleanOptional(logoUrl),
        primaryColor: _cleanOptional(primaryColor),
        secondaryColor: _cleanOptional(secondaryColor),
        currency: currency.trim().isEmpty
            ? AppStrings.defaultCurrency
            : currency.trim().toUpperCase(),
        nit: _cleanOptional(nit),
        adminUserId: createdAuthUser.uid,
        cashierHistoryPeriod: CashierHistoryPeriod.day,
        createdAt: now,
      );

      final adminUser = UserModel(
        userId: createdAuthUser.uid,
        businessId: businessId,
        email: email.trim(),
        displayName: displayName.trim(),
        role: UserRole.admin,
        isActive: true,
        createdAt: now,
      );

      final batch = _firestore.batch();
      batch.set(businessRef, business.toFirestore());
      batch.set(
        businessRef.collection('users').doc(createdAuthUser.uid),
        adminUser.toFirestore(),
      );
      batch.set(
        businessRef.collection('dashboard_configs').doc('default'),
        <String, dynamic>{
          'configId': 'default',
          'businessId': businessId,
          'kpiCards': const <Map<String, dynamic>>[
            {'position': 1, 'metricType': 'TOTAL_SALES', 'customLabel': null},
            {'position': 2, 'metricType': 'NET_PROFIT', 'customLabel': null},
            {'position': 3, 'metricType': 'ROI', 'customLabel': null},
            {'position': 4, 'metricType': 'AVG_TICKET', 'customLabel': null},
          ],
          'chartSlots': const <Map<String, dynamic>>[],
          'updatedAt': Timestamp.fromDate(now),
        },
      );
      await batch.commit();

      return AuthSessionEntity(user: adminUser, business: business);
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e, isRegistration: true);
    } on FirebaseException catch (e) {
      await _rollbackCreatedAuthUser(createdAuthUser);
      throw _mapFirestoreException(e);
    } catch (e) {
      if (e is Failure) {
        rethrow;
      }
      await _rollbackCreatedAuthUser(createdAuthUser);
      throw const ServerFailure('No fue posible registrar el negocio.');
    }
  }

  @override
  Future<InvitationCodeEntity> validateInvitationCode(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.length != 8) {
      throw const AuthFailure('El código debe tener exactamente 8 caracteres.');
    }

    try {
      final snapshot = await _firestore
          .collectionGroup('invitation_codes')
          .where('code', isEqualTo: normalized)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        throw const AuthFailure('Código inválido');
      }

      final model = InvitationCodeModel.fromFirestore(snapshot.docs.first);
      if (model.status == InvitationCodeStatus.used) {
        throw const AuthFailure('Este código ya fue utilizado.');
      }

      final now = DateTime.now();
      if (model.status == InvitationCodeStatus.expired ||
          !model.expiresAt.isAfter(now)) {
        throw const AuthFailure(
          'Este código ha vencido. Solicita uno nuevo al administrador',
        );
      }

      return model;
    } on FirebaseException catch (e) {
      throw _mapFirestoreException(e);
    }
  }

  @override
  Future<AuthSessionEntity> registerCashier({
    required InvitationCodeEntity invitationCode,
    required String displayName,
    required String email,
    required String password,
  }) async {
    User? createdAuthUser;
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      createdAuthUser = credential.user;
      if (createdAuthUser == null) {
        throw const AuthFailure('No fue posible crear la cuenta del cajero.');
      }

      await createdAuthUser.updateDisplayName(displayName.trim());

      final now = DateTime.now();
      final businessRef = _firestore
          .collection('businesses')
          .doc(invitationCode.businessId);
      final codeRef =
          businessRef.collection('invitation_codes').doc(invitationCode.codeId);
      final userRef = businessRef.collection('users').doc(createdAuthUser.uid);

      final cashierUser = UserModel(
        userId: createdAuthUser.uid,
        businessId: invitationCode.businessId,
        email: email.trim(),
        displayName: displayName.trim(),
        role: UserRole.cashier,
        isActive: true,
        invitationCodeId: invitationCode.codeId,
        createdAt: now,
      );

      await _firestore.runTransaction((transaction) async {
        final codeSnapshot = await transaction.get(codeRef);
        if (!codeSnapshot.exists) {
          throw const AuthFailure('Código inválido');
        }
        final latestCode = InvitationCodeModel.fromFirestore(codeSnapshot);
        if (!latestCode.isUsableAt(DateTime.now())) {
          throw const AuthFailure(
            'Este código ha vencido. Solicita uno nuevo al administrador',
          );
        }

        transaction.set(userRef, cashierUser.toFirestore());
        transaction.update(codeRef, <String, dynamic>{
          'status': InvitationCodeStatus.used.value,
          'usedByUserId': createdAuthUser!.uid,
        });
      });

      final businessDoc = await businessRef.get();
      if (!businessDoc.exists) {
        throw const AuthFailure('Negocio asociado no encontrado.');
      }
      final business = BusinessModel.fromFirestore(businessDoc);
      return AuthSessionEntity(user: cashierUser, business: business);
    } on FirebaseAuthException catch (e) {
      throw _mapAuthException(e, isRegistration: true);
    } on FirebaseException catch (e) {
      await _rollbackCreatedAuthUser(createdAuthUser);
      throw _mapFirestoreException(e);
    } catch (e) {
      if (e is Failure) {
        await _rollbackCreatedAuthUser(createdAuthUser);
        rethrow;
      }
      await _rollbackCreatedAuthUser(createdAuthUser);
      throw const ServerFailure('Error al registrar el cajero.');
    }
  }

  @override
  Future<void> logout() => _firebaseAuth.signOut();

  Future<AuthSessionEntity> _loadSessionForUser(User firebaseUser) async {
    final tokenResult = await firebaseUser.getIdTokenResult();
    final claimBusinessId = tokenResult.claims?['businessId'] as String?;

    DocumentSnapshot<Map<String, dynamic>>? userDoc;
    if (claimBusinessId != null && claimBusinessId.isNotEmpty) {
      final directDoc = await _firestore
          .collection('businesses')
          .doc(claimBusinessId)
          .collection('users')
          .doc(firebaseUser.uid)
          .get();
      if (directDoc.exists) {
        userDoc = directDoc;
      }
    }

    if (userDoc == null) {
      final query = await _firestore
          .collectionGroup('users')
          .where('userId', isEqualTo: firebaseUser.uid)
          .limit(1)
          .get();
      if (query.docs.isEmpty) {
        await _firebaseAuth.signOut();
        throw const AuthFailure(
          'No se encontró el perfil de usuario asociado a un negocio.',
        );
      }
      userDoc = query.docs.first;
    }

    final user = UserModel.fromFirestore(userDoc);
    if (!user.isActive) {
      await _firebaseAuth.signOut();
      throw const AuthFailure(
        'Tu cuenta ha sido desactivada. Contacta al administrador',
      );
    }

    final businessDoc =
        await _firestore.collection('businesses').doc(user.businessId).get();
    if (!businessDoc.exists) {
      await _firebaseAuth.signOut();
      throw const AuthFailure('El negocio vinculado ya no existe.');
    }

    final business = BusinessModel.fromFirestore(businessDoc);
    return AuthSessionEntity(user: user, business: business);
  }

  Future<void> _rollbackCreatedAuthUser(User? user) async {
    if (user == null) {
      return;
    }
    try {
      await user.delete();
    } catch (_) {
      // Si no se puede eliminar la cuenta recién creada, cerramos sesión local.
      await _firebaseAuth.signOut();
    }
  }

  String? _cleanOptional(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }

  Failure _mapAuthException(
    FirebaseAuthException e, {
    required bool isRegistration,
  }) {
    switch (e.code) {
      case 'email-already-in-use':
        return AuthFailure(
          isRegistration
              ? 'Este correo ya tiene una cuenta'
              : 'Este correo ya está en uso',
        );
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return const AuthFailure('Correo o contraseña incorrectos');
      case 'weak-password':
        return const AuthFailure(
          'La contraseña debe tener al menos 6 caracteres.',
        );
      case 'invalid-email':
        return const AuthFailure('El formato del correo no es válido.');
      case 'user-disabled':
        return const AuthFailure(
          'Tu cuenta ha sido desactivada. Contacta al administrador',
        );
      case 'network-request-failed':
        return const NetworkFailure();
      default:
        return AuthFailure(
          e.message ?? 'Error de autenticación (${e.code}).',
        );
    }
  }

  Failure _mapFirestoreException(FirebaseException e) {
    if (e.code == 'unavailable') {
      return const NetworkFailure();
    }
    if (e.code == 'permission-denied') {
      return const AuthFailure(
        'No tienes permisos en Firestore para completar esta operación.',
      );
    }
    return ServerFailure(e.message ?? 'Error al comunicarse con Firestore.');
  }
}
