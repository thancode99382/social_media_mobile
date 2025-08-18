import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:social_media_mobile/data/models/user_model.dart';

abstract class FirebaseAuthDatasource {
  Future<void> login({required String email, required String password});

  Future<UserModel> register({
    required String email,
    required String password,
    required String username,
    required String bio,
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
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  @override
  Future<void> logout() async {
    await _auth.signOut();
  }

  @override
  Future<UserModel> register({
    required String email,
    required String password,
    required String username,
    required String bio,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user?.uid;
    if (uid == null) {
      throw StateError('Failed to create user');
    }
    final model = UserModel(
      uid: uid,
      email: email,
      username: username,
      bio: bio,
      createdAt: DateTime.now(),
    );
    await _firestore.collection('users').doc(uid).set(model.toMap());
    return model;
  }
}
