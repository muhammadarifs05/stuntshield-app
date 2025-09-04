import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:stunt_shield_app/app/networking/api_service.dart';
import 'package:stunt_shield_app/bootstrap/helpers.dart';

final Color stuntshieldGreen = const Color(0xFF24AE60);

class TambahAnakPage extends StatefulWidget {
  final String? posyanduId;
  const TambahAnakPage({Key? key, this.posyanduId}) : super(key: key);

  @override
  State<TambahAnakPage> createState() => _TambahAnakPageState();
}

class _TambahAnakPageState extends State<TambahAnakPage> {
  final _formKeyAwal = GlobalKey<FormState>();
  final List<String> _jenisKelaminList = ['Laki-laki', 'Perempuan'];

  String? _selectedJenisKelamin;
  String selectedForm = 'awal';
  String? selectedAnakNama;
  int? selectedAnakId;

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

  bool isSubmitting = false;
  AutovalidateMode autoValidateAwal = AutovalidateMode.disabled;

   Future<bool> _checkDuplicate(String field, String value) async {
    final response = await api<ApiService>((request) => request.network(
        request: (req) => req.get("/anaks?filters[$field][\$eq]=$value")));
    return response != null &&
        response['data'] != null &&
        response['data'].isNotEmpty;
  }

  Future<bool> _isDuplicateNikOrtuDiKKLain(String nikOrtu, String noKK) async {
    final response = await api<ApiService>((request) => request.network(
          request: (req) => req.get("/anaks?filters[nik_ortu][\$eq]=$nikOrtu"),
        ));

    if (response != null && response['data'] != null) {
      for (var anak in response['data']) {
        final data = anak['attributes'];
        if (data['no_kk'] != noKK) {
          // Duplikat NIK ortu ditemukan di KK lain
          return true;
        }
      }
    }
    return false;
  }
  

  Future<void> _submitFormAwal() async {
    setState(() {
      autoValidateAwal = AutovalidateMode.disabled;
    });

    if (!_formKeyAwal.currentState!.validate()) return;
    setState(() => isSubmitting = true);

    // Ambil user login sekarang
    final currentUser = await Auth.user();
    var posyanduId = currentUser?.posyanduId;

    posyanduId ??= widget.posyanduId;

    bool nikExists = await _checkDuplicate("nik", nikController.text);
    bool nikOrtuInvalid = await _isDuplicateNikOrtuDiKKLain(
        nikOrtuController.text, noKkController.text);

    if (nikExists || nikOrtuInvalid) {
      showToastNotification(
        context,
        title: "Gagal",
        description: nikExists
            ? "NIK sudah terdaftar."
            : "NIK Orang Tua sudah digunakan di KK lain.",
        style: ToastNotificationStyleType.WARNING,
      );
      setState(() => isSubmitting = false);
      return;
    }

    try {
      final data = {
        "data": {
          "nama": namaController.text,
          "anak_ke": int.tryParse(anakKeController.text),
          "nik": nikController.text,
          "no_kk": noKkController.text,
          "tanggal_lahir":
              DateTime.tryParse(tanggalLahirController.text)?.toIso8601String(),
          "jenis_kelamin": jenisKelaminController.text,
          "berat_lahir": double.tryParse(beratLahirController.text),
          "panjang_lahir": double.tryParse(panjangLahirController.text),
          "imd": imdController.text == '1',
          "nama_ortu": namaOrtuController.text,
          "nik_ortu": nikOrtuController.text,
          "no_hp_ortu": noHpOrtuController.text,
          "alamat": alamatController.text,
          "keterangan": keteranganController.text.isEmpty
              ? null
              : keteranganController.text,
          "posyandu": posyanduId,
        }
      };

      final response = await api<ApiService>((request) =>
          request.network(request: (req) => req.post("/anaks", data: data)));

      if (response != null) {
        showToastNotification(context,
            title: "Berhasil",
            description: "Data anak berhasil disimpan.",
            style: ToastNotificationStyleType.SUCCESS);

        _formKeyAwal.currentState!.reset();
        autoValidateAwal = AutovalidateMode.disabled;

        // Reset semua isian input
        setState(() {
          namaController.clear();
          anakKeController.clear();
          nikController.clear();
          noKkController.clear(); // Kosongkan no KK agar _fetchOrangtuaByNoKK tidak aktif lagi
          tanggalLahirController.clear();
          jenisKelaminController.clear();
          beratLahirController.clear();
          panjangLahirController.clear();
          imdController.clear();
          namaOrtuController.clear();
          nikOrtuController.clear();
          noHpOrtuController.clear();
          alamatController.clear();
          keteranganController.clear();
          _selectedJenisKelamin = null;
        });
      }
    } catch (e) {
      showToastNotification(context,
          title: "Gagal",
          description: "Gagal menyimpan data.",
          style: ToastNotificationStyleType.DANGER);
    } finally {
      setState(() => isSubmitting = false);
    }
  }

   Future<void> _fetchOrangtuaByNoKK(String noKK) async {
    if (noKK.trim().isEmpty) return; // Cegah fetch jika noKK kosong

    final response = await api<ApiService>((request) => request.network(
          request: (req) =>
              req.get("/anaks?filters[no_kk][\$eq]=$noKK&populate=*"),
        ));

    if (response != null &&
        response is Map &&
        response['data'] is List &&
        response['data'].isNotEmpty) {
      final anak = response['data'][0];
      final attributes = anak['attributes'] ?? {};

      setState(() {
        namaOrtuController.text = attributes['nama_ortu'] ?? '';
        nikOrtuController.text = attributes['nik_ortu'] ?? '';
        noHpOrtuController.text = attributes['no_hp_ortu'] ?? '';
      });
    } else {
      setState(() {
        namaOrtuController.text = '';
        nikOrtuController.text = '';
        noHpOrtuController.text = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
    appBar: AppBar(
      title: const Text("Tambah Anak"),
      centerTitle: true,
      elevation: 0,
    ),
    body:  SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (selectedForm == 'awal') _formPendataanAwal(),
        ],
      ),
    ),
  );
  }

  Widget _formPendataanAwal() {
    return Form(
      key: _formKeyAwal,
      autovalidateMode: autoValidateAwal,
      child: Card(
        elevation: 3,
        margin: const EdgeInsets.only(bottom: 32),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text("🧒 Tambah Anak",
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              _buildTextField(namaController, "Nama Anak"),
              _buildTextField(
                  anakKeController, "Anak Ke", TextInputType.number),
              _buildTextField(nikController, "NIK", TextInputType.number, 16),
              _buildTextField(
                noKkController,
                'No KK',
                TextInputType.number,
                16,
                true,
                null,
                (value) {
                  if (value.trim().isEmpty) return;
                  
                  if (value.length == 16) {
                    _fetchOrangtuaByNoKK(value);
                  } else {
                    setState(() {
                      namaOrtuController.clear();
                      nikOrtuController.clear();
                      noHpOrtuController.clear();
                    });
                  }
                },
              ),
              _buildDateField(tanggalLahirController, "Tanggal Lahir"),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Jenis Kelamin',
                  helperText: '*Wajib diisi',
                  helperStyle: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                value: _selectedJenisKelamin,
                items: _jenisKelaminList.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedJenisKelamin = value;
                    jenisKelaminController.text = value ?? '';
                  });
                },
                validator: (value) => value == null || value.isEmpty
                    ? 'Pilih jenis kelamin'
                    : null,
              ),
              _buildTextField(beratLahirController, "Berat Lahir (kg)",
                  TextInputType.number),
              _buildTextField(panjangLahirController, "Panjang Lahir (cm)",
                  TextInputType.number),
              Row(
                children: [
                  Expanded(child: Text("IMD (Inisiasi Menyusu Dini)")),
                  Switch(
                    value: imdController.text == '1',
                    onChanged: (val) =>
                        setState(() => imdController.text = val ? '1' : '0'),
                  ),
                ],
              ),
              const Divider(),
              _buildTextField(namaOrtuController, "Nama Orang Tua"),
              _buildTextField(
                  nikOrtuController, "NIK Orang Tua", TextInputType.number, 16),
              _buildTextField(
                  noHpOrtuController, "No HP Orang Tua", TextInputType.number),
              const Divider(),
              _buildTextField(alamatController, "Alamat"),
              _buildTextField(keteranganController, "Keterangan",
                  TextInputType.text, null, false),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: isSubmitting ? null : _submitFormAwal,
                icon: isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.save),
                label: Text(isSubmitting ? "Menyimpan..." : "Simpan Data Anak"),
              ),
            ],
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
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLength: maxLength,
        onFieldSubmitted: onFieldSubmitted,
        onChanged: onChanged, // ✅ tambahkan ini
        decoration: InputDecoration(
          labelText: label,
          helperText: required ? '*Wajib diisi' : null,
          helperStyle: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 12,
            fontStyle: FontStyle.italic,
          ),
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
          helperText: '*Wajib diisi',
          helperStyle: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 12,
            fontStyle: FontStyle.italic,
          ),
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

        // ⛳ Hanya validasi kolom ini, bukan form seluruhnya
        onChanged: (_) {
          // Rebuild hanya field ini agar validator dipanggil ulang
          if (controller.text.isNotEmpty) {
            setState(() {}); // safe, hanya memicu update tampilan lokal
          }
        },
        validator: (value) =>
            (value == null || value.isEmpty) ? 'Wajib diisi' : null,
      ),
    );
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
}
