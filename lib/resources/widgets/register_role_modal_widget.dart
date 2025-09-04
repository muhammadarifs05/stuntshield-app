import 'package:flutter/material.dart';
import 'package:stunt_shield_app/resources/pages/register_page.dart';
import 'package:stunt_shield_app/resources/pages/register_posyandu_page.dart';
import 'package:stunt_shield_app/resources/pages/register_puskesmas_page.dart';
import 'package:nylo_framework/nylo_framework.dart';

Future<void> showRegisterRoleModal(BuildContext context) async {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      "Daftar Sebagai",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  )
                ],
              ),
              const SizedBox(height: 12),
              _buildRoleButton(
                icon: Icons.local_hospital,
                label: "Puskesmas",
                onTap: () {
                  Navigator.of(context).pop();
                  routeTo(RegisterPuskesmasPage.path, data: {"roleId": 4});
                },
              ),
              const SizedBox(height: 12),
              _buildRoleButton(
                icon: Icons.person,
                label: "Orang Tua / Pribadi",
                onTap: () {
                  Navigator.of(context).pop();
                  routeTo(RegisterPage.path, data: {"roleId": 1});
                },
              ),
              const SizedBox(height: 12),
              _buildRoleButton(
                icon: Icons.child_care,
                label: "Posyandu",
                onTap: () {
                  Navigator.of(context).pop();
                  routeTo(RegisterPosyanduPage.path, data: {"roleId": 3});
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget _buildRoleButton({
  required IconData icon,
  required String label,
  required VoidCallback onTap,
}) {
  return ElevatedButton(
    style: ElevatedButton.styleFrom(
      padding: const EdgeInsets.symmetric(vertical: 16),
      backgroundColor: const Color(0xFFEFFEF9),
      foregroundColor: Colors.black,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    onPressed: onTap,
    child: Row(
      children: [
        Icon(icon, size: 28),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(fontSize: 16)),
      ],
    ),
  );
}
