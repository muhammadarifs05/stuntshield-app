import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:stunt_shield_app/app/networking/api_service.dart';
import 'package:stunt_shield_app/bootstrap/helpers.dart';
import 'package:stunt_shield_app/resources/pages/laporan_posyandu_page.dart';

class DaftarDesaPosyanduPage extends StatefulWidget {
  const DaftarDesaPosyanduPage({Key? key}) : super(key: key);

  @override
  State<DaftarDesaPosyanduPage> createState() => _DaftarDesaPosyanduPageState();
}

class _DaftarDesaPosyanduPageState extends State<DaftarDesaPosyanduPage> {
  bool isLoading = true;
  List<dynamic> desaList = [];
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    fetchDesaDanPosyandu();
  }

  Future<void> fetchDesaDanPosyandu() async {
    setState(() => isLoading = true);
    final response = await api<ApiService>((request) => request.network(
        request: (req) => req.get('/desas?populate[posyandus][populate]=*')));
    if (response != null && response['data'] != null) {
      setState(() {
        desaList = response['data'];
        print("Data desa + posyandu: $desaList");
        isLoading = false;
      });
    } else {
      showToastNotification(context,
          title: "Gagal",
          description: "Gagal memuat data desa.",
          style: ToastNotificationStyleType.DANGER);
      setState(() => isLoading = false);
    }
  }

  void _showDetailPosyanduBottomSheet(dynamic posyandu) {
    final attr = posyandu['attributes'];
    final nama = attr['nama'] ?? '-';
    final alamat = attr['alamat'] ?? '-';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        minChildSize: 0.40,
        maxChildSize: 0.90,
        initialChildSize: 0.65,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: Colors.indigo,
                    child: const Icon(
                      Icons.business,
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
                      const Icon(Icons.location_on,
                          color: Colors.indigo, size: 26),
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
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.insert_drive_file),
                      label: const Text("Lihat Laporan"),
                      onPressed: () {
                        Navigator.pop(context); // Tutup bottomsheet
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                LaporanPosyanduPage(posyanduId: posyandu['id']),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final filteredDesaList = desaList.where((desa) {
      final attr = desa['attributes'] ?? {};
      final nama = (attr['nama'] ?? '').toString().toLowerCase();
      return nama.contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Data Posyandu per Desa"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchDesaDanPosyandu,
            tooltip: "Refresh",
          ),
        ],
        centerTitle: true,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : filteredDesaList.isEmpty
              ? Center(
                  child: Text("Belum ada data desa.",
                      style: theme.textTheme.titleMedium))
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: TextField(
                        onChanged: (value) =>
                            setState(() => searchQuery = value),
                        decoration: InputDecoration(
                          hintText: 'Cari desa...',
                          hintStyle: const TextStyle(
                            color: Color(0xFFBDBDBD),
                            fontSize: 16,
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
                      child: ListView.builder(
                        itemCount: filteredDesaList.length,
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                        itemBuilder: (context, index) {
                          final desa = filteredDesaList[index];
                          final attr = desa['attributes'];
                          final namaDesa = attr['nama'] ?? '-';
                          final posyandus =
                              (attr['posyandus']?['data'] ?? []) as List;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            child: ExpansionTile(
                              title: Text(namaDesa,
                                  style: theme.textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold)),
                              children: [
                                if (posyandus.isEmpty)
                                  Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Text(
                                        "Belum ada data posyandu di desa ini.",
                                        style: theme.textTheme.bodyMedium),
                                  ),
                                ...posyandus.map<Widget>((posyandu) {
                                  final attributes =
                                      posyandu['attributes'] ?? {};
                                  final nama = attributes['nama'] ?? '-';
                                  final alamat = attributes['alamat'] ?? '-';

                                  return Card(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 6),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14)),
                                    elevation: 2,
                                    child: ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 16, vertical: 12),
                                      leading: const Icon(Icons.local_hospital,
                                          color: Colors.teal, size: 30),
                                      title: Text(
                                        nama,
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600),
                                      ),
                                      subtitle: Row(
                                        children: [
                                          const Icon(Icons.location_on,
                                              size: 16,
                                              color: Colors.redAccent),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(alamat,
                                                style: const TextStyle(
                                                    fontSize: 13,
                                                    color: Colors.black54)),
                                          )
                                        ],
                                      ),
                                      trailing: const Icon(
                                          Icons.arrow_forward_ios,
                                          size: 16,
                                          color: Colors.grey),
                                      onTap: () =>
                                          _showDetailPosyanduBottomSheet(
                                              posyandu),
                                    ),
                                  );
                                }).toList(),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton.extended(
        icon: Icon(Icons.add_location_alt),
        label: Text("Tambah Desa"),
        onPressed: () {
          showDialog(
            context: context,
            builder: (ctx) {
              TextEditingController namaDesaController =
                  TextEditingController();
              return AlertDialog(
                title: Text("Tambah Desa"),
                content: TextField(
                  controller: namaDesaController,
                  decoration: InputDecoration(labelText: "Nama Desa"),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text("Batal"),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      final namaDesa = namaDesaController.text.trim();
                      if (namaDesa.isEmpty) return;
                      final response =
                          await api<ApiService>((req) => req.network(
                              request: (r) => r.post('/desas', data: {
                                    'data': {'nama': namaDesa}
                                  })));
                      if (response != null) {
                        showToastNotification(context,
                            title: "Sukses",
                            description: "Desa berhasil ditambahkan.",
                            style: ToastNotificationStyleType.SUCCESS);
                        fetchDesaDanPosyandu();
                        Navigator.pop(ctx);
                      } else {
                        showToastNotification(context,
                            title: "Gagal",
                            description: "Gagal tambah desa.",
                            style: ToastNotificationStyleType.DANGER);
                      }
                    },
                    child: Text("Simpan"),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
