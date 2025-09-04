import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class GrafikPerkembanganPage extends StatelessWidget {
  final String namaAnak;
  final List<Map<String, dynamic>> riwayat;

  const GrafikPerkembanganPage({
    Key? key,
    required this.namaAnak,
    required this.riwayat,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Data parsing
    final List<_DataPerkembangan> dataBerat = [];
    final List<_DataPerkembangan> dataTinggi = [];

    for (final item in riwayat) {
      final attr = item['attributes'];
      final tanggalUkur = DateTime.tryParse(attr['tanggal_ukur'] ?? '');
      if (tanggalUkur == null) continue;

      dataBerat.add(_DataPerkembangan(
          tanggalUkur, (attr['berat_badan'] ?? 0).toDouble()));
      dataTinggi.add(_DataPerkembangan(
          tanggalUkur, (attr['tinggi_badan'] ?? 0).toDouble()));
    }

    dataTinggi.sort((a, b) => a.tanggal.compareTo(b.tanggal));
    dataBerat.sort((a, b) => a.tanggal.compareTo(b.tanggal));

    // Standar WHO
    // Otomatis mengikuti data, tetap dibatasi biar proporsional
   final double minTinggi = dataTinggi.isNotEmpty
        ? (dataTinggi.map((e) => e.nilai).reduce((a, b) => a < b ? a : b) - 5)
            .clamp(0, 130)
        : 0;
    final double maxTinggi = dataTinggi.isNotEmpty
        ? (dataTinggi.map((e) => e.nilai).reduce((a, b) => a > b ? a : b) + 5)
            .clamp(0, 130)
        : 130;
    final double minBerat = dataBerat.isNotEmpty
        ? (dataBerat.map((e) => e.nilai).reduce((a, b) => a < b ? a : b) - 1)
            .clamp(0, 30)
        : 0;
    final double maxBerat = dataBerat.isNotEmpty
        ? (dataBerat.map((e) => e.nilai).reduce((a, b) => a > b ? a : b) + 1)
            .clamp(0, 30)
        : 30;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: BackButton(color: Colors.green),
        title: const Text(
          "Monitoring",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Perkembangan $namaAnak',
            style: const TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 18),
           _GrowthChartCard(
            title: "Progress Tinggi Badan",
            data: dataTinggi,
            yAxisLabel: "Tinggi Badan (cm)",
            minY: minTinggi,
            maxY: maxTinggi,
            color: Colors.green,
            highlightColor: Colors.orange,
          ),
          const SizedBox(height: 18),
          _GrowthChartCard(
            title: "Progress Berat Badan",
            data: dataBerat,
            yAxisLabel: "Berat Badan (kg)",
            minY: minBerat,
            maxY: maxBerat,
            color: Colors.green,
            highlightColor: Colors.orange,
          ),
          const SizedBox(height: 12),
          const Text(
            'Pengukuran dan grafik berdasarkan standar pertumbuhan WHO bayi usia 0-1 tahun.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _GrowthChartCard extends StatelessWidget {
  final String title;
  final List<_DataPerkembangan> data;
  final String yAxisLabel;
  final double minY;
  final double maxY;
  final Color color;
  final Color highlightColor;

  const _GrowthChartCard({
    required this.title,
    required this.data,
    required this.yAxisLabel,
    required this.minY,
    required this.maxY,
    required this.color,
    required this.highlightColor,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String summary = '';
    if (data.isNotEmpty) {
      final last = data.last.nilai;
      final prev = data.length > 1 ? data[data.length - 2].nilai : null;
      if (prev != null) {
        final selisih = last - prev;
        if (selisih > 0) {
          summary = "Terakhir: $last (Naik ${selisih.abs()} dari sebelumnya)";
        } else if (selisih < 0) {
          summary = "Terakhir: $last (Turun ${selisih.abs()} dari sebelumnya)";
        } else {
          summary = "Terakhir: $last (Tidak berubah)";
        }
      } else {
        summary = "Terakhir: $last";
      }
    }

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            if (summary.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2, bottom: 8),
                child: Text(summary,
                    style: TextStyle(color: Colors.grey[700], fontSize: 13)),
              ),
            if (data.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 36.0),
                child: Center(child: Text("Belum ada data")),
              )
            else
              SingleChildScrollView(
                 scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: (data.length * 65).toDouble().clamp(340, 800),
                  height: 200,
                  child: SfCartesianChart(
                    tooltipBehavior: TooltipBehavior(enable: true),
                    zoomPanBehavior: ZoomPanBehavior(
                      enablePinching: true,
                      enablePanning: true,
                      zoomMode: ZoomMode.xy, // <--- XY: geser kiri-kanan dan atas-bawah!
                    ),
                    primaryXAxis: DateTimeAxis(
                      intervalType:
                          DateTimeIntervalType.months, // <-- per bulan!
                      dateFormat:
                          DateFormat('MMM'), // <-- hanya "Jun", "Jul", dst
                      majorGridLines: const MajorGridLines(
                          width: 0.5, color: Colors.black12),
                      axisLine:
                          const AxisLine(width: 0.5, color: Colors.black26),
                      minimum: data.first.tanggal,
                      maximum: data.last.tanggal,
                    ),
                    primaryYAxis: NumericAxis(
                      minimum: minY,
                      maximum: maxY,
                      interval: max(0.01, (maxY - minY) / 4),
                      labelFormat: '{value}',
                      title: AxisTitle(
                          text: yAxisLabel,
                          textStyle: const TextStyle(fontSize: 13)),
                      majorGridLines: const MajorGridLines(
                          width: 0.5, color: Colors.black12),
                    ),
                    series: <LineSeries<_DataPerkembangan, DateTime>>[
                      LineSeries<_DataPerkembangan, DateTime>(
                        dataSource: data,
                        xValueMapper: (d, _) => d.tanggal,
                        yValueMapper: (d, _) => d.nilai,
                        color: color,
                        width: 2.5,
                        markerSettings: MarkerSettings(
                          isVisible: true,
                          height: 13,
                          width: 13,
                          borderColor: Colors.white,
                          borderWidth: 2.5,
                          shape: DataMarkerType.circle,
                        ),
                        // Marker titik terakhir beda warna
                        pointColorMapper: (point, idx) =>
                            idx == (data.length - 1) ? highlightColor : color,
                       dataLabelSettings: DataLabelSettings(
                          isVisible: true,
                          labelAlignment: ChartDataLabelAlignment.top,
                          builder: (dynamic data,
                              ChartPoint<dynamic> point,
                              ChartSeries<dynamic, dynamic> series,
                              int pointIndex,
                              int seriesIndex) {
                            final tanggal = (data as _DataPerkembangan).tanggal;
                            final nilai = (data as _DataPerkembangan).nilai;
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  nilai.toStringAsFixed(0),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                                Text(
                                  DateFormat('dd').format(tanggal),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DataPerkembangan {
  final DateTime tanggal;
  final double nilai;

  _DataPerkembangan(this.tanggal, this.nilai);
}
