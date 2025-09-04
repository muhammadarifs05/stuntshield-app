import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:stunt_shield_app/resources/pages/edit_anak_page.dart';
import 'package:stunt_shield_app/app/networking/api_service.dart';
import 'package:stunt_shield_app/bootstrap/helpers.dart';
import 'package:stunt_shield_app/resources/pages/tambah_anak_page.dart';

class DaftarAnakPage extends StatefulWidget {
  final String? posyanduId;
  const DaftarAnakPage({Key? key, this.posyanduId}) : super(key: key);

  @override
  State<DaftarAnakPage> createState() => _DaftarAnakPageState();
}

class ModernField extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? iconColor;

  const ModernField({
    Key? key,
    required this.icon,
    required this.label,
    required this.value,
    this.iconColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor ?? Colors.indigo, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: Colors.grey[600], fontSize: 13)),
                const SizedBox(height: 1.5),
                Text(value,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DaftarAnakPageState extends State<DaftarAnakPage> {
  final Color stuntshieldGreen = const Color(0xFF24AE60);
  bool isLoading = true;
  List<dynamic> anakList = [];
  String searchQuery = '';

  // String? get activePosyanduId {
  //   return widget.posyanduId ?? Auth.user()?['posyandu']?['id']?.toString();
  // }

  @override
  void initState() {
    super.initState();
    fetchAnakWithPerkembangan();
  }

  Future<void> fetchAnakWithPerkembangan() async {
    setState(() => isLoading = true);

    // Ambil user login sekarang
    final currentUser = await Auth.user();
    var posyanduId = currentUser?.posyanduId;

    posyanduId ??= widget.posyanduId;

    if (posyanduId == null) {
      showToastNotification(
        context,
        title: "Error",
        description: "ID Posyandu tidak ditemukan.",
        style: ToastNotificationStyleType.WARNING,
      );
      setState(() => isLoading = false);
      return;
    }

    final response = await api<ApiService>((request) => request.network(
          request: (req) => req.get(
              '/anaks?filters[posyandu][id]=${posyanduId}&populate=perkembangans'),
        ));

    if (response != null && response['data'] != null) {
      setState(() {
        anakList = response['data'];
        isLoading = false;
      });
    } else {
      showToastNotification(context,
          title: "Gagal",
          description: "Gagal memuat data anak.",
          style: ToastNotificationStyleType.DANGER);
      setState(() => isLoading = false);
    }
  }

 Future<void> _onEditAnak(dynamic anak) async {
  final edit = await showDialog<bool>(
      context: context,
      builder: (context) {
        int? selectedIndex; // 0 = Batal, 1 = Ya

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: const Text(
                "Edit Anak",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              content: const Text(
                "Apakah kamu yakin ingin mengedit data anak ini?",
                style: TextStyle(fontSize: 16),
              ),
              actionsAlignment: MainAxisAlignment.end,
              actions: [
                GestureDetector(
                  onTap: () {
                    setState(() => selectedIndex = 0);
                    Future.delayed(const Duration(milliseconds: 150), () {
                      Navigator.of(context).pop(false);
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: selectedIndex == 0
                          ? stuntshieldGreen
                          : Colors.transparent,
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      "Batal",
                      style: TextStyle(
                        fontSize: 16,
                        color: selectedIndex == 0 ? Colors.white : Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () {
                    setState(() => selectedIndex = 1);
                    Future.delayed(const Duration(milliseconds: 150), () {
                      Navigator.of(context).pop(true);
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: selectedIndex == 1
                          ? stuntshieldGreen
                          : Colors.transparent,
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      "Ya",
                      style: TextStyle(
                        fontSize: 16,
                        color: selectedIndex == 1 ? Colors.white : Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (edit == true) {
      try {
        // Navigasi ke halaman EditAnakPage dan tunggu hasilnya
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EditAnakPage(anak: anak),
          ),
        );

        // Jika halaman edit berhasil menyimpan, lakukan refresh
        if (result == true) {
          showToastNotification(
            context,
            title: "Berhasil",
            description: "Data anak berhasil diperbarui.",
            style: ToastNotificationStyleType.SUCCESS,
          );
          fetchAnakWithPerkembangan(); // misalnya ini fungsi untuk ambil ulang data anak
        }
      } catch (e) {
        showToastNotification(
          context,
          title: "Gagal",
          description: "Terjadi kesalahan saat mengedit data.",
          style: ToastNotificationStyleType.DANGER,
        );
      }
    }
  }


  void _konfirmasiHapusAnak(BuildContext context, int anakId) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) {
        int? selectedIndex; // 0 = Batal, 1 = Ya

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: const Text(
                "Hapus Anak",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              content: const Text(
                "Apakah kamu yakin ingin menghapus data anak ini?",
                style: TextStyle(fontSize: 16),
              ),
              actionsAlignment: MainAxisAlignment.end,
              actions: [
                GestureDetector(
                  onTap: () {
                    setState(() => selectedIndex = 0);
                    Future.delayed(const Duration(milliseconds: 150), () {
                      Navigator.of(context).pop(false);
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: selectedIndex == 0
                          ? stuntshieldGreen
                          : Colors.transparent,
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      "Batal",
                      style: TextStyle(
                        fontSize: 16,
                        color: selectedIndex == 0 ? Colors.white : Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () {
                    setState(() => selectedIndex = 1);
                    Future.delayed(const Duration(milliseconds: 150), () {
                      Navigator.of(context).pop(true);
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: selectedIndex == 1
                          ? stuntshieldGreen
                          : Colors.transparent,
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      "Ya",
                      style: TextStyle(
                        fontSize: 16,
                        color: selectedIndex == 1 ? Colors.white : Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (konfirmasi == true) {
      try {
        await ApiService().deleteAnak(anakId);

        setState(() {
          anakList.removeWhere((anak) => anak['id'] == anakId);
        });

        showToastNotification(
          context,
          title: "Berhasil",
          description: "Data anak berhasil dihapus.",
          style: ToastNotificationStyleType.SUCCESS,
        );
      } catch (e) {
        showToastNotification(
          context,
          title: "Gagal",
          description: "Terjadi kesalahan saat menghapus data.",
          style: ToastNotificationStyleType.DANGER,
        );
      }
    }
  }

  // void _onDeleteAnak(dynamic anak) async {
  //   final confirm = await showDialog<bool>(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: const Text("Konfirmasi Hapus"),
  //       content: Text(
  //           "Apakah kamu yakin ingin menghapus data anak atas nama \"${anak['attributes']['nama']}\"?"),
  //       actions: [
  //         TextButton(
  //             onPressed: () => Navigator.of(context).pop(false),
  //             child: const Text("Batal")),
  //         ElevatedButton(
  //             onPressed: () => Navigator.of(context).pop(true),
  //             child: const Text("Hapus")),
  //       ],
  //     ),
  //   );

  //   if (confirm != true) return;

    // Ganti dengan pemanggilan API untuk menghapus anak
  //   showToastNotification(
  //     context,
  //     title: "Berhasil",
  //     description: "Data anak berhasil dihapus (simulasi)",
  //     style: ToastNotificationStyleType.SUCCESS,
  //   );
  // }

  void _showDetailAnakBottomSheet(dynamic anak) {
    final attr = anak['attributes'];
    final nama = attr['nama'] ?? '-';
    final nik = attr['nik'] ?? '-';
    final alamat = attr['alamat'] ?? '-';
    final anakKe = attr['anak_ke']?.toString() ?? '-';
    final lahir = attr['tanggal_lahir'] ?? '-';
    final jk = attr['jenis_kelamin'] ?? '-';
    final noKk = attr['no_kk'] ?? '-';
    final beratLahir = attr['berat_lahir']?.toString() ?? '-';
    final panjangLahir = attr['panjang_lahir']?.toString() ?? '-';
    final imd = (attr['imd'] == true || attr['imd'] == '1') ? 'Ya' : 'Tidak';
    final namaOrtu = attr['nama_ortu'] ?? '-';
    final nikOrtu = attr['nik_ortu'] ?? '-';
    final noHpOrtu = attr['no_hp_ortu'] ?? '-';
    final keterangan = (attr['keterangan']?.toString().isNotEmpty ?? false)
        ? attr['keterangan']
        : '-';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        minChildSize: 0.45,
        maxChildSize: 0.95,
        initialChildSize: 0.82,
        builder: (context, scrollController) => 
        SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle Bar + Tombol Tutup
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 46,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 16, top: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, size: 26),
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.of(context).pop(),
                  )
                ],
              ),
              // Profil Anak
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: jk == 'Laki-laki'
                        ? Theme.of(context).primaryColor
                        : Colors.pinkAccent,
                    child: Icon(
                      jk == 'Laki-laki' ? Icons.boy : Icons.girl,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(nama,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        Text("NIK: $nik",
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Colors.grey[700],
                                )),
                        const SizedBox(height: 3),
                        Text("Anak ke-$anakKe • $jk",
                            style: Theme.of(context).textTheme.bodySmall),
                        Text("Lahir: $lahir",
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Card(
                elevation: 0,
                color: Colors.blueGrey[50],
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                margin: EdgeInsets.zero,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.home, color: Colors.indigo, size: 26),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Alamat",
                                style: Theme.of(context).textTheme.labelMedium),
                            const SizedBox(height: 2),
                            Text(alamat,
                                style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Section Judul
              Padding(
                padding: const EdgeInsets.only(bottom: 8, top: 0),
                child: Text(
                  "Informasi Anak",
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo[800],
                      letterSpacing: 0.1,
                      fontSize: 18),
                ),
              ),
              const SizedBox(height: 2),
              Divider(
                thickness: 1.2,
                color: Colors.grey[200],
              ),
              const SizedBox(height: 10),

              // Data Anak
              ModernField(
                icon: Icons.badge,
                label: "No KK",
                value: noKk,
              ),
              ModernField(
                icon: Icons.monitor_weight_outlined,
                label: "Berat Lahir (kg)",
                value: beratLahir,
              ),
              ModernField(
                icon: Icons.straighten,
                label: "Panjang Lahir (cm)",
                value: panjangLahir,
              ),
              ModernField(
                icon: Icons.baby_changing_station,
                label: "IMD (Inisiasi Menyusu Dini)",
                value: imd,
              ),

              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Text(
                  "Data Orang Tua",
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.indigo,
                      fontSize: 15.5),
                ),
              ),
              Divider(
                thickness: 1.2,
                color: Colors.grey[200],
              ),
              const SizedBox(height: 7),
              ModernField(
                icon: Icons.person,
                label: "Nama Orang Tua",
                value: namaOrtu,
              ),
              ModernField(
                icon: Icons.credit_card,
                label: "NIK Orang Tua",
                value: nikOrtu,
              ),
              ModernField(
                icon: Icons.phone,
                label: "No HP Orang Tua",
                value: noHpOrtu,
              ),

              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  "Keterangan Tambahan",
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.indigo,
                      fontSize: 15),
                ),
              ),
              Divider(
                thickness: 1.1,
                color: Colors.grey[200],
              ),
              ModernField(
                icon: Icons.description_outlined,
                label: "Keterangan",
                value: keterangan,
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredAnak = anakList.where((anak) {
      final attr = anak['attributes'] ?? {};
      final nama = (attr['nama'] ?? '').toString().toLowerCase();
      final nik = (attr['nik'] ?? '').toString();
      return nama.contains(searchQuery.toLowerCase()) ||
          nik.contains(searchQuery);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Anak"),
          actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchAnakWithPerkembangan,
            tooltip: "Refresh",
          ),
        ],
        centerTitle: true,
        elevation: 0,
      ),

      floatingActionButton: Padding(
        padding: const EdgeInsets.only(
            bottom: 24.0, right: 16.0), // Tambah jarak dari bawah & kanan
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const TambahAnakPage()),
            );
          },
          backgroundColor: stuntshieldGreen,
          child: const Icon(Icons.add, size: 32),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : anakList.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.assignment_turned_in,
                          size: 80,
                          color: theme.primaryColor.withOpacity(0.25)),
                      const SizedBox(height: 16),
                      Text("Belum ada data anak.",
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 6),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // Search Bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: TextField(
                        onChanged: (value) =>
                            setState(() => searchQuery = value),
                        decoration: InputDecoration(
                          hintText: 'Cari nama atau NIK...',
                          hintStyle: TextStyle(
                            color: Color(
                                0xFFBDBDBD), // Abu-abu muda, sesuai contoh gambar kamu
                            fontSize:
                                16, // (opsional, boleh hapus kalau tidak ingin atur font)
                          ),
                          prefixIcon: const Icon(Icons.search),
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 0, horizontal: 16),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide:
                                  BorderSide(color: theme.primaryColorLight)),
                          filled: true,
                          fillColor: Colors.grey.shade100,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: fetchAnakWithPerkembangan,
                        child: filteredAnak.isEmpty
                            ? ListView(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 64.0),
                                    child: Center(
                                      child: Column(
                                        children: [
                                          Icon(Icons.search_off,
                                              size: 56,
                                              color: theme.primaryColor
                                                  .withOpacity(0.15)),
                                          const SizedBox(height: 12),
                                          Text(
                                            "Data tidak ditemukan.",
                                            style: theme.textTheme.titleSmall,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            "Coba kata kunci lain.",
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(color: Colors.grey),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : ListView.builder(
                                  padding: const EdgeInsets.all(16),
                                  itemCount: filteredAnak.length,
                                  itemBuilder: (context, index) {
                                    final anak = filteredAnak[index];
                                    final attr = anak['attributes'];
                                    final nama = attr['nama'] ?? '-';
                                    final nik = attr['nik'] ?? '-';
                                    final lahir = attr['tanggal_lahir'] ?? '-';
                                    final jk = attr['jenis_kelamin'] ?? '-';

                                    int? usiaBulan;
                                    try {
                                      final tanggalLahir =
                                          DateTime.parse(lahir);
                                      final now = DateTime.now();
                                      usiaBulan =
                                          (now.year - tanggalLahir.year) * 12 +
                                              (now.month - tanggalLahir.month);
                                    } catch (_) {}

                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 16),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.05),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Row(
                                          children: [
                                            // Avatar
                                            GestureDetector(
                                              onTap: () =>
                                                  _showDetailAnakBottomSheet(
                                                      anak),
                                              child: CircleAvatar(
                                                radius: 28,
                                                backgroundColor:
                                                    jk == 'Laki-laki'
                                                        ? theme.primaryColor
                                                        : Colors.pinkAccent,
                                                child: Icon(
                                                  jk == 'Laki-laki'
                                                      ? Icons.boy
                                                      : Icons.girl,
                                                  color: Colors.white,
                                                  size: 30,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),

                                            // Info Anak
                                            Expanded(
                                              child: GestureDetector(
                                                onTap: () =>
                                                    _showDetailAnakBottomSheet(
                                                        anak),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      nama,
                                                      style: theme
                                                          .textTheme.titleMedium
                                                          ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 16,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      "NIK: $nik",
                                                      style: TextStyle(
                                                        color: Colors.grey[700],
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),

                                            // Usia & Tombol
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                if (usiaBulan != null)
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 6,
                                                        vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color:
                                                          Colors.green.shade100,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              6),
                                                    ),
                                                    child: Text(
                                                      "$usiaBulan Bulan",
                                                      style: TextStyle(
                                                        color: Colors
                                                            .green.shade800,
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                const SizedBox(height: 6),
                                                Row(
                                                  children: [
                                                    ElevatedButton(
                                                      style: ElevatedButton
                                                          .styleFrom(
                                                        backgroundColor: stuntshieldGreen,
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 10,
                                                                vertical: 4),
                                                        minimumSize:
                                                            const Size(40, 28),
                                                        shape:
                                                            RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(6),
                                                        ),
                                                      ),
                                                      onPressed: () =>
                                                          _onEditAnak(anak),
                                                      child: const Text(
                                                        "Edit",
                                                        style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 11),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 4),
                                                    ElevatedButton(
                                                      style: ElevatedButton
                                                          .styleFrom(
                                                        backgroundColor:
                                                            Colors.red,
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 10,
                                                                vertical: 4),
                                                        minimumSize:
                                                            const Size(40, 28),
                                                        shape:
                                                            RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(6),
                                                        ),
                                                      ),
                                                      onPressed: () =>
                                                          _konfirmasiHapusAnak(
                                                              context,
                                                              anak['id']),
                                                      child: const Text(
                                                        "Hapus",
                                                        style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 11),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                )
                      ),
                    ),
                  ],
                ),
    );
  }
}
