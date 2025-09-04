import 'package:stunt_shield_app/app/models/posyandu.dart';

class Desa {
  final String nama;
  final List<Posyandu> posyandus;

  Desa({required this.nama, required this.posyandus});

  factory Desa.fromJson(Map<String, dynamic> json) {
    final posyandusJson = json['attributes']['posyandus']['data'] as List;
    return Desa(
      nama: json['attributes']['nama'],
      posyandus: posyandusJson.map((item) => Posyandu.fromJson(item)).toList(),
    );
  }
}
