import 'dart:convert';
import 'package:http/http.dart' as http;

class Api {
  static const String baseUrl = 'http://localhost:3010'; // Changed to access host from Android emulator

  // ============== DRIVER ==============
  static Future<List<dynamic>> getDrivers() async {
    final response = await http.get(Uri.parse('$baseUrl/driver/list'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load drivers');
    }
  }

  static Future<void> addDriver(String number, String name) async {
    final response = await http.post(
      Uri.parse('$baseUrl/driver/add'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({"driver_no": number, "name": name}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to add driver');
    }
  }

  static Future<void> updateDriver(int id, String number, String name) async {
    final response = await http.post(
      Uri.parse('$baseUrl/driver/update'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({"id": id, "driver_no": number, "name": name}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update driver');
    }
  }

  static Future<void> deleteDriver(int id) async {
    final response = await http.post(
      Uri.parse('$baseUrl/driver/delete'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({"id": id}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete driver');
    }
  }

  // ============== TIRE_TYPE ==============
  static Future<List<dynamic>> getTireTypes() async {
    final response = await http.get(Uri.parse('$baseUrl/tire_type/list'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load tire types');
    }
  }

  // ============== TIRE ===============
  static Future<List<dynamic>> getTires() async {
    final response = await http.get(Uri.parse('$baseUrl/tire/list'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load tires');
    }
  }

  static Future<void> addTire(Map data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/tire/add'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(data),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to add tire');
    }
  }

  static Future<void> updateTire(Map data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/tire/update'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(data),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update tire');
    }
  }

  static Future<void> deleteTire(int id) async {
    final response = await http.post(
      Uri.parse('$baseUrl/tire/delete'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({'id': id}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete tire');
    }
  }

  // ============== PURCHASE ==============
  static Future<void> addPurchase(Map data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/purchase/add'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(data),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to add purchase');
    }
  }

  // ============== VEHICLE =============
  static Future<List<dynamic>> getTrucks() async {
    final response = await http.get(Uri.parse('$baseUrl/vehicle/list'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load trucks');
    }
  }

  static Future<void> addTruck(Map data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/vehicle/add'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(data),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to add truck');
    }
  }

  static Future<void> updateTruck(Map data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/vehicle/update'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(data),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update truck');
    }
  }

  static Future<void> deleteTruck(int id) async {
    final response = await http.post(
      Uri.parse('$baseUrl/vehicle/delete'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({'id': id}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete truck');
    }
  }

  // ============= REPORTS =============

  static Future<List<dynamic>> getInventoryReport() async {
    final res = await http.get(Uri.parse('$baseUrl/report/inventory'));
    return jsonDecode(res.body);
  }

  static Future<List> getTruckReportWithUrl(String url) async {
    final res = await http.get(Uri.parse(url));
    return jsonDecode(res.body);
  }


  // تعديل دالة جلب تقرير الشاحنات
  static Future<List<dynamic>> getTruckReport({String? startDate, String? endDate}) async {
    var uri = Uri.parse('$baseUrl/report/truck');
    if (startDate != null && endDate != null) {
      uri = uri.replace(queryParameters: {
        'startDate': startDate,
        'endDate': endDate,
      });
    }
    final res = await http.get(uri );
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception('Failed to load truck report');
    }
  }
  static Future<List<dynamic>> getTireReport() async {
    final res = await http.get(Uri.parse('$baseUrl/report/tire'));
    return jsonDecode(res.body);
  }
  static Future<List<dynamic>> getDriverReport() async {
    final res = await http.get(Uri.parse('$baseUrl/report/driver'));
    return jsonDecode(res.body);
  }

// دالة جديدة لجلب تقرير تغيير الإطارات (مُصحّحة)
  static Future<List<dynamic>> getTireChangeReport({String? startDate, String? endDate}) async {
    // تصحيح: تم تغيير المسار إلى المسار الصحيح في الخادم
    var uri = Uri.parse('$baseUrl/report/tire');
    if (startDate != null && endDate != null) {
      uri = uri.replace(queryParameters: {
        'startDate': startDate,
        'endDate': endDate,
      });
    }
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception('Failed to load tire change report');
    }
  }



  // ============== COMPANY ==============
// ============== COMPANY ==============
  static Future<Map<String, dynamic>> getCompanyInfo() async {
    // تم تغيير المسار من '$baseUrl/api/company' إلى '$baseUrl/company/info'
    final response = await http.get(Uri.parse('$baseUrl/company/info'  ));
    if (response.statusCode == 200) {
      // يجب أن يعيد الخادم كائن JSON واحد (Map) وليس قائمة (List)
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load company info');
    }
  }



}