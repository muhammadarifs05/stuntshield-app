import 'package:nylo_framework/nylo_framework.dart';

class User extends Model {
  String? jwt;
  String? role;
  int? id;
  // Tambahan properti baru TANPA merusak yang sudah ada
  String? username;
  int? posyanduId;

  Map<String, dynamic>? posyandu;

  var lastName;

  User();

  User.fromJson(dynamic data) {
    if (data == null) {
      jwt = null;
      id = null;
      role = null;
      return;
    }

    jwt = data['jwt'];
    final userData = data['user'];
    if (userData != null && userData is Map) {
      id = userData['id'];
      role = userData['role']?['name'];
      // ✅ Penambahan aman di sini
      username = userData['username'];
      // posyanduId = userData['posyandu']?['id'];
      final posyanduData = userData['posyandu'];
      if (posyanduData is Map<String, dynamic>) {
        posyandu = posyanduData;
        posyanduId = posyanduData['id'];
      }
    } else {
      id = null;
      role = null;
    }
  }

  get firstName => null;

  toJson() => {
        "jwt": jwt,
        "role": role,
        "id": id,
        // ✅ Tambahan agar ikut disimpan
        "username": username,
        "posyandu_id": posyanduId,
        "posyandu": posyandu,
      };
      
  String? get posyanduNama => posyandu?['nama'];

  static current() {}
}
