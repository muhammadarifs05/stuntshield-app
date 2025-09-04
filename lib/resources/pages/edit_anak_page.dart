import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:stunt_shield_app/app/networking/api_service.dart';
import 'package:stunt_shield_app/bootstrap/helpers.dart';

class EditAnakPage extends StatefulWidget {
  final Map<String, dynamic> anak;

  const EditAnakPage({Key? key, required this.anak}) : super(key: key);

  @override
  State<EditAnakPage> createState() => _EditAnakPageState();
}

class _EditAnakPageState extends State<EditAnakPage> {
  final _formKey = GlobalKey<FormState>();
  final List<String> _jenisKelaminList = ['Laki-laki', 'Perempuan'];

  String? _selectedJenisKelamin;
  bool isSubmitting = false;

  final namaController = TextEditingController();
  final anakKeController = TextEditingController();
  final nikController = TextEditingController();
  final noKkController = TextEditingController();
  final tanggalLahirController = TextEditingController();
  final jenisKelaminController = TextEditingController();
  final beratLahirController = TextEditingController();
  final panjangLahirController = TextEditingController();
  final imdController = TextEditingController(text: '0');
  final namaOrtuController = TextEditingController();
  final nikOrtuController = TextEditingController();
  final noHpOrtuController = TextEditingController();
  final alamatController = TextEditingController();
  final keteranganController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final data = widget.anak['attributes'];

    namaController.text = data['nama'] ?? '';
    anakKeController.text = data['anak_ke']?.toString() ?? '';
    nikController.text = data['nik'] ?? '';
    noKkController.text = data['no_kk'] ?? '';
    tanggalLahirController.text = data['tanggal_lahir'] ?? '';
    jenisKelaminController.text = data['jenis_kelamin'] ?? '';
    beratLahirController.text = data['berat_lahir']?.toString() ?? '';
    panjangLahirController.text = data['panjang_lahir']?.toString() ?? '';
    imdController.text = (data['imd'] == true) ? '1' : '0';
    namaOrtuController.text = data['nama_ortu'] ?? '';
    nikOrtuController.text = data['nik_ortu'] ?? '';
    noHpOrtuController.text = data['no_hp_ortu'] ?? '';
    alamatController.text = data['alamat'] ?? '';
    keteranganController.text = data['keterangan'] ?? '';
    _selectedJenisKelamin = data['jenis_kelamin'];
  }

  @override
  void dispose() {
    namaController.dispose();
    anakKeController.dispose();
    nikController.dispose();
    noKkController.dispose();
    tanggalLahirController.dispose();
    jenisKelaminController.dispose();
    beratLahirController.dispose();
    panjangLahirController.dispose();
    imdController.dispose();
    namaOrtuController.dispose();
    nikOrtuController.dispose();
    noHpOrtuController.dispose();
    alamatController.dispose();
    keteranganController.dispose();
    super.dispose();
  }

  void _updateDataAnak() async {
    try {
      final data = {
        "data": {
          'nama': namaController.text,
          'anak_ke': int.tryParse(anakKeController.text),
          'nik': nikController.text,
          'no_kk': noKkController.text,
          'tanggal_lahir': tanggalLahirController.text,
          'jenis_kelamin': _selectedJenisKelamin,
          'berat_lahir': double.tryParse(beratLahirController.text),
          'panjang_lahir': double.tryParse(panjangLahirController.text),
          'imd': imdController.text == '1',
          'nama_ortu': namaOrtuController.text,
          'nik_ortu': nikOrtuController.text,
          'no_hp_ortu': noHpOrtuController.text,
          'alamat': alamatController.text,
          'keterangan': keteranganController.text,
        }
      };

      final id = widget.anak['id'];
      await api<ApiService>((request) => request.network(
            request: (req) => req.put('/anaks/$id', data: data)
            )
          );

      showToastNotification(
        context,
        title: "Berhasil",
        description: "Data anak berhasil diperbarui.",
        style: ToastNotificationStyleType.SUCCESS,
      );

      Navigator.pop(context, true);
    } catch (e) {
      showToastNotification(
        context,
        title: "Gagal",
        description: "Terjadi kesalahan saat memperbarui data anak.",
        style: ToastNotificationStyleType.DANGER,
      );
    }
  }

  Future<void> _fetchOrangtuaByNoKK(String noKK) async {
    if (noKK.trim().isEmpty) return;
    final response = await api<ApiService>((request) =>
        request.network(request: (req) =>
            req.get("/anaks?filters[no_kk][\$eq]=$noKK&populate=*")));

    if (response != null &&
        response['data'] != null &&
        response['data'].isNotEmpty) {
      final attr = response['data'][0]['attributes'];
      setState(() {
        namaOrtuController.text = attr['nama_ortu'] ?? '';
        nikOrtuController.text = attr['nik_ortu'] ?? '';
        noHpOrtuController.text = attr['no_hp_ortu'] ?? '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Data Anak"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text("✏️ Edit Data Anak",
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  _buildTextField(namaController, "Nama Anak"),
                  _buildTextField(
                      anakKeController, "Anak Ke", TextInputType.number),
                  _buildTextField(
                      nikController, "NIK", TextInputType.number, 16),
                  _buildTextField(
                    noKkController,
                    "No KK",
                    TextInputType.number,
                    16,
                    true,
                    null,
                    (val) {
                      if (val.trim().length == 16) {
                        _fetchOrangtuaByNoKK(val);
                      }
                    },
                  ),
                  _buildDateField(tanggalLahirController, "Tanggal Lahir"),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Jenis Kelamin',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    value: _selectedJenisKelamin,
                    items: _jenisKelaminList.map((String val) {
                      return DropdownMenuItem<String>(
                        value: val,
                        child: Text(val),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedJenisKelamin = val;
                        jenisKelaminController.text = val ?? '';
                      });
                    },
                    validator: (val) =>
                        (val == null || val.isEmpty) ? 'Wajib dipilih' : null,
                  ),
                  _buildTextField(beratLahirController, "Berat Lahir (kg)",
                      TextInputType.number),
                  _buildTextField(panjangLahirController, "Panjang Lahir (cm)",
                      TextInputType.number),
                  Row(
                    children: [
                      const Expanded(child: Text("IMD (Inisiasi Menyusu Dini)")),
                      Switch(
                        value: imdController.text == '1',
                        onChanged: (val) =>
                            setState(() => imdController.text = val ? '1' : '0'),
                      ),
                    ],
                  ),
                  const Divider(),
                  _buildTextField(namaOrtuController, "Nama Orang Tua"),
                  _buildTextField(nikOrtuController, "NIK Orang Tua",
                      TextInputType.number, 16),
                  _buildTextField(noHpOrtuController, "No HP Orang Tua",
                      TextInputType.phone),
                  const Divider(),
                  _buildTextField(alamatController, "Alamat"),
                  _buildTextField(
                      keteranganController, "Keterangan", TextInputType.text, null, false),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: isSubmitting ? null : _updateDataAnak,
                    icon: isSubmitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.save),
                    label: Text(isSubmitting ? "Menyimpan..." : "Simpan Perubahan"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, [
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
    bool required = true,
    void Function(String)? onFieldSubmitted,
    void Function(String)? onChanged,
  ]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLength: maxLength,
        onFieldSubmitted: onFieldSubmitted,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          filled: true,
          fillColor: Colors.grey.shade50,
        ),
        validator: (value) {
          if (!required) return null;
          if (value == null || value.isEmpty) return 'Wajib diisi';
          if (maxLength != null && value.length != maxLength) {
            return '$label harus $maxLength digit';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDateField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          filled: true,
          fillColor: Colors.grey.shade50,
        ),
        onTap: () async {
          FocusScope.of(context).unfocus();

          final pickedDate = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime(2000),
            lastDate: DateTime.now(),

            // ⬅️ perubahan: label aksi yang jelas
            helpText: 'Pilih Tanggal', // judul di bagian atas
            cancelText: 'Batal', // tombol kiri
            confirmText: 'Ya', // tombol kanan (bisa juga 'OK')
            initialEntryMode: DatePickerEntryMode.calendarOnly,

            // ⬅️ perubahan: styling khusus agar tombol terlihat tegas
            builder: (BuildContext context, Widget? child) {
              final primary = Theme.of(context).colorScheme.primary;

              return Theme(
                data: Theme.of(context).copyWith(
                  // warna utama dialog & teks
                  colorScheme: Theme.of(context).colorScheme.copyWith(
                        primary: primary, // header/seleksi
                        onPrimary: Colors.white, // teks di header
                        surface: Colors.white, // background dialog
                        onSurface: Colors.black87, // teks tanggal
                      ),

                  // gaya tombol aksi (Batal / Ya)
                  textButtonTheme: TextButtonThemeData(
                    style: ButtonStyle(
                      // biar tampak seperti tombol outline sesuai contoh
                      side: WidgetStateProperty.all(
                        BorderSide(color: primary.withOpacity(0.35)),
                      ),
                      shape: WidgetStateProperty.all(
                        RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      padding: WidgetStateProperty.all(
                        const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 10),
                      ),
                      foregroundColor: WidgetStateProperty.all(primary),
                      textStyle: WidgetStateProperty.all(
                        const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),

                  // (opsional) haluskan sudut dialog
                  datePickerTheme: const DatePickerThemeData(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(16)),
                    ),
                  ),
                ),
                child: child!,
              );
            },
          );

          if (pickedDate != null) {
            controller.text = pickedDate.toIso8601String().split("T").first;
          }
        },

        validator: (value) =>
            (value == null || value.isEmpty) ? 'Wajib diisi' : null,
      ),
    );
  }
}
