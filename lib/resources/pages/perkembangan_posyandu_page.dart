import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:stunt_shield_app/app/networking/api_service.dart';
import 'package:stunt_shield_app/resources/pages/grafik_perkembangan_page.dart';
import '../../bootstrap/helpers.dart';

class PerkembanganPosyanduPage extends StatefulWidget {
  final int? posyanduId;
  const PerkembanganPosyanduPage({Key? key, this.posyanduId}) : super(key: key);

  @override
  State<PerkembanganPosyanduPage> createState() =>
      _PerkembanganPosyanduPageState();
}

class _PerkembanganPosyanduPageState extends State<PerkembanganPosyanduPage> {
  bool isLoading = true;
  List<dynamic> daftarPosyandu = [];
  int? selectedPosyanduId;
  Map<String, List<Map<String, dynamic>>> groupedData = {};
  Map<String, List<Map<String, dynamic>>> originalGroupedData = {};

  final Color stuntshieldGreen = const Color(0xFF24AE60);

  @override
  void initState() {
    super.initState();
    fetchDaftarPosyandu();
  }

  Future<void> fetchDaftarPosyandu() async {
    setState(() => isLoading = true);

    try {
      final response = await api<ApiService>((request) => request.network(
          request: (req) => req.get('/posyandus?populate=desa')));

      if (response != null && response['data'] != null) {
        setState(() {
          daftarPosyandu = List<Map<String, dynamic>>.from(response['data']);
          isLoading = false;
        });
      }
    } catch (e) {
      showToastNotification(context,
          title: "Gagal", description: "Tidak bisa mengambil data posyandu");
      setState(() => isLoading = false);
    }
  }

  Future<void> fetchDataPerkembangan(int posyanduId) async {
    setState(() {
      isLoading = true;
      groupedData = {};
    });

    try {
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
      }
    } catch (e) {
      showToastNotification(context,
          title: "Error", description: "Gagal memuat data perkembangan");
      setState(() => isLoading = false);
    }
  }

  TextEditingController searchController = TextEditingController();

  void filterData(String keyword) {
    if (keyword.isEmpty) {
      setState(() {
        groupedData = Map.from(originalGroupedData);
      });
      return;
    }

    final filtered = originalGroupedData.entries.where((entry) {
      return entry.key.toLowerCase().contains(keyword.toLowerCase());
    }).map((e) => MapEntry(e.key, e.value));

    setState(() {
      groupedData = Map.fromEntries(filtered);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        backgroundColor: stuntshieldGreen,
        elevation: 1,
        title: const Text("Perkembangan Anak per Posyandu"),
        centerTitle: true,
      ),
     body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Dropdown pilih posyandu
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: DropdownButtonFormField<int>(
                    decoration: InputDecoration(
                      labelText: "Pilih Posyandu",
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    value: selectedPosyanduId,
                    items: daftarPosyandu.map((item) {
                      final id = item['id'];
                      final nama = item['attributes']['nama'];
                      final desa = item['attributes']['desa']['data']
                          ?['attributes']['nama'];
                      return DropdownMenuItem<int>(
                        value: id,
                        child: Text("$nama - $desa"),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => selectedPosyanduId = value);
                        fetchDataPerkembangan(value);
                      }
                    },
                  ),
                ),
                // Input pencarian
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: TextField(
                    controller: searchController,
                    onChanged: filterData,
                    decoration: InputDecoration(
                      hintText: "Cari nama atau NIK...",
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.black12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                // List data anak atau empty state
                Expanded(
                  child: groupedData.isEmpty
                      ? const Center(
                          child: Text("Belum ada data perkembangan anak."))
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 20),
                          itemCount: groupedData.length,
                          itemBuilder: (context, index) {
                            final namaAnak = groupedData.keys.elementAt(index);
                            final riwayat = groupedData[namaAnak]!;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.only(left: 4, bottom: 8),
                                  child: Text(
                                    namaAnak,
                                    style: TextStyle(
                                      color: stuntshieldGreen,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            stuntshieldGreen.withOpacity(0.05),
                                        blurRadius: 8,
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
                                        ),
                                        children: [
                                          _tableHeader("Tanggal"),
                                          _tableHeader("Berat"),
                                          _tableHeader("Tinggi"),
                                          _tableHeader("LILA"),
                                          _tableHeader("LIKA"),
                                        ],
                                      ),
                                      ...riwayat.map((item) {
                                        final attr = item['attributes'];
                                        return TableRow(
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
                                const SizedBox(height: 8),
                                Align(
                                  alignment: Alignment.centerRight,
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
                                    icon: const Icon(Icons.bar_chart),
                                    label: const Text("Lihat Grafik"),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: stuntshieldGreen,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                )
                              ],
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _tableHeader(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: stuntshieldGreen,
          ),
        ),
      );

  Widget _tableCell(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Text(
          text,
          textAlign: TextAlign.center,
        ),
      );
}
