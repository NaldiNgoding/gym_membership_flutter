import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../services/auth.exception.dart';

class AuthService {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  DatabaseReference get _db => FirebaseDatabase.instance.ref();


  Future<void> register({
    required String email,
    required String password,
    String role = 'customer',
  }) async {
    if (email.isEmpty || password.isEmpty) {
      throw AuthException('Email dan password wajib diisi');
    }

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        throw AuthException('User gagal dibuat');
      }

      final uid = user.uid;

      await _db.child('users').child(uid).set({
        'email': email,
        'role': role,
        'createdAt': ServerValue.timestamp,
      });

      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        throw AuthException('Email sudah terdaftar');
      } else if (e.code == 'weak-password') {
        throw AuthException('Password terlalu lemah');
      } else if (e.code == 'invalid-email') {
        throw AuthException('Format email tidak valid');
      } else {
        throw AuthException('Registrasi gagal');
      }
    }
  }


  Future<String> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      throw AuthException('Email dan password wajib diisi');
    }

    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = cred.user;
      if (user == null) {
        throw AuthException('Login gagal');
      }

      final snapshot =
          await _db.child('users').child(user.uid).get();

      if (!snapshot.exists || snapshot.value == null) {
        await _auth.signOut();
        throw AuthException('Data user tidak ditemukan');
      }

      final data = Map<String, dynamic>.from(snapshot.value as Map);

      if (!data.containsKey('role')) {
        throw AuthException('Role tidak ditemukan');
      }

      return data['role'].toString();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw AuthException('User tidak ditemukan');
      } else if (e.code == 'wrong-password') {
        throw AuthException('Password salah');
      } else {
        throw AuthException('Login gagal');
      }
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
