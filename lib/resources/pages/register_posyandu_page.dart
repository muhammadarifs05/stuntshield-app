// import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:stunt_shield_app/app/networking/api_service.dart';
import 'package:stunt_shield_app/bootstrap/helpers.dart';
import 'package:stunt_shield_app/resources/pages/login_page.dart';
import 'package:stunt_shield_app/resources/themes/text_theme/default_text_theme.dart';
import 'package:stunt_shield_app/resources/widgets/safearea_widget.dart';
// import 'package:flutter_svg/flutter_svg.dart';
import 'package:nylo_framework/nylo_framework.dart';
import '/app/controllers/controller.dart';

class RegisterPosyanduPage extends NyStatefulWidget {
  final Controller controller = Controller();

  static const path = '/register-posyandu';

  RegisterPosyanduPage({Key? key}) : super(key: key);

  @override
  _RegisterPosyanduPageState createState() => _RegisterPosyanduPageState();
}

class _RegisterPosyanduPageState extends NyState<RegisterPosyanduPage> {
  bool isPasswordVisible = false;
  TextEditingController _namaPosyanduController = TextEditingController();
  TextEditingController _namaDesaController = TextEditingController();
  TextEditingController _alamatController = TextEditingController();
  TextEditingController _firstNameController = TextEditingController();
  TextEditingController _lastNameController = TextEditingController();
  TextEditingController _emailController = TextEditingController();
  TextEditingController _phoneController = TextEditingController();
  TextEditingController _passwordController = TextEditingController();
  TextEditingController _confirmationPasswordController =
  TextEditingController();

  bool _validateForm() {
    if (_namaPosyanduController.text.trim().isEmpty ||
        _namaDesaController.text.trim().isEmpty ||
        _alamatController.text.trim().isEmpty ||
        _firstNameController.text.trim().isEmpty ||
        _lastNameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty ||
        _confirmationPasswordController.text.trim().isEmpty) {
      _showCustomDialog(
        context: context,
        title: "Form Tidak Lengkap",
        message: "Harap isi semua data sebelum mendaftar.",
      );
      return false;
    }

    if (_passwordController.text.trim() !=
        _confirmationPasswordController.text.trim()) {
      _showCustomDialog(
        context: context,
        title: "Kata Sandi Tidak Cocok",
        message: "Pastikan konfirmasi kata sandi sesuai.",
      );
      return false;
    }

    return true;
  }

  @override
  void dispose() {
    _namaPosyanduController.dispose();
    _namaDesaController.dispose();
    _alamatController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmationPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeAreaWidget(
        child: Padding(
        padding: const EdgeInsets.only(top: 8.0),
        child: SingleChildScrollView(
          child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 32.0),
           child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    GestureDetector(
                      child: Icon(Icons.arrow_back_ios,
                          color: ThemeColor.get(context).black),
                      onTap: () => Navigator.pop(context),
                    ),
                    SizedBox(width: 16.0),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text('Registrasi Akun',
                              style: defaultTextTheme.labelLarge!
                                  .copyWith(fontWeight: FontWeight.w800)),
                          Text(
                            'Isi formulir berikut untuk mendaftar sebagai kader Posyandu.',
                            style: defaultTextTheme.bodySmall!.copyWith(
                              color: ThemeColor.get(context).grey600,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 32.0),

                /// === Data Posyandu ===
                Text("Data Posyandu", style: defaultTextTheme.labelLarge),
                const SizedBox(height: 12),

                _buildTextField(_namaPosyanduController, "Nama Posyandu"),
                const SizedBox(height: 12),
                _buildTextField(_namaDesaController, "Nama Desa"),
                const SizedBox(height: 12),
                _buildTextField(_alamatController, "Alamat"),
                const SizedBox(height: 12),
                

                const SizedBox(height: 24),

                /// === Data Kader Posyandu ===
                Text("Data Kader Posyandu", style: defaultTextTheme.labelLarge),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                        child: _buildTextField(
                            _firstNameController, "Nama Depan")),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _buildTextField(
                            _lastNameController, "Nama Belakang")),
                  ],
                ),
                const SizedBox(height: 12),
                _buildTextField(_emailController, "Alamat Email",
                    keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 12),
                _buildTextField(_phoneController, "Nomor Telpon",
                    keyboardType: TextInputType.phone),
                const SizedBox(height: 12),
                _buildPasswordField(_passwordController, "Kata Sandi"),
                const SizedBox(height: 12),
                _buildPasswordField(
                    _confirmationPasswordController, "Konfirmasi Kata Sandi"),
                const SizedBox(height: 24),

                isLoading(name: 'loadButton')
                    ? ElevatedButton.icon(
                        icon: Container(
                          width: 24,
                          height: 24,
                          padding: const EdgeInsets.all(2.0),
                          child: const CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 3),
                        ),
                        style: ElevatedButton.styleFrom(
                          elevation: 2.0,
                          minimumSize: const Size.fromHeight(50),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0)),
                        ),
                        onPressed: () {},
                        label: Text('Loading...',
                            style: defaultTextTheme.labelLarge),
                      )
                    : SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ThemeColor.get(context).green,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.0)),
                            elevation: 0,
                          ),
                          onPressed: () {
                            if (_validateForm()) {
                              _register(
                                _namaPosyanduController.text.trim(),
                                _namaDesaController.text.trim(),
                                _alamatController.text.trim(),
                                _firstNameController.text.trim(),
                                _lastNameController.text.trim(),
                                _emailController.text.trim(),
                                _phoneController.text.trim(),
                                _passwordController.text.trim(),
                              );
                            }
                          },
                          child: Text("Daftar",
                              style: defaultTextTheme.labelLarge!
                                  .copyWith(color: Colors.white)),
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    )
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {TextInputType keyboardType = TextInputType.text}) {
    return SizedBox(
      height: 44.0,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        cursorHeight: 20.0,
        textAlignVertical: TextAlignVertical.top,
        style: defaultTextTheme.labelLarge,
        decoration: InputDecoration(
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4.0),
              borderSide: BorderSide(color: ThemeColor.get(context).grey400)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4.0),
              borderSide: BorderSide(color: ThemeColor.get(context).green)),
          labelText: label,
          floatingLabelStyle: defaultTextTheme.bodySmall!
              .copyWith(color: ThemeColor.get(context).green),
          labelStyle: defaultTextTheme.labelLarge!
              .copyWith(color: ThemeColor.get(context).grey400),
        ),
      ),
    );
  }

  Widget _buildPasswordField(TextEditingController controller, String label) {
    return SizedBox(
      height: 44.0,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.visiblePassword,
        obscureText: isPasswordVisible,
        cursorHeight: 20.0,
        textAlignVertical: TextAlignVertical.top,
        style: defaultTextTheme.labelLarge,
        decoration: InputDecoration(
          suffixIcon: IconButton(
            icon: Icon(isPasswordVisible
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined),
            color: ThemeColor.get(context).grey400,
            onPressed: () =>
                setState(() => isPasswordVisible = !isPasswordVisible),
          ),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4.0),
              borderSide: BorderSide(color: ThemeColor.get(context).grey400)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4.0),
              borderSide: BorderSide(color: ThemeColor.get(context).green)),
          labelText: label,
          floatingLabelStyle: defaultTextTheme.bodySmall!
              .copyWith(color: ThemeColor.get(context).green),
          labelStyle: defaultTextTheme.labelLarge!
              .copyWith(color: ThemeColor.get(context).grey400),
        ),
      ),
    );
  }

  Future<void> _register(
    String namaPosyandu,
    String namaDesa,
    String alamat,
    String firstName,
    String lastName,
    String email,
    String phone,
    String password,
  ) async {
    setLoading(true, name: 'loadButton');

    final success = await api<ApiService>(
      (request) => request.registerPosyandu(
        namaPosyandu,
        namaDesa,
        alamat,
        firstName,
        lastName,
        email,
        phone,
        password,
      ),
      context: context,);

    setLoading(false, name: 'loadButton');

    if (success == true) {
      const snackBar =
          SnackBar(content: Text('Pendaftaran berhasil, silakan login'));
      await ScaffoldMessenger.of(context).showSnackBar(snackBar);
      routeTo(LoginPage.path, navigationType: NavigationType.pushReplace);
    }
  }

  void _showCustomDialog(
      {required BuildContext context,
      required String title,
      required String message}) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.info_outline,
                  color: Color(0xFF00A98F), size: 48),
              const SizedBox(height: 16),
              Text(title,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF00A98F))),
              const SizedBox(height: 12),
              Text(message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.black87)),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00A98F),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text("OK",
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}