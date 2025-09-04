// class Posyandu {
//   final String nama;

//   Posyandu({required this.nama});

//   factory Posyandu.fromJson(Map<String, dynamic> json) {
//     return Posyandu(nama: json['attributes']['nama']);
//   }

//   get id => null;

//   get attributes => null;
// }

class Posyandu {
  final int id;
  final String nama;

  Posyandu({required this.id, required this.nama});

  factory Posyandu.fromJson(Map<String, dynamic> json) {
    return Posyandu(
      id: json['id'],
      nama: json['attributes']['nama'],
    );
  }
}
