import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:stunt_shield_app/app/networking/api_service.dart';
import 'package:stunt_shield_app/bootstrap/helpers.dart';
import 'package:stunt_shield_app/resources/widgets/perkembangan_sheet.dart';
import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

class LaporanPosyanduPage extends StatefulWidget {
  final int posyanduId;

  const LaporanPosyanduPage({Key? key, required this.posyanduId})
      : super(key: key);

  @override
  State<LaporanPosyanduPage> createState() => _LaporanPosyanduPageState();
}

class _LaporanPosyanduPageState extends State<LaporanPosyanduPage> {
  List<dynamic> dataAnak = [];
  List<dynamic> filteredAnak = [];
  bool isLoading = true;
  bool isError = false;

  @override
  void initState() {
    super.initState();
    fetchDataAnak();
  }

  Future<void> fetchDataAnak() async {
    setState(() {
      isLoading = true;
      isError = false;
    });

    try {
      final response = await api<ApiService>(
        (request) => request.network(
          request: (req) => req.get(
            "/anaks?filters[posyandu][id][\$eq]=${widget.posyanduId}&populate=perkembangans",
          ),
        ),
      );

      if (response != null && response['data'] != null) {
        setState(() {
          dataAnak = response['data'];
          filteredAnak = response['data'];
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
          isError = true;
        });
        showToastNotification(context,
            title: "Gagal",
            description: "Gagal memuat data anak.",
            style: ToastNotificationStyleType.DANGER);
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        isError = true;
      });
      showToastNotification(context,
          title: "Error",
          description: e.toString(),
          style: ToastNotificationStyleType.DANGER);
    }
  }

  void filterData(String keyword) {
    if (keyword.isEmpty) {
      setState(() {
        filteredAnak = dataAnak;
      });
    } else {
      setState(() {
        filteredAnak = dataAnak.where((item) {
          final attr = item['attributes'];
          return (attr['nama'] ?? '')
                  .toLowerCase()
                  .contains(keyword.toLowerCase()) ||
              (attr['nik'] ?? '')
                  .toLowerCase()
                  .contains(keyword.toLowerCase()) ||
              (attr['nama_ortu'] ?? '')
                  .toLowerCase()
                  .contains(keyword.toLowerCase());
        }).toList();
      });
    }
  }

  List<String> generateMonthChoices({int totalMonths = 12}) {
    List<String> months = [];
    DateTime now = DateTime.now();
    for (int i = 0; i < totalMonths; i++) {
      DateTime date = DateTime(now.year, now.month - i, 1);
      String label = DateFormat('MMMM yyyy', 'id').format(date);
      months.add(label);
    }
    return months;
  }

 Future<void> exportToExcel(String selectedMonth) async {
    var excel = Excel.createExcel();
    Sheet sheetObject = excel['Laporan'];

    List<String> headers = [
      "No",
      "Nama",
      "Anak ke",
      "NIK",
      "No KK",
      "Tgl Lahir",
      "Jenis Kelamin",
      "Berat Lahir",
      "Panjang Lahir",
      "IMD",
      "Nama Ortu",
      "NIK Ortu",
      "Alamat",
      "Keterangan",
      "Tanggal Ukur",
      "Berat Badan",
      "Tinggi Badan",
      "Cara Ukur",
      "LILA",
      "LIKA"
    ];

    CellStyle headerStyle = CellStyle(
      bold: true,
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
      fontFamily: getFontFamily(FontFamily.Arial),
    );

    sheetObject.appendRow(headers);
    for (int i = 0; i < headers.length; i++) {
      var cell = sheetObject
          .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
      cell.cellStyle = headerStyle;
    }

    List<double> colWidths = [
      6,
      18,
      10,
      19,
      19,
      13,
      13,
      11,
      13,
      9,
      18,
      19,
      20,
      17,
      15,
      13,
      13,
      12,
      9,
      9,
    ];
    for (int i = 0; i < colWidths.length; i++) {
      sheetObject.setColWidth(i, colWidths[i]);
    }

    int no = 1;
    int rowIndex = 1;
    for (final anakItem in filteredAnak) {
      final anak = anakItem['attributes'];
      final perkembangans = anak['perkembangans']?['data'] ?? [];

      for (final perkembangan in perkembangans) {
        final p = perkembangan['attributes'] ?? {};
        final tgl = p['tanggal_ukur'];
        if (tgl == null || tgl == '') continue;

        final date = DateTime.tryParse(tgl);
        if (date == null) continue;

        final bulanTahun = DateFormat('MMMM yyyy', 'id').format(date);
        if (bulanTahun != selectedMonth) continue;

        List<dynamic> row = [
          no,
          anak['nama'] ?? '',
          anak['anak_ke'] ?? '',
          anak['nik'] ?? '',
          anak['no_kk'] ?? '',
          anak['tanggal_lahir'] ?? '',
          anak['jenis_kelamin'] ?? '',
          anak['berat_lahir'] ?? '',
          anak['panjang_lahir'] ?? '',
          anak['imd'] == true ? 'Ya' : 'Tidak',
          anak['nama_ortu'] ?? '',
          anak['nik_ortu'] ?? '',
          anak['alamat'] ?? '',
          anak['keterangan'] ?? '',
          p['tanggal_ukur'] ?? '',
          p['berat_badan'] ?? '',
          p['tinggi_badan'] ?? '',
          p['cara_ukur'] ?? '',
          p['lingkar_lengan'] ?? '',
          p['lingkar_kepala'] ?? '',
        ];

        sheetObject.appendRow(row);

        for (int col = 0; col < row.length; col++) {
          var cell = sheetObject.cell(
              CellIndex.indexByColumnRow(columnIndex: col, rowIndex: rowIndex));
          cell.cellStyle = (col == 1)
              ? CellStyle(
                  horizontalAlign: HorizontalAlign.Left,
                  verticalAlign: VerticalAlign.Center,
                  fontFamily: getFontFamily(FontFamily.Arial),
                )
              : CellStyle(
                  horizontalAlign: HorizontalAlign.Center,
                  verticalAlign: VerticalAlign.Center,
                  fontFamily: getFontFamily(FontFamily.Arial),
                );
        }

        rowIndex++;
        no++;
      }
    }

    Directory? directory;
    if (Platform.isAndroid) {
      directory = Directory('/storage/emulated/0/Download');
      if (!await directory.exists()) {
        directory = await getExternalStorageDirectory();
      }
    } else {
      directory = await getApplicationDocumentsDirectory();
    }

    String filePath = '${directory!.path}/laporan_posyandu.xlsx';
    List<int>? fileBytes = excel.encode();
    if (fileBytes != null) {
      final file = File(filePath);
      await file.writeAsBytes(fileBytes);
      showToastNotification(context,
          title: "Berhasil",
          description: "File disimpan di $filePath",
          style: ToastNotificationStyleType.SUCCESS);
    }
  }

  Future<String?> showMonthPickerCarousel(
      BuildContext context, List<String> months) async {
    String selectedMonth = months.first;
    return await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            const Text("Pilih Bulan",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: months.length,
                itemBuilder: (ctx, i) {
                  final isSelected = months[i] == selectedMonth;
                  return GestureDetector(
                    onTap: () => Navigator.of(ctx).pop(months[i]),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.green : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          months[i],
                          style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Laporan Posyandu"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : isError
              ? const Center(child: Text("Gagal memuat data."))
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: "Cari anak...",
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                        onChanged: filterData,
                      ),
                    ),
                    if (filteredAnak.isNotEmpty)
                      ElevatedButton.icon(
                        icon: const Icon(Icons.download),
                        label: const Text("Download Excel"),
                        onPressed: () async {
                          final months = generateMonthChoices();
                          final selected =
                              await showMonthPickerCarousel(context, months);
                          if (selected != null) {
                            await exportToExcel(selected);
                          }
                        },
                      ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: filteredAnak.isEmpty
                          ? const Center(
                              child: Text(
                                  "Belum ada data anak di posyandu ini.",
                                  style: TextStyle(
                                      fontSize: 16, color: Colors.grey)),
                            )
                          : ListView.builder(
                              itemCount: filteredAnak.length,
                              itemBuilder: (ctx, i) {
                                final attr = filteredAnak[i]['attributes'];
                                return ListTile(
                                  leading: const Icon(Icons.child_care),
                                  title: Text(attr['nama'] ?? '-'),
                                  subtitle: Text(attr['nik'] ?? '-'),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.analytics),
                                    onPressed: () {
                                      final perkembanganList =
                                          attr['perkembangans']?['data'] ?? [];
                                      showModalBottomSheet(
                                        context: context,
                                        isScrollControlled: true,
                                        backgroundColor: Colors.transparent,
                                        builder: (_) => SafeArea(
                                          child: PerkembanganSheet(
                                            namaAnak: attr['nama'] ?? '-',
                                            perkembanganList: perkembanganList,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}
