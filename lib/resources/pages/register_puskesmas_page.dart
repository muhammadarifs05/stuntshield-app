import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:stunt_shield_app/app/controllers/controller.dart';
import 'package:stunt_shield_app/app/networking/api_service.dart';
import 'package:stunt_shield_app/bootstrap/helpers.dart';
import 'package:stunt_shield_app/resources/pages/login_page.dart';
import 'package:stunt_shield_app/resources/themes/text_theme/default_text_theme.dart';
import 'package:stunt_shield_app/resources/widgets/safearea_widget.dart';

class RegisterPuskesmasPage extends NyStatefulWidget {
  final Controller controller = Controller();

  static const path = '/register-puskesmas';

  RegisterPuskesmasPage({Key? key}) : super(key: key);

  @override
  _RegisterPuskesmasPageState createState() => _RegisterPuskesmasPageState();
}

class _RegisterPuskesmasPageState extends NyState<RegisterPuskesmasPage> {
  bool isPasswordVisible = false;

  final TextEditingController _provinsiController = TextEditingController();
  final TextEditingController _kotaController = TextEditingController();
  final TextEditingController _namaPuskesmasController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _teleponController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  @override
  init() async {
    super.init();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeAreaWidget(
        child: SingleChildScrollView(
          child: Container(
            margin: EdgeInsets.all(20.0),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    GestureDetector(
                      child: Icon(
                        Icons.arrow_back_ios,
                        color: ThemeColor.get(context).black,
                      ),
                      onTap: () {
                        Navigator.pop(context);
                      },
                    ),
                    SizedBox(width: 16.0),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Daftar Puskesmas',
                            style: defaultTextTheme.labelLarge!
                                .copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            'Lengkapi data berikut untuk mendaftar sebagai puskesmas.',
                            style: defaultTextTheme.bodySmall!.copyWith(
                              color: ThemeColor.get(context).grey600,
                              fontSize: 9,
                            ),
                            softWrap: true,
                          ),
                        ],
                      ),
                    )
                  ],
                ),
                SizedBox(height: 32.0),
                SvgPicture.network(
                  'https://res.cloudinary.com/stunt-shield-cloudinary/image/upload/v1688455229/Stunt%20Shield%20App%20Assets/register-ilus_gyz7qg.svg',
                  placeholderBuilder: (BuildContext context) => Container(
                    padding: const EdgeInsets.all(30.0),
                    child: const CircularProgressIndicator(),
                  ),
                ),
                SizedBox(height: 32.0),

                // Input Fields
                _buildTextField(_provinsiController, "Provinsi"),
                _buildTextField(_kotaController, "Kota/Kabupaten"),
                _buildTextField(_namaPuskesmasController, "Nama Puskesmas"),
                _buildTextField(_firstNameController, "Nama Depan"),
                _buildTextField(_lastNameController, "Nama Belakang"),
                _buildTextField(_emailController, "Email",
                    keyboardType: TextInputType.emailAddress),
                _buildTextField(_teleponController, "No. Telepon",
                    keyboardType: TextInputType.phone),
                _buildPasswordField(_passwordController, "Kata Sandi"),
                _buildPasswordField(
                    _confirmPasswordController, "Konfirmasi Kata Sandi"),

                SizedBox(height: 16.0),
                isLoading(name: 'loadButton')
                    ? ElevatedButton.icon(
                        icon: Container(
                          width: 24,
                          height: 24,
                          padding: const EdgeInsets.all(2.0),
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 3,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          elevation: 2.0,
                          minimumSize: const Size.fromHeight(50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                        onPressed: () {},
                        label: Text('Loading...',
                            style: defaultTextTheme.labelLarge),
                      )
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          elevation: 2.0,
                          minimumSize: const Size.fromHeight(50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                        onPressed: _register,
                        child:
                            Text('Daftar', style: defaultTextTheme.labelLarge),
                      ),
                SizedBox(height: 16.0),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: defaultTextTheme.bodySmall,
                    children: <TextSpan>[
                      TextSpan(
                        style:
                            TextStyle(color: ThemeColor.get(context).grey600),
                        text: 'Sudah punya akun? ',
                      ),
                      TextSpan(
                          style:
                              TextStyle(color: ThemeColor.get(context).green),
                          text: 'Masuk',
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              routeTo(LoginPage.path,
                                  navigationType: NavigationType.pushReplace);
                            }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: SizedBox(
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
              borderSide: BorderSide(color: ThemeColor.get(context).grey400),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4.0),
              borderSide: BorderSide(color: ThemeColor.get(context).green),
            ),
            labelText: label,
            floatingLabelStyle: defaultTextTheme.bodySmall!
                .copyWith(color: ThemeColor.get(context).green),
            labelStyle: defaultTextTheme.labelLarge!
                .copyWith(color: ThemeColor.get(context).grey400),
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: SizedBox(
        height: 44.0,
        child: TextField(
          controller: controller,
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
              onPressed: () {
                setState(() {
                  isPasswordVisible = !isPasswordVisible;
                });
              },
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4.0),
              borderSide: BorderSide(color: ThemeColor.get(context).grey400),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4.0),
              borderSide: BorderSide(color: ThemeColor.get(context).green),
            ),
            labelText: label,
            floatingLabelStyle: defaultTextTheme.bodySmall!
                .copyWith(color: ThemeColor.get(context).green),
            labelStyle: defaultTextTheme.labelLarge!
                .copyWith(color: ThemeColor.get(context).grey400),
          ),
        ),
      ),
    );
  }

  void _register() async {
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (password != confirmPassword) {
      _showCustomDialog(
        context: context,
        title: "Konfirmasi Gagal",
        message: "Kata sandi dan konfirmasi tidak cocok.",
      );
      return;
    }

    setLoading(true, name: 'loadButton');

    final success = await api<ApiService>((request) {
      return request.registerPuskesmas(
        _provinsiController.text.trim(),
        _kotaController.text.trim(),
        _namaPuskesmasController.text.trim(),
        _firstNameController.text.trim(),
        _lastNameController.text.trim(),
        _emailController.text.trim(),
        _teleponController.text.trim(),
        password,
        confirmPassword,
      );
    }, context: context);

    setLoading(false, name: 'loadButton');

    if (success == true) {
      const snackBar =
          SnackBar(content: Text('Pendaftaran berhasil, silakan login.'));
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
      routeTo(LoginPage.path, navigationType: NavigationType.pushReplace);
    }
  }
}

void _showCustomDialog({
  required BuildContext context,
  required String title,
  required String message,
}) {
  showDialog(
    context: context,
    builder: (_) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.info_outline, color: Color(0xFF00A98F), size: 48),
            const SizedBox(height: 16),
            Text(title,
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF00A98F))),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.black87)),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF00A98F),
                  padding: EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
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
