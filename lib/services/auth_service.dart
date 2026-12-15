import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';

/// Thrown when the user logs in but has not clicked the link in their email yet.
class EmailNotVerifiedException implements Exception {
  const EmailNotVerifiedException();
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static bool _googleReady = false;


  static const String _webClientId = '29409101877-1kc4jhululmu4v203rjaidkhlsgjqpe6.apps.googleusercontent.com';

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  bool get isEmailVerified => _auth.currentUser?.emailVerified ?? false;

  //
  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
    String phone = '',
    String address = '',
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final uid = credential.user!.uid;
    final user = UserModel(
      uid: uid,
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      address: address.trim(),
      role: 'customer',
      createdAt: DateTime.now(),
    );

    await _firestore.collection('users').doc(uid).set(user.toMap());
    await credential.user!.sendEmailVerification();
    return user;
  }

  /// Throws [EmailNotVerifiedException] if the email is not verified yet.
  /// (A new verification email is sent automatically in that case.)
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final firebaseUser = credential.user!;
    if (!firebaseUser.emailVerified) {
      try {
        await firebaseUser.sendEmailVerification();
      } catch (_) {
        // Ignore: too-many-requests etc. The verify screen has a resend button.
      }
      throw const EmailNotVerifiedException();
    }

    final uid = firebaseUser.uid;
    final doc = await _firestore.collection('users').doc(uid).get();

    if (!doc.exists) {
      throw Exception('User profile not found');
    }

    return UserModel.fromMap(doc.data()!, uid);
  }


  Future<UserModel> signInWithGoogle() async {
    if (!_googleReady) {
      await GoogleSignIn.instance.initialize(
        serverClientId: _webClientId.isEmpty ? null : _webClientId,
      );
      _googleReady = true;
    }

    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    final credential = GoogleAuthProvider.credential(idToken: idToken);
    final result = await _auth.signInWithCredential(credential);

    final firebaseUser = result.user!;
    final uid = firebaseUser.uid;
    final ref = _firestore.collection('users').doc(uid);
    final doc = await ref.get();

    if (!doc.exists) {
      final user = UserModel(
        uid: uid,
        name: (firebaseUser.displayName ?? '').trim(),
        email: (firebaseUser.email ?? '').trim(),
        phone: '',
        address: '',
        role: 'customer',
        createdAt: DateTime.now(),
      );
      await ref.set(user.toMap());
      return user;
    }

    return UserModel.fromMap(doc.data()!, uid);
  }


  Future<void> sendVerificationEmail() async {
    await _auth.currentUser?.sendEmailVerification();
  }


  Future<bool> reloadAndCheckVerified() async {
    await _auth.currentUser?.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  Future<UserModel?> getCurrentUserData() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;

    return UserModel.fromMap(doc.data()!, uid);
  }


  Future<void> updateProfile({String? name, String? phone, String? address}) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final data = <String, dynamic>{
      if (name != null) 'name': name.trim(),
      if (phone != null) 'phone': phone.trim(),
      if (address != null) 'address': address.trim(),
    };
    if (data.isEmpty) return;

    await _firestore.collection('users').doc(uid).update(data);
  }


  Future<void> updateSettings(Map<String, dynamic> settings) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _firestore.collection('users').doc(uid).set(settings, SetOptions(merge: true));
  }


  Stream<Map<String, dynamic>> watchUserDoc() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.data() ?? <String, dynamic>{});
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> logout() async {
    try {
      if (_googleReady) await GoogleSignIn.instance.signOut();
    } catch (_) {}
    await _auth.signOut();
  }

  String getErrorMessage(Object error) {
    if (error is EmailNotVerifiedException) {
      return 'Please verify your email first. We sent you a link.';
    }
    if (error is GoogleSignInException) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        return 'Google sign in was cancelled.';
      }
      // Shows the real reason, so it is easy to fix. You can shorten this later.
      return 'Google sign in did not work. Please try again.';
    }
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'This email is already registered.';
        case 'invalid-email':
          return 'Please enter a valid email.';
        case 'weak-password':
          return 'Password should be at least 6 characters.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password.';
        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';
        case 'network-request-failed':
          return 'No internet connection. Please check and try again.';
        default:
          return 'Sign in problem (${error.code}). Please try again.';
      }
    }
    if (error is FirebaseException) {
      return 'Could not save your data (${error.code}). Please try again.';
    }
    return 'Something went wrong. Please try again.';
  }
}