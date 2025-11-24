import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../widgets/main_drawer.dart';

class SettingsPage extends StatefulWidget {
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  // Controllers
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final companyNameController = TextEditingController();
  final companyLocationController = TextEditingController();
  final companyPhoneController = TextEditingController();

  bool loading = true;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);

    loadCompanyData();
    loadUserData();
  }

  // ================================
  // تحميل بيانات الشركة
  // ================================
  Future<void> loadCompanyData() async {
    try {
      final res = await http.get(Uri.parse("http://localhost:3010/company"));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        companyNameController.text = data["name"] ?? "";
        companyLocationController.text = data["location"] ?? "";
        companyPhoneController.text = data["phone"] ?? "";
      }
    } catch (e) {
      print("خطأ: $e");
    }

    setState(() => loading = false);
  }

  // ================================
  // تحميل بيانات المستخدم
  // ================================
  Future<void> loadUserData() async {
    try {
      final res = await http.get(Uri.parse("http://localhost:3010/user"));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        usernameController.text = data["username"] ?? "";
      }
    } catch (e) {
      print("خطأ: $e");
    }
  }

  // ================================
  // حفظ بيانات الشركة
  // ================================
  Future<void> saveCompanyData() async {
    final body = {
      "name": companyNameController.text,
      "location": companyLocationController.text,
      "phone": companyPhoneController.text
    };

    final res = await http.post(
      Uri.parse("http://localhost:3010/company/update"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );

    if (res.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("تم حفظ بيانات الشركة بنجاح")),
      );
    }
  }

  // ================================
  // تعديل اسم المستخدم
  // ================================
  Future<void> updateUsername() async {
    final res = await http.post(
      Uri.parse("http://localhost:3010/user/update-username"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"username": usernameController.text}),
    );

    if (res.statusCode == 200) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("تم تعديل اسم المستخدم")));
    }
  }

  // ================================
  // تعديل كلمة المرور
  // ================================
  Future<void> updatePassword() async {
    final res = await http.post(
      Uri.parse("http://localhost:3010/user/update-password"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"password": passwordController.text}),
    );

    if (res.statusCode == 200) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("تم تعديل كلمة المرور")));
    }
  }

  // ================================
  // واجهة الصفحة
  // ================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MainDrawer(),
      appBar: AppBar(
        title: Text("الإعدادات"),
bottom: TabBar(
  controller: tabController,
  labelColor: Colors.white, // لون التاب المحدد
  unselectedLabelColor: Color.fromARGB(255, 150, 210, 250), // لون التاب الغير محدد
  indicatorColor: Colors.white, // لون الخط تحت التاب
  indicatorWeight: 3, // سماكة الخط
  tabs: [
    Tab(
      icon: Icon(Icons.business),
      child: Text(
        "بيانات الشركة",
        style: TextStyle(fontSize: 18),
      ),
    ),
    Tab(
      icon: Icon(Icons.person),
      child: Text(
        "المستخدم",
        style: TextStyle(fontSize: 18),
      ),
    ),
  ],
),


      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: tabController,
              children: [
                // =========== تبويب الشركة ===========
// =========== تبويب الشركة ===========
Padding(
  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
  child: Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1500),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: const Color.fromARGB(255, 2, 82, 119).withOpacity(0.2),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: companyNameController,
              decoration: InputDecoration(labelText: "اسم الشركة"),
            ),
            SizedBox(height: 10),
            TextField(
              controller: companyLocationController,
              decoration: InputDecoration(labelText: "الموقع"),
            ),
            SizedBox(height: 10),
            TextField(
              controller: companyPhoneController,
              decoration: InputDecoration(labelText: "رقم التلفون"),
              keyboardType: TextInputType.phone,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveCompanyData,
              child: Text("حفظ البيانات"),
            ),
          ],
        ),
      ),
    ),
  ),
),

// =========== تبويب المستخدم ===========
Padding(
  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
  child: Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1500),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: const Color.fromARGB(255, 2, 82, 119).withOpacity(0.2),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: usernameController,
              decoration: InputDecoration(labelText: "اسم المستخدم الجديد"),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: updateUsername,
              child: Text("تعديل الاسم"),
            ),
            Divider(height: 40),
            TextField(
              controller: passwordController,
              decoration: InputDecoration(labelText: "كلمة المرور الجديدة"),
              obscureText: true,
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: updatePassword,
              child: Text("تعديل كلمة المرور"),
            ),
          ],
        ),
      ),
    ),
  ),
),


              ],
            ),
    );
  }
}
