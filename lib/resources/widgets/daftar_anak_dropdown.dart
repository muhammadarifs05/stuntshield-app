import 'package:flutter/material.dart';
import 'package:stunt_shield_app/app/networking/api_service.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:stunt_shield_app/bootstrap/helpers.dart';

class DaftarAnakDropdown extends StatefulWidget {
  final Function(Map<String, dynamic>) onSelected;

  const DaftarAnakDropdown({Key? key, required this.onSelected})
      : super(key: key);

  @override
  _DaftarAnakDropdownState createState() => _DaftarAnakDropdownState();
}

class _DaftarAnakDropdownState extends State<DaftarAnakDropdown> {
  List<Map<String, dynamic>> daftarAnak = [];
  Map<String, dynamic>? selectedAnak;

  @override
  void initState() {
    super.initState();
    fetchDaftarAnak();
  }

  Future<void> fetchDaftarAnak() async {
    try {
      final response = await api<ApiService>(
        (request) => request.network(
          request: (req) => req.get("/anaks?populate=*"),
        ),
      );

      if (response != null && response['data'] != null) {
        setState(() {
          daftarAnak = List<Map<String, dynamic>>.from(response['data']);
        });
      }
    } catch (e) {
      showToastNotification(context,
          title: "Gagal",
          description: "Gagal mengambil daftar anak.",
          style: ToastNotificationStyleType.DANGER);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<Map<String, dynamic>>(
      decoration: InputDecoration(labelText: "Pilih Anak"),
      value: selectedAnak,
      items: daftarAnak.map((anak) {
        final nama = anak['attributes']['nama'] ?? 'Tanpa Nama';
        return DropdownMenuItem(
          value: anak,
          child: Text(nama),
        );
      }).toList(),
      onChanged: (value) {
        setState(() => selectedAnak = value);
        if (value != null) widget.onSelected(value);
      },
      validator: (value) => value == null ? 'Wajib memilih anak' : null,
    );
  }
}
