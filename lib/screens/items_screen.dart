import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:truck_tire/api.dart';
import 'package:truck_tire/screens/TireChange.dart';

import '../widgets/main_drawer.dart';

class ItemsScreen extends StatefulWidget {
  @override
  _ItemsScreenState createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // ======================= VARIABLES =======================
  List<dynamic> drivers = [];
  List<dynamic> driverList = [];
  List<dynamic> tireList = [];
  List<dynamic> truckList = [];

  int? selectedDriverId;

  int? editingDriverId;
  int? editingTireId;
  int? editingTruckId;

  // ======================= CONTROLLERS =======================
  TextEditingController driverNoC = TextEditingController();
  TextEditingController driverNameC = TextEditingController();

  TextEditingController typeC = TextEditingController();
  TextEditingController manuC = TextEditingController();
  TextEditingController indC = TextEditingController();
  TextEditingController sizeC = TextEditingController();
  TextEditingController priceC = TextEditingController();

  TextEditingController truckNameC = TextEditingController();
  TextEditingController plateC = TextEditingController();

  TextEditingController trailer1C = TextEditingController();
TextEditingController trailer2C = TextEditingController();


  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    loadDrivers();
    fetchDrivers();
    fetchTires();
    fetchTrucks();
  }

  // ======================= DRIVER =======================

  Future<void> loadDrivers() async {
    drivers = await Api.getDrivers();
    setState(() {});
  }

  Future<void> fetchDrivers() async {
    driverList = await Api.getDrivers();
    setState(() {});
  }

  void editDriver(Map d) {
    editingDriverId = d["id"];
    driverNoC.text = d["driver_no"];
    driverNameC.text = d["name"];
  }

  Future<void> saveDriver() async {
    if (editingDriverId == null) {
      await Api.addDriver(driverNoC.text, driverNameC.text);
    } else {
      await Api.updateDriver(editingDriverId!, driverNoC.text, driverNameC.text);
    }

    editingDriverId = null;
    driverNoC.clear();
    driverNameC.clear();

    fetchDrivers();
    loadDrivers();

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("تم حفظ السائق")));
  }


Future<void> confirmDeleteDriver(int id) async {
  bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text("تأكيد الحذف"),
      content: Text("هل أنت متأكد من حذف السائق؟"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text("إلغاء"),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text("حذف"),
        ),
      ],
    ),
  );

  if (confirmed == true) {
    deleteDriver(id);
  }
}

Future<void> confirmDeleteTire(int id) async {
  bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text("تأكيد الحذف"),
      content: Text("هل أنت متأكد من حذف الإطار؟"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text("إلغاء"),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text("حذف"),
        ),
      ],
    ),
  );

  if (confirmed == true) {
    deleteTire(id);
  }
}

Future<void> confirmDeleteTruck(int id) async {
  bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text("تأكيد الحذف"),
      content: Text("هل أنت متأكد من حذف الشاحنة؟"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text("إلغاء"),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text("حذف"),
        ),
      ],
    ),
  );

  if (confirmed == true) {
    deleteTruck(id);
  }
}



 Future<void> deleteDriver(int id) async {
  try {
    final response = await http.post(
      Uri.parse('$API_BASE/driver/delete'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"id": id}),
    );

    if (response.statusCode == 200) {
      fetchDrivers();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("تم حذف السائق بنجاح")),
      );
    } else {
      final error = jsonDecode(response.body)["message"];
      // نظهر رسالة واضحة لو السائق مرتبط بشاحنة أو أي قيود
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("فشل الحذف: $error")),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("حدث خطأ غير متوقع")),
    );
  }
}


  // ======================= TIRE =======================

  Future<void> fetchTires() async {
    tireList = await Api.getTires();
    setState(() {});
  }

  void editTire(Map t) {
    editingTireId = t["id"];
    typeC.text = t["type_name"];
    manuC.text = t["manufacturer"];

    priceC.text = t["price"] != null ? t["price"].toString() : '';
  }

Future<void> saveTire() async {
  if (editingTireId == null) {
    await Api.addTire({
      "type_name": typeC.text,  // النوع + المقاس في حقل واحد
      "manufacturer": manuC.text,
      "price": double.tryParse(priceC.text) ?? 0
    });
  } else {
    await Api.updateTire({
      "id": editingTireId,
      "type_name": typeC.text,
      "manufacturer": manuC.text,
      "price": double.tryParse(priceC.text) ?? 0
    });
  }

  editingTireId = null;
  typeC.clear();
  manuC.clear();
  priceC.clear();

  fetchTires();

  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text("تم حفظ الإطار")));
}


Future<void> deleteTire(int id) async {
  try {
    final response = await http.post(
      Uri.parse('$API_BASE/tire/delete'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"id": id}),
    );

    if (response.statusCode == 200) {
      fetchTires();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("تم حذف الإطار بنجاح")),
      );
    } else {
      final error = jsonDecode(response.body)["message"];
      // بدل رمي Exception، نظهر SnackBar للمستخدم
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("فشل الحذف: $error")),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("حدث خطأ غير متوقع")),
    );
  }
}



  // ======================= TRUCK =======================

  Future<void> fetchTrucks() async {
    truckList = await Api.getTrucks();
    setState(() {});
  }

  void editTruck(Map v) {
    editingTruckId = v["id"];
    truckNameC.text = v["name"];
    plateC.text = v["truck_plate"];
    selectedDriverId = v["driver_id"];
  }

Future<void> saveTruck() async {
  final data = {
    "name": truckNameC.text,
    "truck_plate": plateC.text,
    "driver_id": selectedDriverId,
    "trailer1_plate": trailer1C.text.isEmpty ? null : trailer1C.text,
    "trailer2_plate": trailer2C.text.isEmpty ? null : trailer2C.text,
  };

  if (editingTruckId == null) {
    await Api.addTruck(data);
  } else {
    data["id"] = editingTruckId;
    await Api.updateTruck(data);
  }

  editingTruckId = null;
  truckNameC.clear();
  plateC.clear();
  trailer1C.clear();
  trailer2C.clear();
  selectedDriverId = null;

  fetchTrucks();

  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("تم حفظ الشاحنة")));
}


  Future<void> deleteTruck(int id) async {
    await Api.deleteTruck(id);
    fetchTrucks();
  }

  // ======================= UI =======================
  @override
Widget build(BuildContext context) {
  return Scaffold(
    drawer: MainDrawer(),
appBar: AppBar(
  title: Text(
    "شاشة الأصناف",
    style: TextStyle(
      fontSize: 24, // حجم الخط هنا أكبر
      fontWeight: FontWeight.bold,
    ),
  ),
bottom: TabBar(
  labelColor: const Color.fromARGB(255, 255, 255, 255), // لون التاب المحدد
  unselectedLabelColor: const Color.fromARGB(255, 150, 210, 250),
  controller: _tabController,
  tabs: [
    Tab(
      icon: const Icon(Icons.tire_repair),
      child: Text(
        "الإطارات",
        style: const TextStyle(fontSize: 18),
      ),
    ),
    Tab(
      icon: const Icon(Icons.person),
      child: Text(
        "السائقين",
        style: const TextStyle(fontSize: 18),
      ),
    ),
    Tab(
      icon: const Icon(Icons.local_shipping),
      child: Text(
        "الشاحنات",
        style: const TextStyle(fontSize: 18),
      ),
    ),
  ],
),

),

    body: TabBarView(
      controller: _tabController,
      children: [
        // كل تبويب جوه ScrollView و Container موحد
        SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(50),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1500),
                child: tiresTab(),   // نفس الفكرة تنطبق على driversTab و trucksTab
              ),
            ),
          ),
        ),
        SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(50),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1500),
                child: driversTab(),
              ),
            ),
          ),
        ),
        SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(50),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1500),
                child: trucksTab(),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}


  // ======================= TABS =======================

Widget driversTab() {
  return SingleChildScrollView(
    padding: EdgeInsets.all(16),
    child: Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(controller: driverNoC, decoration: InputDecoration(labelText: "رقم السائق")),
          SizedBox(height: 12),
          TextField(controller: driverNameC, decoration: InputDecoration(labelText: "اسم السائق")),
          SizedBox(height: 16),
          Align(
  alignment: Alignment.center, // اختيار موقع الزر
  child: SizedBox(
    width: 150, // تحديد العرض
    child: ElevatedButton(
      onPressed: saveDriver,
      child: Text(editingDriverId == null ? "إضافة سائق" : "تعديل السائق"),
    ),
  ),
),

          SizedBox(height: 24),
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: driverList.length,
            itemBuilder: (context, i) {
              final d = driverList[i];
              return Card(
                child: ListTile(
                  title: Text(d["name"]),
                  subtitle: Text("رقم: ${d["driver_no"]}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: Icon(Icons.edit, color: Colors.blue), onPressed: () => editDriver(d)),
                      IconButton(
  icon: Icon(Icons.delete, color: Colors.red),
  onPressed: () => confirmDeleteDriver(d["id"]),
),

                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    ),
  );
}

Widget tiresTab() {
  return SingleChildScrollView(
    padding: EdgeInsets.all(16),
    child: Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
  controller: typeC,
  decoration: InputDecoration(labelText: "نوع الإطار و المقاس"),
),

          SizedBox(height: 12),
          TextField(controller: manuC, decoration: InputDecoration(labelText: "الشركة المصنعة")),
          SizedBox(height: 12),
          // TextField(controller: sizeC, decoration: InputDecoration(labelText: "المقاس")),
          // SizedBox(height: 12),
          TextField(controller: priceC, decoration: InputDecoration(labelText: "السعر")),
          SizedBox(height: 16),
         Align(
  alignment: Alignment.center,
  child: SizedBox(
    width: 150,
    child: ElevatedButton(
      onPressed: saveTire,
      child: Text(editingTireId == null ? "إضافة إطار" : "تعديل الإطار"),
    ),
  ),
),

          SizedBox(height: 24),
     ListView.builder(
  shrinkWrap: true,
  physics: NeverScrollableScrollPhysics(),
  itemCount: tireList.length,
  itemBuilder: (context, i) {
    final t = tireList[i];
    return Card(
      child: ListTile(
        title: Text(t["type_name"]),
         subtitle: Text("${t["manufacturer"]} - السعر: ${t["price"]}"),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: Icon(Icons.edit, color: Colors.blue), onPressed: () => editTire(t)),
            IconButton(
  icon: Icon(Icons.delete, color: Colors.red),
  onPressed: () => confirmDeleteTire(t["id"]),
),

          ],
        ),
      ),
    );
  },
)

        ],
      ),
    ),
  );
}

Widget trucksTab() {
  return SingleChildScrollView(
    padding: EdgeInsets.all(16),
    child: Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(controller: truckNameC, decoration: InputDecoration(labelText: "اسم الشاحنة")),
          SizedBox(height: 12),
          TextField(controller: plateC, decoration: InputDecoration(labelText: "رقم اللوحة")),
          SizedBox(height: 12),
          TextField(controller: trailer1C, decoration: InputDecoration(labelText: "ترلة 1 (رقم اللوحة)")),
          SizedBox(height: 12),
          TextField(controller: trailer2C, decoration: InputDecoration(labelText: "ترلة 2 (رقم اللوحة)")),
          SizedBox(height: 12),
          DropdownButton<int>(
            value: selectedDriverId,
            hint: Text("اختر السائق"),
            isExpanded: true,
            items: drivers.map<DropdownMenuItem<int>>((d) {
              return DropdownMenuItem<int>(
                value: d["id"] as int,
                child: Text(d["name"]),
              );
            }).toList(),
            onChanged: (v) => setState(() => selectedDriverId = v),
          ),
          SizedBox(height: 16),
          Align(
            alignment: Alignment.center,
            child: SizedBox(
              width: 150,
              child: ElevatedButton(
                onPressed: saveTruck,
                child: Text(editingTruckId == null ? "إضافة شاحنة" : "تعديل الشاحنة"),
              ),
            ),
          ),
          SizedBox(height: 24),
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: truckList.length,
            itemBuilder: (context, i) {
              final v = truckList[i];
              return Card(
                child: ListTile(
                  title: Text(v["name"]),
                  subtitle: Text("لوحة: ${v["truck_plate"]} | ترلة1: ${v["trailer1_plate"] ?? '-'} | ترلة2: ${v["trailer2_plate"] ?? '-'}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: Icon(Icons.edit, color: Colors.blue), onPressed: () => editTruck(v)),
                      IconButton(
  icon: Icon(Icons.delete, color: Colors.red),
  onPressed: () => confirmDeleteTruck(v["id"]),
),

                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    ),
  );
}

}
