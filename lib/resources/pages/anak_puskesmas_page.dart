import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:stunt_shield_app/app/networking/api_service.dart';
import 'package:stunt_shield_app/app/models/response/anak.dart';
import 'package:stunt_shield_app/bootstrap/helpers.dart';
import 'package:stunt_shield_app/resources/pages/perkembangan_anak_orangtua_page.dart';

class AnakPuskesmas extends StatefulWidget {
  final String? posyanduId;
  const AnakPuskesmas({Key? key, this.posyanduId}) : super(key: key);

  @override
  State<AnakPuskesmas> createState() => _AnakPuskesmasState();
}

class _AnakPuskesmasState extends State<AnakPuskesmas> {
  List<Anak> anakList = [];
  bool isLoading = true;
  final ApiService apiService = ApiService();
  final Color stuntshieldGreen = const Color(0xFF24AE60);

  @override
  void initState() {
    super.initState();
    fetchAnakData();
  }

  int _hitungUmurBulan(String? tanggalLahir) {
    if (tanggalLahir == null) return 0;
    try {
      final lahir = DateTime.parse(tanggalLahir);
      final sekarang = DateTime.now();
      final tahun = sekarang.year - lahir.year;
      final bulan = sekarang.month - lahir.month;
      return (tahun * 12 + bulan);
    } catch (_) {
      return 0;
    }
  }

  Future<void> fetchAnakData() async {
    setState(() => isLoading = true);

    try {
      String? posyanduId = widget.posyanduId;

      if (posyanduId == null || posyanduId.isEmpty) {
        final currentUser = await Auth.user();
        posyanduId = currentUser?.posyanduId;
      }

      if (posyanduId == null || posyanduId.isEmpty) {
        print("Posyandu ID tidak ditemukan.");
        setState(() {
          anakList = [];
          isLoading = false;
        });
        return;
      }

      final response = await api<ApiService>((request) => request.network(
            request: (req) => req.get(
                '/anaks?filters[posyandu][id]=$posyanduId&populate=perkembangans'),
          ));

      if (response != null && response['data'] != null) {
        final data = response['data'] as List<dynamic>;

        setState(() {
          anakList = data.map((e) => Anak.fromJson(e)).toList();
          isLoading = false;
        });
      } else {
        setState(() {
          anakList = [];
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetch anak Posyandu: $e");
      setState(() {
        anakList = [];
        isLoading = false;
      });
    }
  }

  // Future<void> fetchAnakData() async {
  //   try {
  //     final noKK = await apiService.getCurrentUserNoKK();
  //     if (noKK != null && noKK.isNotEmpty) {
  //       final data = await apiService.fetchAnakByNoKK(noKK);
  //       setState(() {
  //         anakList = data ?? [];
  //         isLoading = false;
  //       });
  //     } else {
  //       setState(() {
  //         anakList = [];
  //         isLoading = false;
  //       });
  //     }
  //   } catch (e) {
  //     print("Error fetch anak: $e");
  //     setState(() {
  //       anakList = [];
  //       isLoading = false;
  //     });
  //   }
  // }

  // Future<void> fetchAnakData() async {
  //   setState(() => isLoading = true);

  //   try {
  //     if (widget.posyanduId != null && widget.posyanduId!.isNotEmpty) {
  //       // Mode posyandu
  //       final data = await apiService.fetchAnakByPosyanduId(widget.posyanduId!);
  //       setState(() {
  //         anakList = data ?? [];
  //       });
  //     } else {
  //       // Mode umum
  //       final noKk = await NyStorage.read('no_kk');
  //       print("Dari NyStorage, noKK: $noKk");

  //       if (noKk != null && noKk.isNotEmpty) {
  //         final data = await apiService.fetchAnakByNoKK(noKk);
  //         print("Data anak hasil fetch: $data");
  //         setState(() {
  //           anakList = data ?? [];
  //         });
  //       } else {
  //         print("no_kk tidak ditemukan di storage");
  //         setState(() {
  //           anakList = [];
  //         });
  //       }
  //     }
  //   } catch (e) {
  //     print("Error fetch anak: $e");
  //     setState(() {
  //       anakList = [];
  //     });
  //   } finally {
  //     setState(() => isLoading = false);
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title:
            const Text("Data Anak", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        elevation: 0,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: stuntshieldGreen))
          : anakList.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.child_care, size: 60, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        "Data anak tidak ditemukan",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: anakList.length,
                  itemBuilder: (context, index) {
                    final anak = anakList[index];
                    final umurBulan = _hitungUmurBulan(anak.tanggalLahir);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: stuntshieldGreen,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: Colors.white,
                            child:
                                Icon(Icons.child_care, color: stuntshieldGreen),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  anak.nama ?? '-',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'NIK: ${anak.nik ?? '-'}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '$umurBulan Bulan',
                                style: const TextStyle(
                                  color: Colors.amber,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 5),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          PerkembanganAnakOrangtuaPage(
                                              anak: anak),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  foregroundColor: stuntshieldGreen,
                                  backgroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  textStyle: const TextStyle(fontSize: 12),
                                ),
                                child: const Text("Pertumbuhan"),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
