import 'dart:convert';
import 'dart:ui' as ui;
// import 'dart:html' as html; // for localStorage
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:intl/intl.dart';
import 'package:truck_tire/screens/items_screen.dart';
import 'package:truck_tire/screens/purchases_screen.dart';
import 'package:truck_tire/screens/reports_page.dart';
import 'package:truck_tire/screens/settings_page.dart';

void main() {
  runApp(const MyApp());
}

const API_BASE = 'http://localhost:3010'; // عدّلي لو البورت/المسار مختلف

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TrekTire - Tire Change',
      theme: ThemeData(
        primaryColor: const Color.fromARGB(255, 2, 82, 119),
        scaffoldBackgroundColor: const Color(0xFFF9FAFB),
        fontFamily: 'Inter',
      ),
      home: const TireChangePage(),
    );
  }
}

class TireChangePage extends StatefulWidget {
  const TireChangePage({super.key});
  @override
  State<TireChangePage> createState() => _TireChangePageState();
}

class _TireChangePageState extends State<TireChangePage> {
  // مفتاح للتحكم في الـ Scaffold / Drawer
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String selectedPart = 'truck';
  Key pageKey = UniqueKey(); // ← لإعادة بناء الفورم بالكامل عند resetForm

  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController vehicleSearchController = TextEditingController();
  final TextEditingController driverSearchController = TextEditingController();
  final TextEditingController odometerController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final locationTruckController = TextEditingController();
  final locationTrailer1Controller = TextEditingController();
  final locationTrailer2Controller = TextEditingController();
  final TextEditingController truckPlateController = TextEditingController();
  final TextEditingController trailer1PlateController = TextEditingController();
  final TextEditingController trailer2PlateController = TextEditingController();

  // Tire + Serial لكل جزء
  final tireTruckController = TextEditingController();
  final serialTruckController = TextEditingController();

  final tireTrailer1Controller = TextEditingController();
  final serialTrailer1Controller = TextEditingController();

  final tireTrailer2Controller = TextEditingController();
  final serialTrailer2Controller = TextEditingController();

  // selected objects
  Map<String, dynamic>? selectedVehicle;
  Map<String, dynamic>? selectedDriver;
  Map<String, dynamic>? selectedTireTruck;
  Map<String, dynamic>? selectedTireTrailer1;
  Map<String, dynamic>? selectedTireTrailer2;

  // checkboxes
  bool useTruck = true;
  bool useTrailer1 = false;
  bool useTrailer2 = false;

  // smart locations stored per part
  Map<String, List<String>> savedLocations = {
    'truck': [],
    'trailer1': [],
    'trailer2': [],
  };

  // المواقع المختارة لكل جزء
  Map<String, List<String>> selectedLocations = {
    'truck': [],
    'trailer1': [],
    'trailer2': [],
  };

  // تخزين الإطار والرقم التسلسلي لكل جزء/موقع
  Map<String, Map<String, dynamic>> selectedTires = {
    "truck": {},
    "trailer1": {},
    "trailer2": {}
  };

  // today's date from client (we'll show server date on save)
  String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
  Key vehicleFieldKey = UniqueKey();
  Key driverFieldKey = UniqueKey();
  Key tireFieldKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    // loadSavedLocations();  // لو حتستخدم localStorage
  }

  // جلب الأماكن من السيرفر حسب الجزء
  Future<List<String>> fetchLocationsFromServer(String part, String query) async {
    final res = await http.get(
      Uri.parse('$API_BASE/locations?part=$part&q=${Uri.encodeComponent(query)}'),
    );
    if (res.statusCode == 200) {
      final List list = jsonDecode(res.body);
      return List<String>.from(list.map((e) => e['location_name']));
    }
    return [];
  }

  // حفظ مكان جديد في السيرفر
  Future<void> saveLocationToServer(String part, String location) async {
    if (location.trim().isEmpty) return;
    final res = await http.post(
      Uri.parse('$API_BASE/locations'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'part': part, 'location_name': location}),
    );
    if (res.statusCode != 200) {
      print('Error saving location: ${res.body}');
    }
  }

  Future<List<Map<String, dynamic>>> searchVehicles(String q) async {
    final res = await http.get(
      Uri.parse('$API_BASE/vehicles/search?q=${Uri.encodeComponent(q)}'),
    );
    if (res.statusCode == 200) {
      final List list = jsonDecode(res.body);
      return List<Map<String, dynamic>>.from(list);
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> searchDrivers(String q) async {
    final res = await http.get(
      Uri.parse('$API_BASE/drivers/search?q=${Uri.encodeComponent(q)}'),
    );
    if (res.statusCode == 200) {
      final List list = jsonDecode(res.body);
      return List<Map<String, dynamic>>.from(list);
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> searchTires(String q) async {
    final res = await http.get(
      Uri.parse('$API_BASE/tires/search?q=${Uri.encodeComponent(q)}'),
    );
    if (res.statusCode == 200) {
      final List list = jsonDecode(res.body);
      return List<Map<String, dynamic>>.from(list);
    }
    return [];
  }

  void resetForm() {
    // --- 1: مسح جميع المتحكمات النصية ---
    vehicleSearchController.clear();
    driverSearchController.clear();
    odometerController.clear();
    locationController.clear();
    truckPlateController.clear();
    trailer1PlateController.clear();
    trailer2PlateController.clear();

    // --- 2: إعادة تعيين المتغيرات المختارة ---
    selectedVehicle = null;
    selectedDriver = null;

    // --- 3: مسح بيانات الإطارات والمواقع المختارة + التخلص من الكنترولرز ---
    selectedTires.forEach((part, locationsMap) {
      locationsMap.forEach((location, tireData) {
        tireData['controller']?.dispose();
        tireData['serialController']?.dispose();
      });
    });

    selectedTires = {
      "truck": {},
      "trailer1": {},
      "trailer2": {}
    };
    selectedLocations = {
      'truck': [],
      'trailer1': [],
      'trailer2': [],
    };

    // --- 4: إعادة تعيين مربعات الاختيار ---
    useTruck = true;
    useTrailer1 = false;
    useTrailer2 = false;

    // --- 5: إعادة بناء الواجهة باستخدام مفتاح جديد ---
    setState(() {
      pageKey = UniqueKey();
    });
  }

  Future<void> submitChange() async {
    if (!_formKey.currentState!.validate()) return;

    final truckPlate = useTruck ? (selectedVehicle?['truck_plate'] ?? '') : '';
    String trailerPlate = '';
    if (useTrailer1 && selectedVehicle != null) {
      trailerPlate = selectedVehicle!['trailer1_plate'] ?? '';
    }
    if (useTrailer2 && selectedVehicle != null) {
      final p2 = selectedVehicle!['trailer2_plate'] ?? '';
      if (p2.isNotEmpty) {
        trailerPlate = trailerPlate.isEmpty ? p2 : '$trailerPlate,$p2';
      }
    }

    final body = {
      'truck_plate': truckPlate,
      'trailer_plate': trailerPlate,
      'driver_id': selectedDriver?['id'],
      'current_odometer':
      int.tryParse(odometerController.text.replaceAll(',', '')) ?? 0,
      'action': 'تركيب',
      'notes': '',
      'tires': {
        'truck': {
          for (var e in selectedTires['truck']!.entries)
            e.key: e.value['tire'] != null ? e.value['tire']['id'] : null
        },
        'trailer1': {
          for (var e in selectedTires['trailer1']!.entries)
            e.key: e.value['tire'] != null ? e.value['tire']['id'] : null
        },
        'trailer2': {
          for (var e in selectedTires['trailer2']!.entries)
            e.key: e.value['tire'] != null ? e.value['tire']['id'] : null
        },
      },
      'serials': {
        'truck': {
          for (var e in selectedTires['truck']!.entries)
            e.key: e.value['serial'] ?? ''
        },
        'trailer1': {
          for (var e in selectedTires['trailer1']!.entries)
            e.key: e.value['serial'] ?? ''
        },
        'trailer2': {
          for (var e in selectedTires['trailer2']!.entries)
            e.key: e.value['serial'] ?? ''
        },
      },
      'locations': {
        'truck': {
          for (var loc in selectedLocations['truck']!) loc: loc
        },
        'trailer1': {
          for (var loc in selectedLocations['trailer1']!) loc: loc
        },
        'trailer2': {
          for (var loc in selectedLocations['trailer2']!) loc: loc
        },
      },
    };

    final res = await http.post(
      Uri.parse('$API_BASE/tire-change'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      if (data['success'] == true) {
        // حفظ الأماكن في السيرفر
        await saveLocationToServer('truck', locationTruckController.text);
        await saveLocationToServer('trailer1', locationTrailer1Controller.text);
        await saveLocationToServer('trailer2', locationTrailer2Controller.text);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حفظ التغيير بنجاح')),
        );

        resetForm();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: ${res.body}')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ من السيرفر: ${res.statusCode}')),
      );
    }
  }

  Widget multiSelectLocation(String part) {
    final options = savedLocations[part] ?? [];
    final selected = selectedLocations[part]!;

    // نجهز المكان للتخزين لكل موقع
    selectedTires[part] ??= {};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("مكان الإطارات - $part"),
        const SizedBox(height: 8),

        // عرض المواقع المختارة
        Wrap(
          spacing: 8,
          children: selected.map((loc) {
            return Chip(
              label: Text(loc),
              deleteIcon: const Icon(Icons.close, size: 18),
              onDeleted: () {
                setState(() {
                  selected.remove(loc);
                  selectedTires[part]!.remove(loc);
                });
              },
            );
          }).toList(),
        ),

        const SizedBox(height: 8),

        // إدخال موقع جديد + اقتراحات
        TypeAheadFormField<String>(
          textFieldConfiguration: TextFieldConfiguration(
            controller: locationController,
            decoration: const InputDecoration(
              labelText: "أضف موقع جديد",
              border: OutlineInputBorder(),
            ),
            onSubmitted: (v) async {
              final value = v.trim();
              if (value.isEmpty) return;

              if (!selected.contains(value)) {
                setState(() {
                  selected.add(value);
                  selectedTires[part]![value] = {
                    "tire": null,
                    "serial": "",
                    "controller": TextEditingController(),
                    "serialController": TextEditingController(),
                    "key": UniqueKey(),
                  };
                });

                // حفظ الموقع في السيرفر
                await saveLocationToServer(part, value);
              }

              locationController.clear();
            },
          ),
          suggestionsCallback: (pattern) async {
            return await fetchLocationsFromServer(part, pattern);
          },
          itemBuilder: (context, suggestion) =>
              ListTile(title: Text(suggestion)),
          onSuggestionSelected: (s) async {
            if (!selected.contains(s)) {
              setState(() {
                selected.add(s);
                selectedTires[part]![s] = {
                  "tire": null,
                  "serial": "",
                  "controller": TextEditingController(),
                  "serialController": TextEditingController(),
                  "key": UniqueKey(),
                };
              });
            }
          },
        ),

        const SizedBox(height: 20),

        // لكل موقع: إطار + Serial
        ...selected.map((loc) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("الإطار في: $loc"),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TypeAheadFormField<Map<String, dynamic>>(
                      key: selectedTires[part]![loc]!['key'],
                      textFieldConfiguration: TextFieldConfiguration(
                        controller: selectedTires[part]![loc]!['controller'],
                        decoration: const InputDecoration(
                          labelText: "اختار الإطار",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      suggestionsCallback: searchTires,
                      itemBuilder: (context, suggestion) =>
                          ListTile(title: Text(suggestion['type_name'])),
                      onSuggestionSelected: (s) {
                        setState(() {
                          selectedTires[part]![loc]!["tire"] = s;
                          selectedTires[part]![loc]!['controller']!.text =
                          s['type_name'];
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller:
                      selectedTires[part]![loc]!['serialController'],
                      decoration: const InputDecoration(
                        labelText: "الرقم التسلسلي (Serial)",
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) {
                        selectedTires[part]![loc]!["serial"] = v;
                      },
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'الرجاء إدخال Serial';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          );
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final spacing = 14.0;
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: const Text('تبديل الإطارات'),
        leading: IconButton(
          icon: const Icon(Icons.menu, size: 28),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
      ),
      drawer: Drawer(
        child: Directionality(
          textDirection: ui.TextDirection.rtl,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: Theme.of(context).primaryColor),
                child: Stack(
                  children: [
                    Positioned(
                      top: 0,
                      right: 0,
                      child: IconButton(
                        icon: Icon(Icons.close, color: Colors.white, size: 28),
                        onPressed: () {
                          Navigator.pop(context); // يغلق Drawer
                        },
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
              ListTile(
                leading: const Icon(Icons.list_alt),
                title: const Text("شاشة الأصناف"),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ItemsScreen()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.shopping_cart),
                title: const Text("شاشة المشتريات"),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => PurchasesScreen()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.swap_horiz),
                title: const Text("شاشة تبديل الإطارات"),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => TireChangePage()),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.receipt_long),
                title: Text("التقارير"),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ReportsPage()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text("الإعدادات"),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => SettingsPage()),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.logout),
                title: Text("تسجيل الخروج"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        key: pageKey, // لإعادة بناء الشجرة عند resetForm
        child: Padding(
          padding: const EdgeInsets.all(50), // البادينغ الحالي
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1500,
              ),
              child: Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color.fromARGB(255, 2, 82, 119)
                          .withOpacity(0.2),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Date (readonly)
                      Row(
                        children: [
                          Text('التاريخ: ',
                              style: TextStyle(
                                  fontSize: 16, color: Colors.grey[800])),
                          const SizedBox(width: 8),
                          Text(
                            today,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      SizedBox(height: spacing),

                      // Vehicle TypeAhead
                      TypeAheadFormField<Map<String, dynamic>>(
                        key: vehicleFieldKey,
                        textFieldConfiguration: TextFieldConfiguration(
                          controller: vehicleSearchController,
                          decoration: InputDecoration(
                            labelText:
                            'ابحث عن المركبة (رقم اللوحة أو الاسم)',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8)),
                            suffixIcon: const Icon(Icons.search),
                          ),
                        ),
                        suggestionsCallback: (pattern) async {
                          if (pattern.isEmpty) return [];
                          return await searchVehicles(pattern);
                        },
                        itemBuilder: (context, suggestion) {
                          return ListTile(
                            title:
                            Text('${suggestion['truck_plate'] ?? ''}'),
                            subtitle: Text('${suggestion['name'] ?? ''}'),
                          );
                        },
                        onSuggestionSelected: (suggestion) {
                          vehicleSearchController.text =
                          '${suggestion['name'] ?? suggestion['truck_plate']}';
                          setState(() {
                            selectedVehicle = suggestion;
                            truckPlateController.text =
                                selectedVehicle?['truck_plate'] ?? '';
                            trailer1PlateController.text =
                                selectedVehicle?['trailer1_plate'] ?? '';
                            trailer2PlateController.text =
                                selectedVehicle?['trailer2_plate'] ?? '';

                            if (suggestion['driver_id'] != null) {
                              selectedDriver = {
                                'id': suggestion['driver_id'],
                                'name': suggestion['driver_name'],
                                'driver_no': suggestion['driver_no']
                              };
                              driverSearchController.text =
                                  suggestion['driver_name'] ?? '';
                            }
                          });
                        },
                        noItemsFoundBuilder: (_) => const Padding(
                          padding: EdgeInsets.all(8),
                          child: Text('لا توجد مركبة'),
                        ),
                        validator: (v) => (selectedVehicle == null)
                            ? 'الرجاء اختيار مركبة'
                            : null,
                      ),

                      SizedBox(height: spacing),

                      // display trailer plates and truck plate read-only fields
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              decoration: InputDecoration(
                                labelText: 'رقم اللوحة (الشاحنة)',
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8)),
                              ),
                              readOnly: true,
                              controller: truckPlateController,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              decoration: InputDecoration(
                                labelText: 'ترلة 1',
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8)),
                              ),
                              readOnly: true,
                              controller: trailer1PlateController,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              decoration: InputDecoration(
                                labelText: 'ترلة 2',
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8)),
                              ),
                              readOnly: true,
                              controller: trailer2PlateController,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: spacing),

                      // Driver TypeAhead
                      TypeAheadFormField<Map<String, dynamic>>(
                        key: driverFieldKey,
                        textFieldConfiguration: TextFieldConfiguration(
                          controller: driverSearchController,
                          decoration: InputDecoration(
                            labelText: 'ابحث عن اسم السائق أو رقم السائق',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8)),
                            suffixIcon: const Icon(Icons.search),
                          ),
                        ),
                        suggestionsCallback: (pattern) async {
                          if (pattern.isEmpty) return [];
                          return await searchDrivers(pattern);
                        },
                        itemBuilder: (context, suggestion) {
                          return ListTile(
                            title: Text('${suggestion['name'] ?? ''}'),
                            subtitle:
                            Text('رقم: ${suggestion['driver_no'] ?? ''}'),
                          );
                        },
                        onSuggestionSelected: (suggestion) {
                          driverSearchController.text =
                              suggestion['name'] ?? '';
                          setState(() {
                            selectedDriver = suggestion;
                            if (suggestion['vehicle_id'] != null &&
                                (selectedVehicle == null ||
                                    selectedVehicle?['id'] !=
                                        suggestion['vehicle_id'])) {
                              selectedVehicle = {
                                'id': suggestion['vehicle_id'],
                                'truck_plate': suggestion['truck_plate'],
                                'trailer1_plate':
                                suggestion['trailer1_plate'],
                                'trailer2_plate':
                                suggestion['trailer2_plate'],
                                'name': suggestion['truck_name'],
                              };
                              vehicleSearchController.text =
                                  suggestion['truck_name'] ??
                                      suggestion['truck_plate'];
                              odometerController.text =
                                  (selectedVehicle?['current_odometer'] ?? 0)
                                      .toString();
                            }
                          });
                        },
                        noItemsFoundBuilder: (_) => const Padding(
                          padding: EdgeInsets.all(8),
                          child: Text('لا يوجد سائق'),
                        ),
                        validator: (v) => (selectedDriver == null)
                            ? 'الرجاء اختيار سائق'
                            : null,
                      ),

                      SizedBox(height: spacing),

                      // Checkboxes: Truck / Trailer1 / Trailer2
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Checkbox(
                                value: useTruck,
                                onChanged: (v) {
                                  setState(() => useTruck = v ?? false);
                                },
                              ),
                              const Text("الشاحنة"),
                            ],
                          ),
                          if ((selectedVehicle?['trailer1_plate'] ?? '')
                              .toString()
                              .isNotEmpty)
                            Row(
                              children: [
                                Checkbox(
                                  value: useTrailer1,
                                  onChanged: (v) {
                                    setState(
                                            () => useTrailer1 = v ?? false);
                                  },
                                ),
                                Text(
                                  "الترلة 1 (${selectedVehicle!['trailer1_plate']})",
                                ),
                              ],
                            ),
                          if ((selectedVehicle?['trailer2_plate'] ?? '')
                              .toString()
                              .isNotEmpty)
                            Row(
                              children: [
                                Checkbox(
                                  value: useTrailer2,
                                  onChanged: (v) {
                                    setState(
                                            () => useTrailer2 = v ?? false);
                                  },
                                ),
                                Text(
                                  "الترلة 2 (${selectedVehicle!['trailer2_plate']})",
                                ),
                              ],
                            ),
                        ],
                      ),

                      SizedBox(height: spacing),

                      if (useTruck) multiSelectLocation('truck'),
                      if (useTrailer1) multiSelectLocation('trailer1'),
                      if (useTrailer2) multiSelectLocation('trailer2'),

                      SizedBox(height: spacing),

                      // Odometer
                      TextFormField(
                        controller: odometerController,
                        decoration: InputDecoration(
                          labelText: 'العَدّاد الحالي (km)',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'الرجاء إدخال العداد'
                            : null,
                      ),

                      SizedBox(height: spacing * 2),

                      // Save button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 140,
                            child: ElevatedButton(
                              onPressed: submitChange,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                Theme.of(context).primaryColor,
                                foregroundColor: Colors.white,
                                padding:
                                const EdgeInsets.symmetric(vertical: 14),
                                textStyle:
                                const TextStyle(fontSize: 16),
                              ),
                              child: const Text('حفظ'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          // زر إلغاء إن أحببت ترجع تفعّله وتربطه بـ resetForm
                          // SizedBox(
                          //   width: 140,
                          //   child: OutlinedButton(
                          //     onPressed: resetForm,
                          //     style: OutlinedButton.styleFrom(
                          //       foregroundColor:
                          //           Theme.of(context).primaryColor,
                          //       side: BorderSide(
                          //           color: Theme.of(context).primaryColor),
                          //       padding: const EdgeInsets.symmetric(
                          //           vertical: 14),
                          //       textStyle:
                          //           const TextStyle(fontSize: 16),
                          //     ),
                          //     child: const Text('إلغاء'),
                          //   ),
                          // ),
                        ],
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
