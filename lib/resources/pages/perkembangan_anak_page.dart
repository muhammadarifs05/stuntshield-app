import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:stunt_shield_app/app/networking/api_service.dart';
import 'package:stunt_shield_app/bootstrap/helpers.dart';
import 'package:stunt_shield_app/resources/pages/grafik_perkembangan_page.dart';

class PerkembanganAnakPage extends StatefulWidget {
  final String? posyanduId;
  const PerkembanganAnakPage({Key? key, this.posyanduId}) : super(key: key);

  @override
  State<PerkembanganAnakPage> createState() => _PerkembanganAnakPageState();
}

class _PerkembanganAnakPageState extends State<PerkembanganAnakPage> {
  bool isLoading = true;
  Map<String, List<Map<String, dynamic>>> groupedData = {};
  Map<String, List<Map<String, dynamic>>> originalGroupedData = {};
  Map<String, bool> expandedTiles = {};
  final Color stuntshieldGreen = const Color(0xFF24AE60);

  // String? get activePosyanduId {
  //   return widget.posyanduId ?? Auth.user()?['posyandu']?['id']?.toString();
  // }

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    setState(() => isLoading = true);

    try {
      final currentUser = await Auth.user();
      var posyanduId = currentUser?.posyanduId;

      posyanduId ??= widget.posyanduId;

      if (posyanduId == null) {
        showToastNotification(context,
            title: "Error",
            description: "Posyandu tidak ditemukan untuk user ini.",
            style: ToastNotificationStyleType.DANGER);
        setState(() => isLoading = false);
        return;
      }

      final response = await api<ApiService>((request) => request.network(
          request: (req) => req.get(
              '/perkembangans?populate=anak.posyandu&filters[anak][posyandu][id][\$eq]=$posyanduId')));

      if (response != null && response['data'] != null) {
        final data = List<Map<String, dynamic>>.from(response['data']);
        final tempGroup = <String, List<Map<String, dynamic>>>{};

        for (var item in data) {
          final anakAttr = item['attributes']['anak']['data']?['attributes'];
          final namaAnak = anakAttr?['nama'] ?? 'Tanpa Nama';

          if (!tempGroup.containsKey(namaAnak)) {
            tempGroup[namaAnak] = [];
          }
          tempGroup[namaAnak]!.add(item);
        }

        setState(() {
          groupedData = tempGroup;
          originalGroupedData = Map.from(tempGroup);
          isLoading = false;
        });
      } else {
        showToastNotification(context,
            title: "Gagal",
            description: "Gagal memuat data perkembangan anak.",
            style: ToastNotificationStyleType.DANGER);
        setState(() => isLoading = false);
      }
    } catch (e, stack) {
      debugPrint("FETCH ERROR: $e");
      debugPrint("STACKTRACE: $stack");
      showToastNotification(context,
          title: "Error",
          description: "Terjadi kesalahan saat memuat data.",
          style: ToastNotificationStyleType.DANGER);
      setState(() => isLoading = false);
    }
  }

 TextEditingController searchController = TextEditingController();

 void _filterData(String query) {
    final Map<String, List<Map<String, dynamic>>> tempFiltered = {};

    originalGroupedData.forEach((nama, list) {
      final isMatch = nama.toLowerCase().contains(query.toLowerCase()) ||
          list.any((item) {
            final anakData = item['attributes']?['anak']?['data'];
            final nik = anakData?['attributes']?['nik'];
            return nik != null && nik.toString().contains(query);
          });

      if (isMatch) {
        tempFiltered[nama] = list;
      }
    });

    setState(() {
      groupedData = tempFiltered;
    });

    // Jika field kosong, tampilkan semua kembali
    if (query.isEmpty) {
      setState(() {
        groupedData = Map.from(originalGroupedData);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        backgroundColor: stuntshieldGreen,
        elevation: 0.7,
        title: const Text(
          "Perkembangan Anak",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: Colors.white,
            letterSpacing: 0.2,
          ),
        ),
        centerTitle: true,
        automaticallyImplyLeading: true,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // 🔍 Search Bar
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: TextField(
                    controller: searchController,
                    onChanged: _filterData,
                    decoration: InputDecoration(
                      hintText: "Cari nama atau NIK...",
                      prefixIcon:
                          const Icon(Icons.search, color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      contentPadding: const EdgeInsets.symmetric(
                          vertical: 0, horizontal: 12),
                    ),
                  ),
                ),

                const SizedBox(height: 4),

                // 📦 Konten list atau empty state
                Expanded(
                  child: groupedData.isEmpty
                      ? _buildEmptyState(context)
                      : RefreshIndicator(
                          onRefresh: fetchData,
                          child: ListView.separated(
                            padding: const EdgeInsets.all(20),
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 16),
                            itemCount: groupedData.length,
                            itemBuilder: (context, index) {
                              final namaAnak =
                                  groupedData.keys.elementAt(index);
                              final riwayat = groupedData[namaAnak]!;

                              return ExpansionTile(
                                tilePadding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 4),
                                initiallyExpanded:
                                    expandedTiles[namaAnak] ?? false,
                                onExpansionChanged: (value) {
                                  setState(() {
                                    expandedTiles[namaAnak] = value;
                                  });
                                },
                                title: Text(
                                  namaAnak,
                                  style: TextStyle(
                                    color: stuntshieldGreen,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                  ),
                                ),
                                // ⬇️ subtitle hanya tampil saat tile belum terbuka
                                subtitle: (expandedTiles[namaAnak] ?? false)
                                    ? null
                                    : const Text(
                                        "Lihat perkembangan pengukuran anak",
                                        style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.black54),
                                      ),
                                // ⬇️ panah berputar responsif
                                trailing: AnimatedRotation(
                                  turns: (expandedTiles[namaAnak] ?? false)
                                      ? 0.5
                                      : 0.0, // 0.5 = 180°
                                  duration: const Duration(milliseconds: 250),
                                  child: const Icon(Icons.keyboard_arrow_down),
                                ),
                                children: [
                                  // 🗂️ Tabel perkembangan (kode lamamu tetap sama)
                                  Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(
                                        bottom: 8, left: 12, right: 12),
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: stuntshieldGreen
                                              .withOpacity(0.04),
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
                                            color: stuntshieldGreen
                                                .withOpacity(0.10),
                                            borderRadius:
                                                const BorderRadius.only(
                                              topLeft: Radius.circular(8),
                                              topRight: Radius.circular(8),
                                            ),
                                          ),
                                          children: [
                                            _tableHeader("Tanggal"),
                                            _tableHeader("Berat\n(kg)"),
                                            _tableHeader("Tinggi\n(cm)"),
                                            _tableHeader("LILA\n(cm)"),
                                            _tableHeader("LIKA\n(cm)"),
                                          ],
                                        ),
                                        ...riwayat.map((item) {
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
                                              _tableCell(
                                                  attr['tanggal_ukur'] ?? "-"),
                                              _tableCell(attr['berat_badan']
                                                      ?.toString() ??
                                                  "-"),
                                              _tableCell(attr['tinggi_badan']
                                                      ?.toString() ??
                                                  "-"),
                                              _tableCell(attr['lingkar_lengan']
                                                      ?.toString() ??
                                                  "-"),
                                              _tableCell(attr['lingkar_kepala']
                                                      ?.toString() ??
                                                  "-"),
                                            ],
                                          );
                                        }),
                                      ],
                                    ),
                                  ),

                                  // 📊 Tombol grafik (kode lamamu tetap sama)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        right: 12, bottom: 12),
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: SizedBox(
                                        width: 155,
                                        height: 40,
                                        child: ElevatedButton.icon(
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    GrafikPerkembanganPage(
                                                  namaAnak: namaAnak,
                                                  riwayat: riwayat,
                                                ),
                                              ),
                                            );
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: stuntshieldGreen,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            elevation: 0,
                                          ),
                                          icon: const Icon(Icons.show_chart,
                                              size: 20),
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
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                ),
              ],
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

  Widget _buildEmptyState(BuildContext context) {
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
