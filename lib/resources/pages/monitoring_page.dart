import 'package:flutter/material.dart';
// import 'package:stunt_shield_app/resources/pages/daftar_anak_page.dart';
// import 'package:stunt_shield_app/resources/pages/perkembangan_anak_page.dart';
// import 'package:stunt_shield_app/resources/pages/anak_page.dart';
import 'package:stunt_shield_app/resources/pages/anak_puskesmas_page.dart';
import 'package:stunt_shield_app/resources/pages/rekap_laporan_page.dart';
import 'package:stunt_shield_app/app/networking/api_service.dart';
import 'package:stunt_shield_app/app/models/desa.dart';
import 'package:stunt_shield_app/app/models/posyandu.dart';

class MonitoringPage extends StatefulWidget {
  const MonitoringPage({Key? key}) : super(key: key);

  @override
  State<MonitoringPage> createState() => _MonitoringPageState();
}

class _MonitoringPageState extends State<MonitoringPage> {
  final Color stuntshieldGreen = const Color(0xFF24AE60);
  List<Desa> desaList = [];
  List<Posyandu> posyanduList = [];
  Desa? selectedDesa;
  Posyandu? selectedPosyandu;

  @override
  void initState() {
    super.initState();
    loadDesaData();
  }

  Future<void> loadDesaData() async {
    final data = await ApiService().fetchDesas();
    if (data != null) {
      setState(() {
        desaList = data;
      });
    }
  }

  // List<Map<String, dynamic>> get menuItems => [
  //       {
  //         'title': 'Daftar Data Anak',
  //         'icon': Icons.face_rounded,
  //         'pageBuilder': () {
  //           if (selectedPosyandu?.id == null) return null;
  //           return DaftarAnakPage(posyanduId: selectedPosyandu!.id);
  //         },
  //       },
  //       {
  //         'title': 'Laporan Perkembangan Anak',
  //         'icon': Icons.insert_chart_rounded,
  //         'pageBuilder': () {
  //           if (selectedPosyandu?.id == null) return null;
  //           return PerkembanganAnakPage(posyanduId: selectedPosyandu!.id);
  //         },
  //       },
  //     ];


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Monitoring"),
        backgroundColor: stuntshieldGreen,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // PILIH DESA
              const Text("Pilih Desa",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Desa>(
                    hint: const Text('Pilih Desa'),
                    value: selectedDesa,
                    onChanged: (value) {
                      setState(() {
                        selectedDesa = value;
                        posyanduList = value?.posyandus ?? [];
                        selectedPosyandu = null;
                      });
                    },
                    items: desaList.map((desa) {
                      return DropdownMenuItem<Desa>(
                        value: desa,
                        child: Text(desa.nama),
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // PILIH POSYANDU
              const Text("Pilih Posyandu",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Posyandu>(
                    hint: const Text('Pilih Posyandu'),
                    value: selectedPosyandu,
                    onChanged: (Posyandu? newValue) {
                      setState(() {
                        selectedPosyandu = newValue;
                      });
                      print("Posyandu dipilih: ${newValue?.id}");
                    },
                    items: posyanduList.map((posyandu) {
                      return DropdownMenuItem<Posyandu>(
                        value: posyandu,
                        child: Text(posyandu.nama),
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // MENU MONITORING
              const Text("Menu Monitoring",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              ListView.builder(
                itemCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  final titles = [
                    'Daftar Data Anak',
                    'Rekap Laporan Posyandu'
                  ];
                  final icons = [
                    Icons.face_rounded,
                    Icons.insert_chart_rounded
                  ];

                  return Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 16),
                      child: Row(
                        children: [
                          Icon(icons[index], color: stuntshieldGreen, size: 28),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              titles[index],
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              if (selectedDesa == null ||
                                  selectedPosyandu == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        "Pilih desa dan posyandu terlebih dahulu"),
                                  ),
                                );
                                return;
                              }

                              Widget? page;
                              if (index == 0) {
                                page = AnakPuskesmas(
                                    posyanduId:
                                        selectedPosyandu!.id.toString());
                              } else if (index == 1) {
                                page = RekapLaporanPage(
                                    posyanduId:
                                        selectedPosyandu!.id.toString());
                              }

                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => page!),
                              );
                            },
                            child: const Text("Lihat"),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.green[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
