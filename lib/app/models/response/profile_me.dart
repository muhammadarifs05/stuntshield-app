import 'package:nylo_framework/nylo_framework.dart';

class ProfileMe extends Model {
  int? id;
  String? email;
  String? firstName;
  String? lastName;
  String? noKK; // ← tambahkan ini

  ProfileMe();

  ProfileMe.fromJson(dynamic data) {
    id = data['id'];
    email = data['email'];
    firstName = data['firstName'];
    lastName = data['lastName'];
    noKK = data['no_kk']; // ← mapping dari key Strapi "no_kk"
  }

  toJson() => {
        "id": id,
        "email": email,
        "firstName": firstName,
        "lastName": lastName,
        "no_kk": noKK, // ← key json-nya tetap snake_case
      };
}
