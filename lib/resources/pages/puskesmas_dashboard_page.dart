import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';
import 'package:stunt_shield_app/app/models/user.dart';
import 'package:stunt_shield_app/app/networking/api_service.dart';
import 'package:stunt_shield_app/bootstrap/helpers.dart';
import 'package:stunt_shield_app/resources/widgets/food_recipe_widget.dart';
import 'package:stunt_shield_app/resources/widgets/nutrition_calculator_widget.dart';
import 'package:stunt_shield_app/resources/widgets/education_widget.dart';
import 'package:stunt_shield_app/resources/widgets/profile_widget.dart';
import 'package:stunt_shield_app/resources/pages/monitoring_page.dart';

class PuskesmasDashboardPage extends NyStatefulWidget {
  static const path = '/dashboard-puskesmas';

  PuskesmasDashboardPage({Key? key}) : super(key: key);

  @override
  _PuskesmasDashboardPageState createState() => _PuskesmasDashboardPageState();
}

class _PuskesmasDashboardPageState extends NyState<PuskesmasDashboardPage> {
  Map<String, dynamic>? puskesmas;
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    FoodRecipe(),
    MonitoringPage(), // ← ini akan diganti nanti di tahap 2
    NutritionCalculator(),
    Education(),
    Profile(),
  ];

  @override
  void initState() {
    super.initState();
    loadPuskesmasData();
  }

 Future<void> loadPuskesmasData() async {
    setLoading(true, name: 'loadPuskesmas');
    try {
      User? user = await Auth.user<User>();
      if (user == null) return;

      final response = await api<ApiService>((request) => request.network(
            request: (req) => req.get(
                "/puskesmas?filters[user][id][\$eq]=${user.id}&populate=*"),
          ));

      if (response != null && response is Map<String, dynamic>) {
        final List<dynamic> data = response['data'] ?? [];
        if (data.isNotEmpty) {
          setState(() {
            puskesmas = data[0]['attributes'];
          });
        }
      }
    } finally {
      setLoading(false, name: 'loadPuskesmas');
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading(name: 'loadPuskesmas')
          ? const Center(child: CircularProgressIndicator())
          : _pages[_selectedIndex],
      bottomNavigationBar: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: SalomonBottomBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          itemPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          items: [
            /// Food Recipe
            SalomonBottomBarItem(
              icon: SvgPicture.network(
                'https://res.cloudinary.com/stunt-shield-cloudinary/image/upload/v1691373830/Stunt%20Shield%20App%20Assets/icon_5_qfut5u.svg',
                placeholderBuilder: (context) => const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(),
                ),
              ),
              activeIcon: SvgPicture.network(
                'https://res.cloudinary.com/stunt-shield-cloudinary/image/upload/v1691373828/Stunt%20Shield%20App%20Assets/ep_food_hk2wjf.svg',
                placeholderBuilder: (context) => const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(),
                ),
              ),
              title: const Text('Resep'),
              selectedColor: ThemeColor.get(context).primary,
            ),

            /// List (Tombol tengah)
           SalomonBottomBarItem(
              icon: Image.asset(
                'public/assets/app_icon/monitoring.png',
                width: 45,
                height: 45,
                fit: BoxFit.contain,
              ),
              activeIcon: Image.asset(
                'public/assets/app_icon/monitoring1.png',
                width: 45,
                height: 45,
                fit: BoxFit.contain,
              ),
              title: const Text('Monitoring'),
              selectedColor: ThemeColor.get(context).primary,
            ),

            /// Nutrition Calculator
            SalomonBottomBarItem(
              icon: SvgPicture.network(
                'https://res.cloudinary.com/stunt-shield-cloudinary/image/upload/v1691373832/Stunt%20Shield%20App%20Assets/icon_12_cvotrn.svg',
                placeholderBuilder: (context) => const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(),
                ),
              ),
              activeIcon: SvgPicture.network(
                'https://res.cloudinary.com/stunt-shield-cloudinary/image/upload/v1691373828/Stunt%20Shield%20App%20Assets/2_ligugm.svg',
                placeholderBuilder: (context) => const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(),
                ),
              ),
              title: const Text('Hitung'),
              selectedColor: ThemeColor.get(context).primary,
            ),

            /// Education
            SalomonBottomBarItem(
              icon: SvgPicture.network(
                'https://res.cloudinary.com/stunt-shield-cloudinary/image/upload/v1691373832/Stunt%20Shield%20App%20Assets/icon_7_ta63uw.svg',
                placeholderBuilder: (context) => const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(),
                ),
              ),
              activeIcon: SvgPicture.network(
                'https://res.cloudinary.com/stunt-shield-cloudinary/image/upload/v1691373829/Stunt%20Shield%20App%20Assets/fluent_news-16-filled_iwfjz2.svg',
                placeholderBuilder: (context) => const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(),
                ),
              ),
              title: const Text('Edukasi'),
              selectedColor: ThemeColor.get(context).primary,
            ),

            /// Profile
            SalomonBottomBarItem(
              icon: SvgPicture.network(
                'https://res.cloudinary.com/stunt-shield-cloudinary/image/upload/v1692020115/Stunt%20Shield%20App%20Assets/profile_icon_tvui9g.svg',
                placeholderBuilder: (context) => const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(),
                ),
              ),
              activeIcon: SvgPicture.network(
                'https://res.cloudinary.com/stunt-shield-cloudinary/image/upload/v1691373828/Stunt%20Shield%20App%20Assets/iconamoon_profile-fill_kf5mhj.svg',
                placeholderBuilder: (context) => const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(),
                ),
              ),
              title: const Text('Profil'),
              selectedColor: ThemeColor.get(context).primary,
            ),
          ],
        ),
      ),
    );
  }
}
