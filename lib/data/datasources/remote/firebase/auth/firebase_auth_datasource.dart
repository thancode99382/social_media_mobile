import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:social_media_mobile/core/errors/error_handler.dart';
import 'package:social_media_mobile/core/errors/exceptions.dart';
import 'package:social_media_mobile/data/models/user_model.dart';

abstract class FirebaseAuthDatasource {
  Future<void> login({required String email, required String password});

  Future<UserModel> register({
    required String email,
    required String password,
    required String username,
  });

  Future<void> logout();
}

class FirebaseAuthDatasourceImpl implements FirebaseAuthDatasource {
  final fb_auth.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  FirebaseAuthDatasourceImpl({
    fb_auth.FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? fb_auth.FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<void> login({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on fb_auth.FirebaseAuthException catch (e) {
      throw ErrorHandler.fromFirebaseAuth(e);
    } catch (e, st) {
      throw ErrorHandler.unknown(e, st);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } on fb_auth.FirebaseAuthException catch (e) {
      throw ErrorHandler.fromFirebaseAuth(e);
    } catch (e, st) {
      throw ErrorHandler.unknown(e, st);
    }
  }

  @override
  Future<UserModel> register({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = credential.user?.uid;

      print("uid>>>>>>>>>>>>>>>>>>>>>>${uid}");

      if (uid == null) {
        throw const AppException(
            code: 'no_uid', message: 'Failed to create user');
      }

      final model = UserModel(
        uid: uid,
        email: email,
        username: username,
        createdAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(uid).set(model.toMap());
      return model;
    } on fb_auth.FirebaseAuthException catch (e) {
      throw ErrorHandler.fromFirebaseAuth(e);
    } on FirebaseException catch (e) {
      throw ErrorHandler.fromFirestore(e);
    } catch (e, st) {
      throw ErrorHandler.unknown(e, st);
    }
  }
}
