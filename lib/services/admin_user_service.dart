import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserData {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String province;
  final String city;
  final String district;
  final String village;
  final String landAddress;
  final String location;
  final String landSize;
  final String landUnit;
  final String avatarKey;

  UserData({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.province = '',
    this.city = '',
    this.district = '',
    this.village = '',
    this.landAddress = '',
    this.location = '',
    this.landSize = '',
    this.landUnit = '',
    this.avatarKey = '',
  });

  bool get isAdmin => role.toLowerCase() == 'admin';

  factory UserData.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return UserData(
      uid: data['uid'] ?? doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? 'user',
      province: data['province'] ?? '',
      city: data['city'] ?? '',
      district: data['district'] ?? '',
      village: data['village'] ?? '',
      landAddress: data['landAddress'] ?? '',
      location: data['location'] ?? '',
      landSize: data['landSize'] ?? '',
      landUnit: data['landUnit'] ?? '',
      avatarKey: data['avatarKey'] ?? '',
    );
  }

  String get formattedLocation {
    List<String> parts = [];
    if (village.isNotEmpty) parts.add(village);
    if (district.isNotEmpty) parts.add(district);
    if (city.isNotEmpty) parts.add(city);
    if (province.isNotEmpty) parts.add(province);
    if (parts.isNotEmpty) return parts.join(', ');
    if (location.isNotEmpty) return location;
    return '-';
  }

  String get formattedLandInfo {
    if (landSize.isNotEmpty) {
      final unit = landUnit.isNotEmpty ? landUnit : 'm²';
      return '$landSize $unit';
    }
    return '-';
  }
}

class AdminUserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current logged in user UID
  String? get currentAdminUid => _auth.currentUser?.uid;

  // Fetch all users from Firestore 'users' collection
  Future<List<UserData>> getUsers() async {
    try {
      final snapshot = await _db.collection('users').get();
      final List<UserData> users = [];

      for (var doc in snapshot.docs) {
        users.add(UserData.fromFirestore(doc));
      }

      // Sort client-side deterministically: name (case-insensitive), then email
      users.sort((a, b) {
        int comp = a.name.toLowerCase().compareTo(b.name.toLowerCase());
        if (comp != 0) return comp;
        return a.email.toLowerCase().compareTo(b.email.toLowerCase());
      });

      return users;
    } catch (e) {
      throw Exception('Gagal mengambil daftar pengguna: $e');
    }
  }

  // Update user role safely
  Future<void> updateUserRole({
    required String targetUid,
    required String newRole,
  }) async {
    final cleanUid = targetUid.trim();
    final cleanRole = newRole.trim().toLowerCase();

    if (cleanUid.isEmpty) {
      throw Exception('ID Pengguna tidak valid.');
    }

    if (cleanRole != 'user' && cleanRole != 'admin') {
      throw Exception(
        'Role tidak valid. Role hanya boleh "user" atau "admin".',
      );
    }

    // Protection check: Current logged in admin cannot change their own role!
    final currentUid = _auth.currentUser?.uid;
    if (currentUid != null && currentUid == cleanUid) {
      throw Exception('Anda tidak dapat mengubah role akun Anda sendiri.');
    }

    try {
      await _db.collection('users').doc(cleanUid).update({'role': cleanRole});
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Gagal memperbarui role pengguna: $e');
    }
  }
}
