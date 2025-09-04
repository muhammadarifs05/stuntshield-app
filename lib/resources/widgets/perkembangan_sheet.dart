import 'package:flutter/material.dart';

class PerkembanganSheet extends StatefulWidget {
  final String namaAnak;
  final List<dynamic> perkembanganList;

  const PerkembanganSheet({
    Key? key,
    required this.namaAnak,
    required this.perkembanganList,
  }) : super(key: key);

  @override
  State<PerkembanganSheet> createState() => _PerkembanganSheetState();
}

class _PerkembanganSheetState extends State<PerkembanganSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnim;
  late Animation<Offset> _offsetAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _opacityAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _offsetAnim =
        Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String valueToText(dynamic value) {
    if (value == null) return '-';
    if (value is bool) return value ? 'Ya' : 'Tidak';
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final perkembanganList = widget.perkembanganList;
    return FadeTransition(
      opacity: _opacityAnim,
      child: SlideTransition(
        position: _offsetAnim,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [BoxShadow(blurRadius: 18, color: Colors.black12)],
          ),
          child: SafeArea(
            top: false,
            child: DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.7,
              minChildSize: 0.4,
              maxChildSize: 0.95,
              builder: (context, scrollController) => Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Container(
                      width: 48,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  Text(
                    'Laporan Data Per Bulan\n${widget.namaAnak}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: perkembanganList.isEmpty
                        ? const Center(
                            child: Text("Belum ada data perkembangan."))
                        : SingleChildScrollView(
                            controller: scrollController,
                            scrollDirection: Axis.horizontal,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.vertical,
                              child: DataTable(
                                headingRowColor:
                                    WidgetStateProperty.all(Colors.green[50]),
                                border: TableBorder.all(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                columns: const [
                                  DataColumn(
                                      label: Center(
                                          child: Text('No',
                                              style: TextStyle(
                                                  fontWeight:
                                                      FontWeight.bold)))),
                                  DataColumn(
                                      label: Center(
                                          child: Text('Tanggal Ukur',
                                              style: TextStyle(
                                                  fontWeight:
                                                      FontWeight.bold)))),
                                  DataColumn(
                                      label: Center(
                                          child: Text('Berat (kg)',
                                              style: TextStyle(
                                                  fontWeight:
                                                      FontWeight.bold)))),
                                  DataColumn(
                                      label: Center(
                                          child: Text('Tinggi (cm)',
                                              style: TextStyle(
                                                  fontWeight:
                                                      FontWeight.bold)))),
                                  DataColumn(
                                      label: Center(
                                          child: Text('Cara Ukur',
                                              style: TextStyle(
                                                  fontWeight:
                                                      FontWeight.bold)))),
                                  DataColumn(
                                      label: Center(
                                          child: Text('LILA (cm)',
                                              style: TextStyle(
                                                  fontWeight:
                                                      FontWeight.bold)))),
                                  DataColumn(
                                      label: Center(
                                          child: Text('LIKA (cm)',
                                              style: TextStyle(
                                                  fontWeight:
                                                      FontWeight.bold)))),
                                ],
                                rows:
                                    List.generate(perkembanganList.length, (i) {
                                  final p = perkembanganList[i]['attributes'];
                                  return DataRow(
                                    cells: [
                                      DataCell(Center(child: Text('${i + 1}'))),
                                      DataCell(Center(
                                          child: Text(
                                              valueToText(p['tanggal_ukur'])))),
                                      DataCell(Center(
                                          child: Text(
                                              valueToText(p['berat_badan'])))),
                                      DataCell(Center(
                                          child: Text(
                                              valueToText(p['tinggi_badan'])))),
                                      DataCell(Center(
                                          child: Text(
                                              valueToText(p['cara_ukur'])))),
                                      DataCell(Center(
                                          child: Text(valueToText(
                                              p['lingkar_lengan'])))),
                                      DataCell(Center(
                                          child: Text(valueToText(
                                              p['lingkar_kepala'])))),
                                    ],
                                  );
                                }),
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.red),
                    label: const Text('Tutup',
                        style: TextStyle(color: Colors.red)),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
