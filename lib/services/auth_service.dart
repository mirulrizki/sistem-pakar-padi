import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Singleton pattern
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up with Email and Password
  Future<UserCredential> registerWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
    String? location,
    String? landSize,
    String? province,
    String? city,
    String? district,
    String? village,
    String? landAddress,
    String? landUnit,
  }) async {
    try {
      // 1. Create user in Firebase Auth
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );

      User? user = userCredential.user;
      if (user != null) {
        // Update display name in Firebase Auth
        await user.updateDisplayName(name.trim());
        await user.reload();

        // 2. Save user metadata to Firestore
        await _db.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'name': name.trim(),
          'email': email.trim(),
          'role': 'user',
          'location': location?.trim() ?? '',
          'landSize': landSize?.trim() ?? '',
          'province': province?.trim() ?? '',
          'city': city?.trim() ?? '',
          'district': district?.trim() ?? '',
          'village': village?.trim() ?? '',
          'landAddress': landAddress?.trim() ?? '',
          'landUnit': landUnit?.trim() ?? '',
          'created_at': FieldValue.serverTimestamp(),
        });
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Terjadi kesalahan yang tidak diketahui: $e');
    }
  }

  // Sign in with Email and Password
  Future<UserCredential> loginWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Terjadi kesalahan yang tidak diketahui: $e');
    }
  }

  // Sign out
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Get current user profile from Firestore
  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    try {
      final doc = await _db.collection('users').doc(user.uid).get();
      return doc.data();
    } catch (e) {
      return null;
    }
  }

  // Get current user's role from Firestore ('user' or 'admin')
  Future<String> getCurrentUserRole() async {
    final user = _auth.currentUser;
    if (user == null) return 'user';
    try {
      final doc = await _db.collection('users').doc(user.uid).get();
      if (!doc.exists || doc.data() == null) return 'user';
      final data = doc.data()!;
      final role = data['role'];
      if (role == 'admin') {
        return 'admin';
      }
      return 'user';
    } catch (e) {
      return 'user';
    }
  }

  // Update current user's profile avatarKey
  Future<void> updateAvatarKey(String avatarKey) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Pengguna tidak terautentikasi.');
    try {
      await _db.collection('users').doc(user.uid).update({
        'avatarKey': avatarKey,
        'updated_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Gagal menyimpan avatar: $e');
    }
  }

  // Update current user's profile metadata
  Future<void> updateCurrentUserProfile({
    required String name,
    required String province,
    required String city,
    required String district,
    required String village,
    required String landAddress,
    required String landSize,
    required String landUnit,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Pengguna tidak terautentikasi.');
    try {
      final combinedLocation =
          "Desa $village, Kecamatan $district, $city, $province";
      await _db.collection('users').doc(user.uid).update({
        'name': name.trim(),
        'province': province.trim(),
        'city': city.trim(),
        'district': district.trim(),
        'village': village.trim(),
        'landAddress': landAddress.trim(),
        'location': combinedLocation,
        'landSize': landSize.trim(),
        'landUnit': landUnit.trim(),
        'updated_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Gagal menyimpan profil: $e');
    }
  }

  // Send Password Reset Email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Terjadi kesalahan yang tidak diketahui: $e');
    }
  }

  // Map Firebase Auth error codes to user-friendly messages in Indonesian
  Exception _handleAuthException(FirebaseAuthException e) {
    String message;
    switch (e.code) {
      case 'email-already-in-use':
        message = 'Email ini sudah digunakan oleh akun lain.';
        break;
      case 'invalid-email':
        message = 'Format email tidak valid.';
        break;
      case 'weak-password':
        message = 'Password terlalu lemah. Minimal 6 karakter.';
        break;
      case 'user-not-found':
        message = 'Pengguna dengan email ini tidak ditemukan.';
        break;
      case 'wrong-password':
        message = 'Password yang Anda masukkan salah.';
        break;
      case 'invalid-credential':
        message = 'Email atau password salah / tidak valid.';
        break;
      case 'network-request-failed':
        message = 'Koneksi jaringan gagal. Periksa koneksi internet Anda.';
        break;
      case 'too-many-requests':
        message = 'Terlalu banyak permintaan. Silakan coba lagi nanti.';
        break;
      default:
        message = e.message ?? 'Terjadi kesalahan otentikasi: ${e.code}';
    }
    return Exception(message);
  }
}
