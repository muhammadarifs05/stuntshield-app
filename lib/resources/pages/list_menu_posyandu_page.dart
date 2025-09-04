import 'package:flutter/material.dart';
import 'package:stunt_shield_app/resources/pages/pendataan_anak_page.dart';
import 'package:stunt_shield_app/resources/pages/daftar_anak_page.dart';
import 'package:stunt_shield_app/resources/pages/perkembangan_anak_page.dart';
import 'package:stunt_shield_app/resources/pages/rekap_laporan_page.dart';
import 'package:stunt_shield_app/app/networking/api_service.dart';

final Color stuntshieldGreen = const Color(0xFF24AE60);

class ListMenuPosyanduPage extends StatefulWidget {
  const ListMenuPosyanduPage({Key? key}) : super(key: key);

  @override
  State<ListMenuPosyanduPage> createState() => _ListMenuPosyanduPageState();
}

class _ListMenuPosyanduPageState extends State<ListMenuPosyanduPage> {

  Map<String, dynamic>? _posyanduData;

  @override
  void initState() {
    super.initState();
    fetchPosyanduData();
  }

  Future<void> fetchPosyanduData() async {
    try {
      final data = await ApiService().get('/users/me?populate=posyandu');

      setState(() {
        _posyanduData = data['posyandu'];
      });
    } catch (e) {
      debugPrint('Gagal memuat data posyandu: $e');
    }
  }

  Widget buildPosyanduInfoCard() {
    if (_posyanduData == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: stuntshieldGreen),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_posyanduData!['nama'] ?? '-'}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  _posyanduData!['alamat'] ?? '-',
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _navigateTo(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

 Widget buildMenuCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: stuntshieldGreen, // Warna hijau default aplikasi
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(2, 2),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.transparent,
            ),
            child: Icon(icon, color: Colors.white, size: 48),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 36,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: stuntshieldGreen,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      textStyle: const TextStyle(fontSize: 14),
                    ),
                    onPressed: onTap,
                    child: const Text("Lihat"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuItems = [
      {
        'title': 'Pengukuran Anak',
        'icon': Icons.edit_note,
        'page': const PendataanAnakPage(),
      },
      {
        'title': 'Daftar Data Anak',
        'icon': Icons.face_rounded,
        'page': const DaftarAnakPage(),
      },
      {
        'title': 'Perkembangan Anak',
        'icon': Icons.insert_chart_rounded,
        'page': const PerkembanganAnakPage(),
      },
      {
        'title': 'Rekap Laporan',
        'icon': Icons.description,
        'page': const RekapLaporanPage(),
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('List'),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          buildPosyanduInfoCard(),
          ...menuItems.map((item) => buildMenuCard(
                context: context,
                icon: item['icon'] as IconData,
                title: item['title'] as String,
                onTap: () => _navigateTo(context, item['page'] as Widget),
              )),
        ],
      ),
    );
  }
}
