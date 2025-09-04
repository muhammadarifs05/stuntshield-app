import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:stunt_shield_app/app/networking/api_service.dart';
import 'package:stunt_shield_app/bootstrap/helpers.dart';
import '../widgets/perkembangan_sheet.dart';
import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'package:month_year_picker/month_year_picker.dart';

final Color stuntshieldGreen = const Color(0xFF24AE60);

class RekapLaporanPage extends StatefulWidget {
  final String? posyanduId;
  const RekapLaporanPage({Key? key, this.posyanduId}) : super(key: key);

  @override
  State<RekapLaporanPage> createState() => _RekapLaporanPageState();
}

class _RekapLaporanPageState extends State<RekapLaporanPage> {
  List<dynamic> dataAnak = [];
  List<dynamic> filteredAnak = [];
  bool isLoading = true;
  bool isError = false;

  // String? get activePosyanduId {
  //   return widget.posyanduId ?? Auth.user()?['posyandu']?['id']?.toString();
  // }

  @override
  void initState() {
    super.initState();
    fetchDataAnak();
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
      6, 18, 10, 19, 19, 13, 13, 11, 13, 9,
      18, 19, 20, 17, 15, 13, 13, 12, 9, 9,
    ];
    for (int i = 0; i < colWidths.length; i++) {
      sheetObject.setColWidth(i, colWidths[i]);
    }

    int no = 1;
    int rowIndex = 1;
    for (final anakItem in filteredAnak) {
      final anak = anakItem['attributes'];
      final perkembangans = anak['perkembangans']?['data'] ?? [];

      if (perkembangans.isEmpty) {
        List<dynamic> row = [
          no++,
          anak['nama'] ?? '',
          anak['anak_ke'] ?? '',
          anak['nik'] ?? '',
          anak['no_kk'] ?? '',
          anak['tanggal_lahir'] ?? '',
          anak['jenis_kelamin'] ?? '',
          anak['berat_lahir'] ?? '',
          anak['panjang_lahir'] ?? '',
          anak['imd'] == true
              ? 'Ya'
              : anak['imd'] == false
                  ? 'Tidak'
                  : '',
          anak['nama_ortu'] ?? '',
          anak['nik_ortu'] ?? '',
          anak['alamat'] ?? '',
          anak['keterangan'] ?? '',
          '',
          '',
          '',
          '',
          '',
          ''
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
        continue;
      }

      final filteredPerkembangans = perkembangans.where((perkembangan) {
        final p = perkembangan['attributes'] ?? {};
        final tgl = p['tanggal_ukur'];
        if (tgl == null || tgl == '') return false;
        final date = DateTime.tryParse(tgl);
        if (date == null) return false;
        final bulanTahun = DateFormat('MMMM yyyy', 'id').format(date);
        return bulanTahun == selectedMonth;
      }).toList();

      if (filteredPerkembangans.isEmpty) {
        continue;
      }

      for (final perkembangan in filteredPerkembangans) {
        final p = perkembangan['attributes'] ?? {};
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
          anak['imd'] == true
              ? 'Ya'
              : anak['imd'] == false
                  ? 'Tidak'
                  : '',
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
      }
      no++;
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
    String filePath = '${directory!.path}/rekap_laporan.xlsx';

    excel.setDefaultSheet('Laporan');
    excel.delete('Sheet1'); // opsional jika tidak digunakan

    List<int>? fileBytes = excel.encode();
    if (fileBytes == null) return;

    final file = File(filePath);
    await file.writeAsBytes(fileBytes);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Berhasil tersimpan di $filePath"),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 3),
      ),
    );
  }

 Future<void> fetchDataAnak() async {
    setState(() {
      isLoading = true;
      isError = false;
    });

    try {
      // final currentUser = await Auth.user();
      // final posyanduId = currentUser?.posyanduId;
      final currentUser = await Auth.user();
      var posyanduId = currentUser?.posyanduId;

      posyanduId ??= widget.posyanduId;
      if (posyanduId == null) throw Exception("Posyandu ID tidak ditemukan");

      final response = await api<ApiService>(
        (request) => request.network(
          request: (req) => req.get(
            "/anaks?filters[posyandu][id][\$eq]=$posyanduId&populate=perkembangans",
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
                  .contains(keyword.toLowerCase()) ||
              (attr['alamat'] ?? '')
                  .toLowerCase()
                  .contains(keyword.toLowerCase());
        }).toList();
      });
    }
  }

  String valueToText(dynamic value) {
    if (value == null) return '-';
    if (value is bool) return value ? 'Ya' : 'Tidak';
    return value.toString();
  }

  List<String> getAvailableMonths() {
    Set<String> months = {};
    for (final anakItem in filteredAnak) {
      final perkembangans =
          anakItem['attributes']['perkembangans']?['data'] ?? [];
      for (final perkembangan in perkembangans) {
        final p = perkembangan['attributes'] ?? {};
        final tgl = p['tanggal_ukur'];
        if (tgl != null && tgl != '') {
          final date = DateTime.tryParse(tgl);
          if (date != null) {
            final label = DateFormat('MMMM yyyy', 'id')
                .format(date);
            months.add(label);
          }
        }
      }
    }
    List<String> monthList = months.toList();
    monthList.sort((a, b) {
      final ad = DateFormat('MMMM yyyy', 'id').parse(a);
      final bd = DateFormat('MMMM yyyy', 'id').parse(b);
      return bd.compareTo(ad);
    });
    return monthList;
  }

  Future<bool?> showDownloadConfirmation(BuildContext context, String bulan) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Konfirmasi Download"),
        content: Text("Download laporan untuk bulan $bulan?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Rekap Laporan", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : isError
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Gagal memuat data anak.",
                        style: TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: fetchDataAnak,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade700,
                        ),
                        child: const Text("Coba Lagi"),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: TextField(
                        decoration: InputDecoration(
                          prefixIcon:
                              Icon(Icons.search, color: const Color.fromARGB(255, 1, 18, 2)),
                          hintText: "Cari nama, NIK, atau nama ortu...",
                           hintStyle: TextStyle(
                            color: Color(0xFFBDBDBD),
                            fontSize: 16,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 0, horizontal: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide(
                                color: const Color.fromARGB(255, 125, 208, 130), width: 1),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide(
                                color: Colors.green.shade100, width: 1),
                          ),
                        ),
                        onChanged: filterData,
                      ),
                    ),

                    Expanded(
                      child: filteredAnak.isEmpty
                          ? const Center(
                              child: Text("Data anak tidak ditemukan."))
                          : Padding(
                              padding: const EdgeInsets.all(12),
                              child: Card(
                                elevation: 4,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        ElevatedButton.icon(
                                          icon: Icon(Icons.download),
                                          label: Text("Unduh Laporan (.xlsx)"),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.green[700],
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(20)),
                                          ),
                                          onPressed: filteredAnak.isEmpty
                                              ? null
                                              : () async {
                                                  final selectedDate =
                                                      await showMonthYearPicker(
                                                    context: context,
                                                    initialDate: DateTime.now(),
                                                    firstDate: DateTime(2000),
                                                    lastDate: DateTime.now(),
                                                    locale: const Locale("id"),
                                                    builder: (context, child) {
                                                      return Theme(
                                                        data: Theme.of(context)
                                                            .copyWith(
                                                          dialogTheme:
                                                              DialogTheme(
                                                            shape:
                                                                RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          15),
                                                            ),
                                                          ),
                                                          appBarTheme:
                                                              const AppBarTheme(
                                                            centerTitle: true,
                                                          ),
                                                          colorScheme:
                                                              ColorScheme.light(
                                                            primary:
                                                                stuntshieldGreen,
                                                            onPrimary:
                                                                Colors.white,
                                                            onSurface:
                                                                Colors.black87,
                                                          ),
                                                          primaryColor:
                                                              stuntshieldGreen, // penting!
                                                          textButtonTheme:
                                                              TextButtonThemeData(
                                                            style: TextButton
                                                                .styleFrom(
                                                              foregroundColor:
                                                                  stuntshieldGreen,
                                                              textStyle:
                                                                  const TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                fontSize: 14,
                                                                letterSpacing:
                                                                    0.5,
                                                              ),
                                                            ),
                                                          ),
                                                          textTheme:
                                                              const TextTheme(
                                                            titleLarge:
                                                                TextStyle(
                                                              fontSize: 20,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                            ),
                                                            titleMedium:
                                                                TextStyle(
                                                              fontSize: 13,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              color:
                                                                  Colors.grey,
                                                              letterSpacing:
                                                                  0.5,
                                                            ),
                                                          ),
                                                        ),
                                                        child: MediaQuery(
                                                          data: MediaQuery.of(
                                                                  context)
                                                              .copyWith(
                                                            size: const Size(
                                                                400, 400),
                                                            textScaler:
                                                                TextScaler
                                                                    .linear(
                                                                        1.1),
                                                          ),
                                                          child: child!,
                                                        ),
                                                      );
                                                    },
                                                  );

                                                  if (selectedDate != null) {
                                                    final selectedMonth =
                                                        DateFormat("MMMM yyyy",
                                                                "id")
                                                            .format(
                                                                selectedDate);
                                                    final confirm =
                                                        await showDownloadConfirmation(
                                                            context,
                                                            selectedMonth);
                                                    if (confirm == true) {
                                                      await exportToExcel(
                                                          selectedMonth);
                                                    }
                                                  }
                                                },
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Expanded(
                                      child: SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            SingleChildScrollView(
                                              scrollDirection: Axis.vertical,
                                              child: DataTable(
                                                columnSpacing: 20,
                                                headingRowColor:
                                                    WidgetStateColor
                                                        .resolveWith(
                                                  (states) =>
                                                      Colors.green.shade100,
                                                ),
                                                border: TableBorder.all(
                                                  color: Colors.grey.shade200,
                                                  borderRadius:
                                                      BorderRadius.circular(16),
                                                ),
                                                columns: [
                                                  DataColumn(
                                                    label: SizedBox(
                                                      width: 30,
                                                      child: Center(
                                                        child: Text(
                                                          'No',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataColumn(
                                                    label: SizedBox(
                                                      width: 140,
                                                      child: Center(
                                                        child: Text(
                                                          'Nama',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataColumn(
                                                    label: SizedBox(
                                                      width: 110,
                                                      child: Center(
                                                        child: Text(
                                                          'Laporan\nPer Bulan',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataColumn(
                                                    label: SizedBox(
                                                      width: 65,
                                                      child: Center(
                                                        child: Text(
                                                          'Anak ke',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataColumn(
                                                    label: SizedBox(
                                                      width: 185,
                                                      child: Center(
                                                        child: Text(
                                                          'NIK',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataColumn(
                                                    label: SizedBox(
                                                      width: 185,
                                                      child: Center(
                                                        child: Text(
                                                          'No KK',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataColumn(
                                                    label: SizedBox(
                                                      width: 100,
                                                      child: Center(
                                                        child: Text(
                                                          'Tgl Lahir',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataColumn(
                                                    label: SizedBox(
                                                      width: 100,
                                                      child: Center(
                                                        child: Text(
                                                          'Jenis Kelamin',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataColumn(
                                                    label: SizedBox(
                                                      width: 90,
                                                      child: Center(
                                                        child: Text(
                                                          'Berat Lahir\n(kg)',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataColumn(
                                                    label: SizedBox(
                                                      width: 96,
                                                      child: Center(
                                                        child: Text(
                                                          'Panjang Lahir\n(cm)',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataColumn(
                                                    label: SizedBox(
                                                      width: 60,
                                                      child: Center(
                                                        child: Text(
                                                          'IMD',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataColumn(
                                                    label: SizedBox(
                                                      width: 130,
                                                      child: Center(
                                                        child: Text(
                                                          'Nama Ortu',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataColumn(
                                                    label: SizedBox(
                                                      width: 185,
                                                      child: Center(
                                                        child: Text(
                                                          'NIK Ortu',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataColumn(
                                                    label: SizedBox(
                                                      width: 120,
                                                      child: Center(
                                                        child: Text(
                                                          'No HP Ortu',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataColumn(
                                                    label: SizedBox(
                                                      width: 150,
                                                      child: Center(
                                                        child: Text(
                                                          'Alamat',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  DataColumn(
                                                    label: SizedBox(
                                                      width: 120,
                                                      child: Center(
                                                        child: Text(
                                                          'Keterangan',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                                rows: List.generate(
                                                    filteredAnak.length,
                                                    (index) {
                                                  final anak =
                                                      filteredAnak[index]
                                                          ['attributes'];
                                                  return DataRow(
                                                    cells: [
                                                      DataCell(
                                                        SizedBox(
                                                          width: 30,
                                                          child: Center(
                                                            child: Text(
                                                              '${index + 1}',
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                          width: 140,
                                                          child:
                                                              SingleChildScrollView(
                                                            scrollDirection:
                                                                Axis.horizontal,
                                                            child: Text(
                                                              valueToText(
                                                                  anak['nama']),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                          width: 110,
                                                          child: Center(
                                                            child: IconButton(
                                                              icon: Icon(
                                                                  Icons
                                                                      .analytics,
                                                                  color: Colors
                                                                          .green[
                                                                      700]),
                                                              tooltip:
                                                                  'Laporan Per Bulanan',
                                                              onPressed: () {
                                                                final perkembanganList =
                                                                    filteredAnak[index]['attributes']['perkembangans']
                                                                            ?[
                                                                            'data'] ??
                                                                        [];
                                                                showModalBottomSheet(
                                                                  context:
                                                                      context,
                                                                  isScrollControlled:
                                                                      true,
                                                                  backgroundColor:
                                                                      Colors
                                                                          .transparent,
                                                                  builder:
                                                                      (context) =>
                                                                          PerkembanganSheet(
                                                                    namaAnak:
                                                                        valueToText(
                                                                            anak['nama']),
                                                                    perkembanganList:
                                                                        perkembanganList,
                                                                  ),
                                                                );
                                                              },
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                          width: 65,
                                                          child: Center(
                                                            child: Text(
                                                              valueToText(anak[
                                                                  'anak_ke']),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                          width: 185,
                                                          child: Center(
                                                            child:
                                                                SingleChildScrollView(
                                                              scrollDirection:
                                                                  Axis.horizontal,
                                                              child: Text(
                                                                valueToText(
                                                                    anak[
                                                                        'nik']),
                                                                softWrap: false,
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                          width: 185,
                                                          child: Center(
                                                            child:
                                                                SingleChildScrollView(
                                                              scrollDirection:
                                                                  Axis.horizontal,
                                                              child: Text(
                                                                valueToText(anak[
                                                                    'no_kk']),
                                                                softWrap: false,
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                          width: 100,
                                                          child: Center(
                                                            child: Text(
                                                              valueToText(anak[
                                                                  'tanggal_lahir']),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                          width: 100,
                                                          child: Center(
                                                            child: Text(
                                                              valueToText(anak[
                                                                  'jenis_kelamin']),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                          width: 90,
                                                          child: Center(
                                                            child: Text(
                                                              valueToText(anak[
                                                                  'berat_lahir']),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                          width: 96,
                                                          child: Center(
                                                            child: Text(
                                                              valueToText(anak[
                                                                  'panjang_lahir']),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                          width: 60,
                                                          child: Center(
                                                            child: Text(
                                                              anak['imd'] ==
                                                                      true
                                                                  ? 'Ya'
                                                                  : anak['imd'] ==
                                                                          false
                                                                      ? 'Tidak'
                                                                      : '-',
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                          width: 130,
                                                          child: Center(
                                                            child:
                                                                SingleChildScrollView(
                                                              scrollDirection:
                                                                  Axis.horizontal,
                                                              child: Text(
                                                                valueToText(anak[
                                                                    'nama_ortu']),
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                          width: 185,
                                                          child: Center(
                                                            child:
                                                                SingleChildScrollView(
                                                              scrollDirection:
                                                                  Axis.horizontal,
                                                              child: Text(
                                                                valueToText(anak[
                                                                    'nik_ortu']),
                                                                softWrap: false,
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                          width: 120,
                                                          child: Center(
                                                            child: Text(
                                                              valueToText(anak[
                                                                  'no_hp_ortu']),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                          width: 150,
                                                          child: Center(
                                                            child:
                                                                SingleChildScrollView(
                                                              scrollDirection:
                                                                  Axis.horizontal,
                                                              child: Text(
                                                                valueToText(anak[
                                                                    'alamat']),
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                          width: 120,
                                                          child: Center(
                                                            child: Text(
                                                              valueToText(anak[
                                                                  'keterangan']),
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  );
                                                }),
                                              ),
                                            ),
                                            const SizedBox(height: 11), // 🔹 Tambahan spacing
                                            const Text(
                                              "*Geser tabel untuk melihat data lengkap", // 🔹 Tambahan notifikasi
                                              style: TextStyle(
                                                fontSize: 15,
                                                color: Colors.grey,
                                                fontStyle: FontStyle.italic,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        )
                      ]
                    ),                  
                  );      
    }
  }
