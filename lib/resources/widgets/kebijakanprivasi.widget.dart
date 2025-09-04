import 'package:flutter/material.dart';

final Color stuntshieldGreen = const Color(0xFF24AE60);

class KebijakanPrivasiPage extends StatelessWidget {
  const KebijakanPrivasiPage({Key? key}) : super(key: key);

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
        title: const Text("Kebijakan Privasi"),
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
                _sectionTitle("Kebijakan Privasi"),
                _paragraph(
                    "Kebijakan Privasi untuk Aplikasi Mobile Stunt Shield"),
                _sectionTitle("1. Pengumpulan Informasi Pribadi"),
                _listItem(
                    "Saat Anda menggunakan aplikasi Stunt Shield, kami dapat mengumpulkan informasi pribadi yang Anda berikan secara sukarela, seperti nama, alamat email, tanggal lahir, dan informasi kontak lainnya."),
                _listItem(
                    "Kami juga dapat mengumpulkan informasi non-pribadi, seperti data demografis atau statistik penggunaan aplikasi, untuk tujuan analisis dan peningkatan layanan."),
                _sectionTitle("2. Penggunaan Informasi"),
                _listItem(
                    "Informasi pribadi yang Anda berikan dapat digunakan untuk memberikan rekomendasi resep bergizi dan menghitung status gizi balita."),
                _listItem(
                    "Kami dapat menggunakan informasi non-pribadi untuk analisis dan pengembangan produk, serta untuk menyempurnakan pengalaman pengguna."),
                _sectionTitle("3. Keamanan"),
                _listItem(
                    "Kami akan menjaga kerahasiaan informasi pribadi yang Anda berikan dan mengimplementasikan langkah-langkah keamanan yang wajar untuk melindungi data tersebut dari akses yang tidak sah atau penggunaan yang tidak sah."),
                _listItem(
                    "Namun, harap diingat bahwa tidak ada metode transmisi data melalui internet atau metode penyimpanan elektronik yang 100% aman. Meskipun kami berusaha melindungi informasi pribadi Anda, kami tidak dapat menjamin keamanan mutlak."),
                _sectionTitle("4. Pengungkapan kepada Pihak Ketiga"),
                _listItem(
                    "Kami tidak akan membagikan informasi pribadi Anda kepada pihak ketiga tanpa izin Anda, kecuali jika diwajibkan oleh hukum atau jika diperlukan untuk memberikan layanan yang Anda minta."),
                _listItem(
                    "Kami dapat menggunakan layanan pihak ketiga untuk membantu dalam pengumpulan dan pengolahan informasi, tetapi mereka diatur oleh perjanjian kerahasiaan dan hanya akan menggunakan informasi sesuai dengan instruksi kami."),
                _sectionTitle("5. Perubahan Kebijakan Privasi"),
                _listItem(
                    "Kebijakan privasi ini dapat diperbarui dari waktu ke waktu. Setiap perubahan akan diumumkan melalui pembaruan aplikasi atau pemberitahuan di situs web kami."),
                _listItem(
                    "Dengan melanjutkan penggunaan aplikasi setelah perubahan kebijakan privasi ini, Anda menyetujui perubahan tersebut."),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
