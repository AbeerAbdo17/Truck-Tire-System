import 'package:flutter/material.dart';
import 'package:truck_tire/screens/items_screen.dart';
import 'package:truck_tire/screens/purchases_screen.dart';
import 'package:truck_tire/screens/TireChange.dart';
import 'package:truck_tire/screens/reports_page.dart';
import 'package:truck_tire/screens/settings_page.dart';
import 'package:truck_tire/main.dart';


class MainDrawer extends StatelessWidget {
  const MainDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // ===== Drawer Header =====
            DrawerHeader(
              decoration: BoxDecoration(color: Theme.of(context).primaryColor),
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    right: 0,
                    child: IconButton(
                      icon: Icon(Icons.close, color: Colors.white, size: 28),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  Center(
                    child: Text(
                      "القائمة الرئيسية",
                      style: TextStyle(color: Colors.white, fontSize: 22),
                    ),
                  ),
                ],
              ),
            ),

            // ===== Navigation Items =====
            ListTile(
              leading: const Icon(Icons.list_alt),
              title: const Text("شاشة الأصناف"),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => ItemsScreen()),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.shopping_cart),
              title: const Text("شاشة المشتريات"),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => PurchasesScreen()),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.swap_horiz),
              title: const Text("شاشة تبديل الإطارات"),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => TireChangePage()),
                );
              },
            ),

            ListTile(
              leading: Icon(Icons.receipt_long),
              title: Text("التقارير"),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => ReportsPage()),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("الإعدادات"),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => SettingsPage()),
                );
              },
            ),

            Divider(),

       ListTile(
  leading: Icon(Icons.logout),
  title: Text("تسجيل الخروج"),
  onTap: () {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  },
),

          ],
        ),
      ),
    );
  }
}
