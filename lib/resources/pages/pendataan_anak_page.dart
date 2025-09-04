import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:stunt_shield_app/app/networking/api_service.dart';
import 'package:stunt_shield_app/bootstrap/helpers.dart';
import 'pilih_anak_page.dart';

class PendataanAnakPage extends StatefulWidget {
  const PendataanAnakPage({Key? key}) : super(key: key);

  @override
  State<PendataanAnakPage> createState() => _PendataanAnakPageState();
}

class _PendataanAnakPageState extends State<PendataanAnakPage> {
  final _formKeyBulanan = GlobalKey<FormState>();
  String? selectedAnakNama;
  int? selectedAnakId;

  final tanggalUkurController = TextEditingController();
  final beratBadanController = TextEditingController();
  final tinggiBadanController = TextEditingController();
  final lingkarLenganController = TextEditingController();
  final lingkarKepalaController = TextEditingController();
  String caraUkur = '';

  bool isSubmitting = false;
  AutovalidateMode autoValidateBulanan = AutovalidateMode.disabled;

  Future<void> _submitFormBulanan() async {
    setState(() {
      autoValidateBulanan = AutovalidateMode.disabled;
    });

    if (!_formKeyBulanan.currentState!.validate() || selectedAnakId == null) {
      showToastNotification(context,
          title: "Peringatan",
          description: "Pastikan semua data terisi dan anak dipilih.",
          style: ToastNotificationStyleType.WARNING);
      return;
    }

    setState(() => isSubmitting = true);

    try {
      final data = {
        "data": {
          "anak": selectedAnakId,
          "tanggal_ukur":
              DateTime.tryParse(tanggalUkurController.text)?.toIso8601String(),
          "berat_badan": double.tryParse(beratBadanController.text),
          "tinggi_badan": double.tryParse(tinggiBadanController.text),
          "cara_ukur": caraUkur,
          "lingkar_lengan": double.tryParse(lingkarLenganController.text),
          "lingkar_kepala": double.tryParse(lingkarKepalaController.text),
        }
      };

      final response = await api<ApiService>((request) => request.network(
          request: (req) => req.post("/perkembangans", data: data)));

      if (response != null) {
        showToastNotification(context,
            title: "Berhasil",
            description: "Data perkembangan berhasil disimpan.",
            style: ToastNotificationStyleType.SUCCESS);

        _formKeyBulanan.currentState!.reset();
        autoValidateBulanan = AutovalidateMode.disabled;
        
        tanggalUkurController.clear();
        beratBadanController.clear();
        tinggiBadanController.clear();
        caraUkur = '';
        lingkarLenganController.clear();
        lingkarKepalaController.clear();
      }
    } catch (e) {
      showToastNotification(context,
          title: "Gagal",
          description: "Gagal menyimpan data perkembangan.",
          style: ToastNotificationStyleType.DANGER);
    } finally {
      setState(() => isSubmitting = false);
    }
  }

 @override
  Widget build(BuildContext context) {
    return Scaffold(
    appBar: AppBar(
      title: const Text("Pengukuran Anak"),
      centerTitle: true,
      elevation: 0,
    ),
    body:  SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _formPendataanBulanan(),
        ],
      ),
    ),
  );
  }

  Widget _formPendataanBulanan() {
    return Form(
      key: _formKeyBulanan,
      autovalidateMode: autoValidateBulanan,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Text("📅 Form Pengukuran Anak",
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 20),

               // PILIH ANAK
              InkWell(
                onTap: () async {
                  final anak = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PilihAnakPage()),
                  );
                  if (anak != null) {
                    setState(() {
                      selectedAnakId = anak['id'];
                      selectedAnakNama = anak['attributes']['nama'];
                    });
                  }
                },
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Pilih Anak',
                    helperText: "*Wajib dipilih", // ✅ tambahan
                    helperStyle: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    errorText:
                        (autoValidateBulanan == AutovalidateMode.always && selectedAnakId == null)
                            ? 'Wajib dipilih'
                            : null,
                  ),
                  child: SizedBox(
                    height: 28, // Standar tinggi TextFormField
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        selectedAnakNama ?? 'Klik untuk memilih',
                        style: TextStyle(
                          color: selectedAnakNama == null
                              ? Colors.grey
                              : Colors.black,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

               // Tombol batalkan pilihan
              if (selectedAnakNama != null)
                Padding(
                  padding: const EdgeInsets.only(),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red, // biar kontras
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () {
                        setState(() {
                          selectedAnakId = null;
                          selectedAnakNama = null;
                        });
                      },
                      icon: const Icon(Icons.clear, size: 18),
                      label: const Text("Batalkan"),
                    ),
                  ),
                ),


              const SizedBox(height: 16),
              _buildDateField(tanggalUkurController, "Tanggal Ukur"),
              // const SizedBox(height: 5),
              _buildTextField(beratBadanController, "Berat Badan (kg)", TextInputType.number),
              // const SizedBox(height: 10),
              _buildTextField(tinggiBadanController, "Tinggi Badan (cm)", TextInputType.number),
              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                value: caraUkur.isNotEmpty ? caraUkur : null,
                items: const [
                  DropdownMenuItem(value: 'Berdiri', child: Text('Berdiri')),
                  DropdownMenuItem(value: 'Terlentang', child: Text('Terlentang')),
                ],
                decoration: InputDecoration(
                  labelText: "Cara Ukur",
                  helperText: "*Wajib dipilih", // ✅ tambahan
                  helperStyle: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                onChanged: (value) => setState(() => caraUkur = value ?? ''),
                validator: (value) =>
                  (value == null || value.isEmpty) ? 'Wajib dipilih' : null,
                ),

              const SizedBox(height: 10),
              _buildTextField(lingkarLenganController, "Lingkar Lengan (cm)", TextInputType.number),
              const SizedBox(height: 5),
              _buildTextField(lingkarKepalaController, "Lingkar Kepala (cm)", TextInputType.number),
              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: isSubmitting ? null : _submitFormBulanan,
                icon: isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.save),
                label: Text(isSubmitting 
                    ? "Menyimpan..." 
                    : "Simpan Perkembangan Anak"),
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
          helperText: required ? "*Wajib diisi" : null, // ✅ tambahan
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
          helperText: "*Wajib dipilih", // ✅ tambahan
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

}

