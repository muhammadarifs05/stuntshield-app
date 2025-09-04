import 'package:flutter/material.dart';

final Color stuntshieldGreen = const Color(0xFF24AE60);
class PersyaratanPenggunaPage extends StatelessWidget {
  const PersyaratanPenggunaPage({Key? key}) : super(key: key);

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 20.0, bottom: 8.0),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _paragraph(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Text(
        text,
        textAlign: TextAlign.justify,
        style: const TextStyle(
          fontSize: 16,
          height: 1.6,
        ),
      ),
    );
  }

  Widget _listItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("• ", style: TextStyle(fontSize: 16)),
          Expanded(
            child: Text(
              text,
              textAlign: TextAlign.justify,
              style: const TextStyle(fontSize: 16, height: 1.6),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDarkMode ? Colors.grey[900] : Colors.grey[100];
    final cardColor = isDarkMode ? Colors.grey[850] : Colors.white;
    final textColor = isDarkMode ? Colors.white : Colors.black;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Persyaratan Pengguna"),
        backgroundColor: stuntshieldGreen,
        foregroundColor: textColor,
        elevation: 1,
      ),
      backgroundColor: backgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          color: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle("Persyaratan Pengguna"),
                _paragraph(
                    "Persyaratan Pengguna untuk Aplikasi Mobile Stunt Shield"),
                _sectionTitle("1. Penggunaan Aplikasi"),
                _listItem(
                    "Aplikasi Stunt Shield hanya boleh digunakan untuk tujuan yang sah dan sesuai dengan persyaratan ini."),
                _listItem(
                    "Anda setuju untuk tidak menggunakan aplikasi untuk tujuan ilegal atau melanggar hak-hak orang lain."),
                _sectionTitle("2. Ketersediaan dan Dukungan"),
                _listItem(
                    "Kami berusaha menjaga ketersediaan dan keberlanjutan aplikasi, namun kami tidak menjamin bahwa aplikasi akan selalu berjalan tanpa gangguan atau kesalahan."),
                _listItem(
                    "Dukungan teknis akan disediakan sesuai kemampuan kami, dan kami akan berusaha menjawab pertanyaan atau masalah yang Anda laporkan secepat mungkin."),
                _sectionTitle("3. Kewajiban Pengguna"),
                _listItem(
                    "Anda bertanggung jawab sepenuhnya atas penggunaan aplikasi dan akun Anda."),
                _listItem(
                    "Anda setuju untuk tidak melanggar hak kekayaan intelektual kami atau pihak ketiga lainnya dalam penggunaan aplikasi."),
                _sectionTitle("4. Perubahan Persyaratan"),
                _listItem(
                    "Persyaratan pengguna ini dapat diperbarui dari waktu ke waktu."),
                _listItem(
                    "Setiap perubahan akan diumumkan melalui pembaruan aplikasi atau pemberitahuan di situs web kami."),
                _listItem(
                    "Dengan melanjutkan penggunaan aplikasi setelah perubahan persyaratan ini, Anda menyetujui perubahan tersebut."),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
