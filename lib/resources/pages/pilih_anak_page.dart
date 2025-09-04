import 'package:flutter/material.dart';
import 'package:stunt_shield_app/app/networking/api_service.dart';
import 'package:stunt_shield_app/bootstrap/helpers.dart';
import 'package:nylo_framework/nylo_framework.dart';

class PilihAnakPage extends StatefulWidget {
  const PilihAnakPage({Key? key}) : super(key: key);

  @override
  State<PilihAnakPage> createState() => _PilihAnakPageState();
}

class _PilihAnakPageState extends State<PilihAnakPage> {
  List<dynamic> daftarAnak = [];
  List<dynamic> filteredAnak = [];
  TextEditingController searchController = TextEditingController();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAnak();
  }

  Future<void> _loadAnak() async {
    final user = await Auth.user();
    final posyanduId = user?.posyanduId;

    if (posyanduId == null) {
      showToastNotification(context,
          title: "Gagal",
          description: "Akun Anda tidak terhubung ke Posyandu.",
          style: ToastNotificationStyleType.DANGER);
      setState(() => isLoading = false);
      return;
    }

    final response = await api<ApiService>((request) => request.network(
        request: (req) => req.get(
            "/anaks?filters[posyandu][id][\$eq]=$posyanduId&sort=nama:asc&pagination[limit]=100")));

    if (response != null && response['data'] != null) {
      setState(() {
        daftarAnak = response['data'];
        filteredAnak = daftarAnak;
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  void _filterAnak(String query) {
    final hasil = daftarAnak.where((anak) {
      final nama = anak['attributes']['nama'].toString().toLowerCase();
      return nama.contains(query.toLowerCase());
    }).toList();

    setState(() {
      filteredAnak = hasil;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pilih Anak"),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      hintText: "Cari nama anak...",
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                    onChanged: _filterAnak,
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: filteredAnak.length,
                    itemBuilder: (context, index) {
                      final anak = filteredAnak[index];
                      final nama = anak['attributes']['nama'];
                      final nik = anak['attributes']['nik'];

                      return ListTile(
                        title: Text(nama),
                        subtitle: Text("NIK: $nik"),
                        onTap: () {
                          Navigator.pop(context, anak);
                        },
                        leading: const Icon(Icons.child_care),
                        trailing: const Icon(Icons.check_circle_outline),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
