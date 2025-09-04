import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:stunt_shield_app/app/models/user.dart';
import 'package:stunt_shield_app/app/networking/api_service.dart';
import 'package:stunt_shield_app/bootstrap/helpers.dart';
import 'package:stunt_shield_app/resources/pages/main_page.dart';
import 'package:stunt_shield_app/resources/pages/register_page.dart';
import 'package:stunt_shield_app/resources/pages/posyandu_dashboard_page.dart';
import 'package:stunt_shield_app/resources/pages/puskesmas_dashboard_page.dart';
import 'package:stunt_shield_app/resources/pages/request_forgot_password_page.dart';
import 'package:stunt_shield_app/resources/themes/text_theme/default_text_theme.dart';
import 'package:stunt_shield_app/resources/widgets/safearea_widget.dart';
// import 'package:stunt_shield_app/resources/widgets/register_role_modal_widget.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nylo_framework/nylo_framework.dart';
import '/app/controllers/controller.dart';

class LoginPage extends NyStatefulWidget {
  final Controller controller = Controller();

  static const path = '/login';

  LoginPage({Key? key}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends NyState<LoginPage> {
  bool isPasswordVisible = false;
  // late TapGestureRecognizer _registerTapRecognizer;
  TextEditingController _emailController = TextEditingController();
  TextEditingController _passwordController = TextEditingController();

  // ===== Tambahan untuk Role =====
  String _selectedRole = "Umum"; // Default role
  final List<String> _roles = ["Posyandu", "Puskesmas", "Umum"];

  @override
  init() async {
    super.init();
    isPasswordVisible = true;

    // _registerTapRecognizer = TapGestureRecognizer()
    //   ..onTap = () {
    //     showRegisterRoleModal(context);
    //   };
  }

  @override
  void dispose() {
    _emailController.clear();
    _passwordController.clear();
    // _registerTapRecognizer.dispose();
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
                    SizedBox(
                      width: 16.0,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          'Selamat Datang Kembali!',
                          style: defaultTextTheme.labelLarge!
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          'Ayo Masuk',
                          style: defaultTextTheme.bodySmall!
                              .copyWith(color: ThemeColor.get(context).grey600),
                        )
                      ],
                    )
                  ],
                ),
                SizedBox(height: 32.0),
                SvgPicture.network(
                  'https://res.cloudinary.com/stunt-shield-cloudinary/image/upload/v1688356447/Stunt%20Shield%20App%20Assets/login-illustration_epvqju.svg',
                  placeholderBuilder: (BuildContext context) => Container(
                    padding: const EdgeInsets.all(30.0),
                    child: const CircularProgressIndicator(),
                  ),
                ),
                SizedBox(height: 32.0),

                // ========== DROPDOWN PILIHAN ROLE ==========
                DropdownButtonFormField<String>(
                  value: _selectedRole,
                  decoration: InputDecoration(
                    labelText: 'Login Sebagai',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4.0),
                    ),
                  ),
                  items: _roles
                      .map((role) => DropdownMenuItem(
                            value: role,
                            child: Text(role),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedRole = value!;
                    });
                  },
                ),
                SizedBox(height: 16.0),

                SizedBox(
                  height: 44.0,
                  child: TextField(
                    cursorHeight: 20.0,
                    controller: _emailController,
                    textAlignVertical: TextAlignVertical.top,
                    style: defaultTextTheme.labelLarge,
                    decoration: InputDecoration(
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4.0),
                        borderSide:
                            BorderSide(color: ThemeColor.get(context).grey400),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4.0),
                        borderSide:
                            BorderSide(color: ThemeColor.get(context).green),
                      ),
                      labelText: 'Email',
                      floatingLabelStyle: defaultTextTheme.bodySmall!
                          .copyWith(color: ThemeColor.get(context).green),
                      labelStyle: defaultTextTheme.labelLarge!
                          .copyWith(color: ThemeColor.get(context).grey400),
                    ),
                  ),
                ),
                SizedBox(
                  height: 16.0,
                ),
                SizedBox(
                  height: 44.0,
                  child: TextField(
                    keyboardType: TextInputType.visiblePassword,
                    textInputAction: TextInputAction.done,
                    obscureText: isPasswordVisible,
                    cursorHeight: 20.0,
                    controller: _passwordController,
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
                        borderSide:
                            BorderSide(color: ThemeColor.get(context).grey400),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4.0),
                        borderSide:
                            BorderSide(color: ThemeColor.get(context).green),
                      ),
                      labelText: 'Kata Sandi',
                      floatingLabelStyle: defaultTextTheme.bodySmall!
                          .copyWith(color: ThemeColor.get(context).green),
                      labelStyle: defaultTextTheme.labelLarge!
                          .copyWith(color: ThemeColor.get(context).grey400),
                    ),
                  ),
                ),
                SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: RichText(
                    text: TextSpan(
                        text: 'Lupa Kata Sandi?',
                        style: defaultTextTheme.bodySmall!.copyWith(
                          color: ThemeColor.get(context).green,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            routeTo(RequestForgotPasswordPage.path);
                          }),
                  ),
                ),
                SizedBox(height: 16.0),
                isLoading(name: 'loadLogin')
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
                        onPressed: () {
                          _login(
                            _emailController.text,
                            _passwordController.text,
                            _selectedRole, // KIRIM role terpilih
                          );
                        },
                        label: Text(
                          'Loading...',
                          style: defaultTextTheme.labelLarge,
                        ),
                      )
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          elevation: 2.0,
                          minimumSize: const Size.fromHeight(50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                        onPressed: () {
                          _login(
                            _emailController.text,
                            _passwordController.text,
                            _selectedRole, // KIRIM role terpilih
                          );
                        },
                        child: Text(
                          'Masuk',
                          style: defaultTextTheme.labelLarge,
                        ),
                      ),
                SizedBox(height: 16.0),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: defaultTextTheme.bodySmall,
                    children: <TextSpan>[
                      TextSpan(
                        style: TextStyle(
                          color: ThemeColor.get(context).grey600,
                        ),
                        text: 'Belum punya akun? ',
                      ),
                       TextSpan(
                        text: 'Daftar',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: ThemeColor.get(context).green,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            routeTo(RegisterPage
                                .path); // Navigasi ke halaman Register
                          },
                        // recognizer: _registerTapRecognizer,
                      ),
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

  // ========== FUNGSI LOGIN (MODIFIKASI CEK ROLE) ==========
 Future<void> _login(
    String identifier, String password, String selectedRole) async {
    
    await Auth.remove();

    await validate(
      rules: {"email address": "email", "Password": "not_empty"},
      data: {"email address": identifier, "Password": password},
      onSuccess: () async {
        setLoading(true, name: 'loadLogin');
      
        final loginResponse = await api<ApiService>(
          (request) => request.fetchUser(identifier, password),
          context: context,
        );

        if (loginResponse == null) {
          showToastNotification(
            context,
            title: "Login Gagal",
            description: "Email atau password salah.",
            style: ToastNotificationStyleType.DANGER,
          );
          setLoading(false, name: 'loadLogin');
          return;
        }

        // ⬇️ Ambil token dan simpan ke Auth agar fetch /users/me tidak 401
        User user = loginResponse;
        await Auth.set(user);

        final userMe = await api<ApiService>((request) => request.network(
            request: (req) => req.get('/users/me?populate=role,posyandu')));

        final roleType = userMe?['role']?['type'];

        if (roleType == 'posyandu' && userMe?['posyandu'] == null) {
          showToastNotification(
            context,
            title: "Gagal",
            description: "Akun POSYANDU belum memiliki data posyandu.",
            style: ToastNotificationStyleType.WARNING,
          );
          setLoading(false, name: 'loadLogin');
          return;
        }

        // ⬇️ Buat objek user dan isi properti tambahan
        user.username = userMe?['username'];
        user.posyanduId = userMe?['posyandu']?['id'];
        await Auth.set(user);

        // Ambil roleName
        final roleName =
            userMe?['role'] != null ? userMe!['role']['name'] : null;

        if (_selectedRole == "Umum") {
          if (roleName == "Posyandu" || roleName == "Puskesmas") {
            showToastNotification(
              context,
              title: "Gagal",
              description:
                  "Tidak dapat login sebagai Umum, pilih role yang sesuai.",
              style: ToastNotificationStyleType.WARNING,
            );
            setLoading(false, name: 'loadLogin');
            return;
          } else {
            routeTo(MainPage.path,
                navigationType: NavigationType.pushAndForgetAll);
            setLoading(false, name: 'loadLogin');
            return;
          }
        }

        if (roleName == null) {
          showToastNotification(
            context,
            title: "Gagal",
            description: "Role pengguna tidak ditemukan.",
            style: ToastNotificationStyleType.DANGER,
          );
          setLoading(false, name: 'loadLogin');
          return;
        }

        if (roleName.toLowerCase() != selectedRole.toLowerCase()) {
          showToastNotification(
            context,
            title: "Gagal",
            description: "Anda bukan pengguna $selectedRole.",
            style: ToastNotificationStyleType.WARNING,
          );
          setLoading(false, name: 'loadLogin');
          return;
        }

        // if (userMe?['posyandu'] == null && roleName == "Posyandu") {
        //   showToastNotification(
        //     context,
        //     title: "Gagal",
        //     description: "Akun belum terhubung ke posyandu manapun.",
        //     style: ToastNotificationStyleType.DANGER,
        //   );
        //   setLoading(false, name: 'loadLogin');
        //   return;
        // }

        // Routing sesuai role
        if (roleName == "Posyandu") {
          routeTo(PosyanduDashboardPage.path,
              navigationType: NavigationType.pushAndForgetAll);
        } else if (roleName == "Puskesmas") {
          routeTo(PuskesmasDashboardPage.path,
              navigationType: NavigationType.pushAndForgetAll);
        } else {
          routeTo(MainPage.path,
              navigationType: NavigationType.pushAndForgetAll);
        }
      },
    );
  }
}
