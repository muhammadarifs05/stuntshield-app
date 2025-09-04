import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:stunt_shield_app/app/networking/api_service.dart';
import 'package:stunt_shield_app/bootstrap/helpers.dart';
import 'package:stunt_shield_app/resources/pages/grafik_perkembangan_page.dart';
import 'package:stunt_shield_app/app/models/response/anak.dart';

class PerkembanganAnakOrangtuaPage extends StatefulWidget {
  final Anak anak;

  const PerkembanganAnakOrangtuaPage({Key? key, required this.anak})
      : super(key: key);

  @override
  State<PerkembanganAnakOrangtuaPage> createState() =>
      _PerkembanganAnakOrangtuaPageState();
}

class _PerkembanganAnakOrangtuaPageState
    extends State<PerkembanganAnakOrangtuaPage> {
  bool isLoading = true;
  List<Map<String, dynamic>> riwayatPerkembangan = [];
  final Color stuntshieldGreen = const Color(0xFF24AE60);

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    setState(() => isLoading = true);

    try {
      final anakId = widget.anak.id;

      final response = await api<ApiService>((request) => request.network(
          request: (req) => req.get(
              '/perkembangans?populate=anak&filters[anak][id][\$eq]=$anakId')));

      if (response != null && response['data'] != null) {
        final data = List<Map<String, dynamic>>.from(response['data']);

        setState(() {
          riwayatPerkembangan = data;
          isLoading = false;
        });
      } else {
        showToastNotification(context,
            title: "Gagal",
            description: "Data perkembangan tidak ditemukan.",
            style: ToastNotificationStyleType.DANGER);
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("FETCH ERROR: $e");
      showToastNotification(context,
          title: "Error",
          description: "Terjadi kesalahan saat mengambil data.",
          style: ToastNotificationStyleType.DANGER);
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final namaAnak = widget.anak.nama ?? 'Tanpa Nama';

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        backgroundColor: stuntshieldGreen,
        elevation: 0.7,
        title: Text(
          "Perkembangan $namaAnak",
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: Colors.white,
            letterSpacing: 0.2,
          ),
        ),
        centerTitle: true,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : riwayatPerkembangan.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: fetchData,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      // 🗂️ Tabel perkembangan
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: stuntshieldGreen.withOpacity(0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            )
                          ],
                        ),
                        child: Table(
                          columnWidths: const {
                            0: FlexColumnWidth(2.3),
                            1: FlexColumnWidth(1.2),
                            2: FlexColumnWidth(1.2),
                            3: FlexColumnWidth(1.2),
                            4: FlexColumnWidth(1.2),
                          },
                          defaultVerticalAlignment:
                              TableCellVerticalAlignment.middle,
                          children: [
                            TableRow(
                              decoration: BoxDecoration(
                                color: stuntshieldGreen.withOpacity(0.10),
                                borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(8),
                                    topRight: Radius.circular(8)),
                              ),
                              children: [
                                _tableHeader("Tanggal"),
                                _tableHeader("Berat\n(kg)"),
                                _tableHeader("Tinggi\n(cm)"),
                                _tableHeader("LILA\n(cm)"),
                                _tableHeader("LIKA\n(cm)"),
                              ],
                            ),
                            ...riwayatPerkembangan.map((item) {
                              final attr = item['attributes'];
                              return TableRow(
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: Colors.grey.shade200,
                                      width: 1,
                                    ),
                                  ),
                                ),
                                children: [
                                  _tableCell(attr['tanggal_ukur'] ?? "-"),
                                  _tableCell(
                                      attr['berat_badan']?.toString() ?? "-"),
                                  _tableCell(
                                      attr['tinggi_badan']?.toString() ?? "-"),
                                  _tableCell(
                                      attr['lingkar_lengan']?.toString() ??
                                          "-"),
                                  _tableCell(
                                      attr['lingkar_kepala']?.toString() ??
                                          "-"),
                                ],
                              );
                            }),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // 📊 Tombol Grafik
                      Align(
                        alignment: Alignment.centerRight,
                        child: SizedBox(
                          width: 155,
                          height: 40,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => GrafikPerkembanganPage(
                                    namaAnak: namaAnak,
                                    riwayat: riwayatPerkembangan,
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: stuntshieldGreen,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            icon: const Icon(Icons.show_chart, size: 20),
                            label: const Text(
                              "Lihat Grafik",
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _tableHeader(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: stuntshieldGreen,
          ),
        ),
      );

  Widget _tableCell(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: Color(0xFF232323)),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
          softWrap: false,
        ),
      );

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.info_outline, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 18),
            Text(
              "Belum ada data perkembangan anak.",
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
