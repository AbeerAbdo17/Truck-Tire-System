import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:truck_tire/api.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter/foundation.dart' show kIsWeb, Uint8List;
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:intl/intl.dart';


import '../widgets/main_drawer.dart';

final currencyFormat = NumberFormat('#,##0.00', 'ar');
final numberFormat = NumberFormat('#,###', 'ar');

class ReportsPage extends StatefulWidget {
  @override
  _ReportsPageState createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // تعريف متغيرات الحالة للبيانات والتحميل
  List inventory = [];
  List trucks = [];
  List drivers = [];
  List tireChanges = [];
  bool loadingInv = true;
  bool loadingTruck = true;
  bool loadingDriver = true;
  bool loadingTireChange = true;

  // متغير لتخزين بيانات الشركة
  Map<String, dynamic>? _companyInfo;

  // متغيرات لحقول فلترة التاريخ
  DateTime? _startDate;
  DateTime? _endDate;
  final DateFormat _dateFormatter = DateFormat('yyyy-MM-dd');

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    loadAllReports();
  }

  // دالة مجمعة لتحميل كل التقارير عند البداية
  void loadAllReports() {
    loadCompanyInfo(); // جلب بيانات الشركة
    loadInventory();
    loadTrucks();
    loadDrivers();
    loadTireChanges();
  }

  // دالة جديدة لجلب بيانات الشركة
Future<void> loadCompanyInfo() async {
  try {
    final info = await Api.getCompanyInfo();
    setState(() {
      _companyInfo = info;
    });
  } catch (e) {
    print("Error loading company info: $e");
  }
}

  Future<void> loadInventory() async {
    inventory = await Api.getInventoryReport();
    if (mounted) setState(() => loadingInv = false);
  }

  Future<void> loadTrucks({DateTime? start, DateTime? end}) async {
    if (mounted) setState(() => loadingTruck = true);
    String? startDateStr = start != null ? _dateFormatter.format(start) : null;
    String? endDateStr = end != null ? _dateFormatter.format(end) : null;
    trucks = await Api.getTruckReport(startDate: startDateStr, endDate: endDateStr);
    if (mounted) setState(() => loadingTruck = false);
  }

  Future<void> loadDrivers() async {
    drivers = await Api.getDriverReport();
    if (mounted) setState(() => loadingDriver = false);
  }

// دالة loadTireChanges المصححة في _ReportsPageState
// دالة loadTireChanges المصححة في _ReportsPageState
  Future<void> loadTireChanges({DateTime? start, DateTime? end}) async {
    if (mounted) setState(() => loadingTireChange = true);
    String? startDateStr = start != null ? _dateFormatter.format(start) : null;
    String? endDateStr = end != null ? _dateFormatter.format(end) : null;

    try {
      tireChanges = await Api.getTireChangeReport(startDate: startDateStr, endDate: endDateStr);
    } catch (e) {
      // معالجة الاستثناء، تسجيل الخطأ، وتعيين القائمة إلى فارغة
      print("Failed to load tire change report: $e");
      tireChanges = [];
    } finally {
      if (mounted) setState(() => loadingTireChange = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MainDrawer(),

      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {
              final scaffold = Scaffold.of(context);
              if (scaffold.isDrawerOpen) {
                Navigator.of(context).pop();
              } else {
                scaffold.openDrawer();
              }
            },
          ),
        ),
        title: Text("شاشة التقارير", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: const Color.fromARGB(255, 150, 210, 250),
          tabs: const [
            Tab(child: Text("تقرير الجرد", style: TextStyle(fontSize: 18))),
            Tab(child: Text("تقرير الشاحنة", style: TextStyle(fontSize: 18))),
            Tab(child: Text("تقرير تغيير الاطارات", style: TextStyle(fontSize: 18))),
            Tab(child: Text("تقرير السائق", style: TextStyle(fontSize: 18))),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          buildReportContainer(buildInventoryReport()),
          buildReportContainer(buildTruckReport()),
          // تم تصحيح هذا السطر لاستدعاء دالة تقرير تغيير الإطارات
          buildReportContainer(buildTireChangeReport()),
          buildReportContainer(buildDriverReport()),
        ],
      ),
    );
  }


// === داخل buildTireChangeReport() ===

Widget buildTireChangeReport() {
  if (loadingTireChange) return Center(child: CircularProgressIndicator());

  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text("تقرير تغيير الإطارات",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      SizedBox(height: 20),

      // ----------------- فلترة التاريخ -----------------
      Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _startDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) setState(() => _startDate = date);
              },
              child: Text(
                  _startDate == null ? 'تاريخ البدء' : _dateFormatter.format(_startDate!)),
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: ElevatedButton(
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _endDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) setState(() => _endDate = date);
              },
              child: Text(
                  _endDate == null ? 'تاريخ الانتهاء' : _dateFormatter.format(_endDate!)),
            ),
          ),
          SizedBox(width: 10),
          ElevatedButton(
            onPressed: () {
              if (_startDate != null && _endDate != null) {
                loadTireChanges(start: _startDate, end: _endDate);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('الرجاء تحديد تاريخ البدء والانتهاء')),
                );
              }
            },
            child: Text('بحث'),
          ),
        ],
      ),

      SizedBox(height: 20),

      // ----------------- زر التصدير PDF -----------------
      ElevatedButton(
      onPressed: exportTireChangeToPdf,

        child: Text('تصدير إلى PDF', style: TextStyle(fontSize: 16)),
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),

      SizedBox(height: 20),

      // ----------------- جدول البيانات -----------------
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 24,
          columns: const [
            DataColumn(label: Text('تاريخ التغيير')),
            DataColumn(label: Text('السائق')),
            DataColumn(label: Text('لوحة الشاحنة')),
            DataColumn(label: Text('لوحة المقطورة')),
            DataColumn(label: Text('الإطار')),
            DataColumn(label: Text('الموقع')),
            DataColumn(label: Text('العداد الحالي')),
            DataColumn(label: Text('الرقم التسلسلي')),
            DataColumn(label: Text('الإجراء')),
          ],
          rows: tireChanges.map((item) {
            return DataRow(cells: [
              DataCell(Text(item['change_date'] ?? '-')),
              DataCell(Text(item['driver_name'] ?? '-')),
              DataCell(Text(item['truck_plate'] ?? '-')),
              DataCell(Text(item['trailer_plate'] ?? '-')),
              DataCell(Text(item['type_name'] ?? '-')),
              DataCell(Text(item['locations'] ?? '-')),
              DataCell(Text(numberFormat.format(item['current_odometer'] ?? 0))),
              DataCell(Text(item['serial_no'] ?? '-')),
              DataCell(Text(item['action'] ?? '-')),
            ]);
          }).toList(),
        ),
      ),
    ],
  );
}



  Widget buildReportContainer(Widget child) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(50),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1500),
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  // ================== واجهات بناء التقارير ==================

  Widget buildInventoryReport() {
    if (loadingInv) return Center(child: CircularProgressIndicator());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text("تقرير جرد الإطارات", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        SizedBox(height: 20),
        ElevatedButton(
          onPressed: exportInventoryToPdf,
          child: Text('تصدير إلى PDF', style: TextStyle(fontSize: 16)),
          style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
        ),
        SizedBox(height: 20),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 24,
            decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
            columns: const [
              DataColumn(label: Text('الصنف', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('كمية المشتريات', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('كمية المبيعات', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الكمية الحالية', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('سعر الحبة', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('إجمالي السعر', style: TextStyle(fontWeight: FontWeight.bold))),
            ],
            rows: inventory.map((item) {
              return DataRow(cells: [
                DataCell(Text(item['item_name'] ?? '-')),
                DataCell(Text(numberFormat.format(int.tryParse(item['total_purchases'].toString()) ?? 0))),
                DataCell(Text(numberFormat.format(int.tryParse(item['total_sales'].toString()) ?? 0))),
                DataCell(Text(numberFormat.format(int.tryParse(item['current_quantity'].toString()) ?? 0))),
                DataCell(Text(currencyFormat.format(double.tryParse(item['price'].toString()) ?? 0.0))),
                DataCell(Text(currencyFormat.format(double.tryParse(item['total_value'].toString()) ?? 0.0))),
              ]);
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget buildTruckReport() {
    if (loadingTruck) return Center(child: CircularProgressIndicator());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text("تقرير الشاحنات", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () async {
                  final date = await showDatePicker(context: context, initialDate: _startDate ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime.now());
                  if (date != null) setState(() => _startDate = date);
                },
                child: Text(_startDate == null ? 'تاريخ البدء' : _dateFormatter.format(_startDate!)),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: () async {
                  final date = await showDatePicker(context: context, initialDate: _endDate ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime.now());
                  if (date != null) setState(() => _endDate = date);
                },
                child: Text(_endDate == null ? 'تاريخ الانتهاء' : _dateFormatter.format(_endDate!)),
              ),
            ),
            SizedBox(width: 10),
            ElevatedButton(
              onPressed: () {
                if (_startDate != null && _endDate != null) {
                  loadTrucks(start: _startDate, end: _endDate);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('الرجاء تحديد تاريخ البدء والانتهاء')));
                }
              },
              child: Text('بحث'),
            ),
          ],
        ),
        SizedBox(height: 20),
        ElevatedButton(
          onPressed: exportTruckToPdf,
          child: Text('تصدير إلى PDF', style: TextStyle(fontSize: 16)),
        ),
        SizedBox(height: 20),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 24,
            columns: const [
              DataColumn(label: Text('لوحة الشاحنة')),
              DataColumn(label: Text('اسم الشاحنة')),
              DataColumn(label: Text('السائق')),
              DataColumn(label: Text('عدد مرات التغيير')),
              DataColumn(label: Text('المواقع')),
              DataColumn(label: Text('الأرقام التسلسلية')),
            ],
            rows: trucks.map((t) {
              return DataRow(cells: [
                DataCell(Text(t['truck_plate'] ?? '-')),
                DataCell(Text(t['truck_name'] ?? '-')),
                DataCell(Text(t['driver_name'] ?? '-')),
                DataCell(Text(t['total_changes'].toString())),
                DataCell(Text(t['all_locations'] ?? '-')),
                DataCell(Text(t['all_serials'] ?? '-')),
              ]);
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget buildTireReport() {
    if (loadingTireChange) return Center(child: CircularProgressIndicator());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text("تقرير تغيير الإطارات", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () async {
                  final date = await showDatePicker(context: context, initialDate: _startDate ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime.now());
                  if (date != null) setState(() => _startDate = date);
                },
                child: Text(_startDate == null ? 'تاريخ البدء' : _dateFormatter.format(_startDate!)),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: () async {
                  final date = await showDatePicker(context: context, initialDate: _endDate ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime.now());
                  if (date != null) setState(() => _endDate = date);
                },
                child: Text(_endDate == null ? 'تاريخ الانتهاء' : _dateFormatter.format(_endDate!)),
              ),
            ),
            SizedBox(width: 10),
            ElevatedButton(
              onPressed: () {
                if (_startDate != null && _endDate != null) {
                  loadTireChanges(start: _startDate, end: _endDate);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('الرجاء تحديد تاريخ البدء والانتهاء')));
                }
              },
              child: Text('بحث'),
            ),
          ],
        ),
        SizedBox(height: 20),
        ElevatedButton(
          onPressed: exportTireChangeToPdf,
          child: Text("تصدير PDF"),
        ),
        SizedBox(height: 20),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 24,
            columns: const [
              DataColumn(label: Text("لوحة الشاحنة")),
              DataColumn(label: Text("اسم الشاحنة")),
              DataColumn(label: Text("السائق")),
              DataColumn(label: Text("رقم الإطار التسلسلي")),
              DataColumn(label: Text("موقع التركيب")),
              DataColumn(label: Text("نوع العملية")),
              DataColumn(label: Text("العداد")),
              DataColumn(label: Text("التاريخ")),
            ],
            rows: tireChanges.map((tc) {
              return DataRow(
                cells: [
                  DataCell(Text(tc['truck_plate'] ?? '-')),
                  DataCell(Text(tc['truck_name'] ?? '-')),
                  DataCell(Text(tc['driver_name'] ?? '-')),
                  DataCell(Text(tc['serial_no'] ?? '-')),
                  DataCell(Text(tc['locations'] ?? '-')),
                  DataCell(Text(tc['action'] ?? '-')),
                  DataCell(Text(tc['odometer']?.toString() ?? '-')),
                  DataCell(Text(tc['date'] ?? '-')),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget buildDriverReport() {
    if (loadingDriver) return Center(child: CircularProgressIndicator());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text("تقرير السائقين", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        SizedBox(height: 20),
        ElevatedButton(
          onPressed: exportDriverToPdf,
          child: Text('تصدير إلى PDF', style: TextStyle(fontSize: 16)),
          style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
        ),
        SizedBox(height: 20),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 24,
            decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
            columns: const [
              DataColumn(label: Text('اسم السائق', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('رقم السائق', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('الشاحنات التي عمل عليها', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('إجمالي التغييرات', style: TextStyle(fontWeight: FontWeight.bold))),
            ],
            rows: drivers.map((d) {
              return DataRow(cells: [
                DataCell(Text(d['driver_name'] ?? '-')),
                DataCell(Text(d['driver_no'] ?? '-')),
                DataCell(Text(d['changed_trucks'] ?? 'لا يوجد')),
                DataCell(Text(numberFormat.format(int.tryParse(d['total_tire_changes'].toString()) ?? 0))),
              ]);
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ====================== دوال الـ PDF ======================

  pw.Widget _buildPdfHeader(pw.Context context, pw.Font font, pw.Font fontBold) {
    final companyName = _companyInfo?['name'] ?? 'kian software solution';
    final companyLocation = _companyInfo?['location'] ?? 'PortSudan, RedSea, Sudan';

    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 10),
      decoration: pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Truck Tire Reports', style: pw.TextStyle(font: fontBold, fontSize: 28, color: PdfColors.blue)),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(companyName, style: pw.TextStyle(font: fontBold, fontSize: 14, color: PdfColors.blue)),
              pw.Text(companyLocation, style: pw.TextStyle(font: font, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget _buildPdfFooter(pw.Context context, pw.Font font) {
    final currentDate = DateFormat('dd MMMM yyyy', 'ar').format(DateTime.now());
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      margin: const pw.EdgeInsets.only(top: 10),
      child: pw.Text(
        'تاريخ الإنشاء: $currentDate | صفحة ${context.pageNumber} من ${context.pagesCount}',
        style: pw.TextStyle(font: font, fontSize: 12, color: PdfColors.grey600),
      ),
    );
  }

  Future<void> exportInventoryToPdf() async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.amiriRegular();
    final fontBold = await PdfGoogleFonts.amiriBold();

    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      textDirection: pw.TextDirection.rtl,
      header: (context) => _buildPdfHeader(context, font, fontBold),
      footer: (context) => _buildPdfFooter(context, font),
      build: (pw.Context context) {
        return [
          pw.Text('تقرير جرد الإطارات', style: pw.TextStyle(font: fontBold, fontSize: 24)),
          pw.SizedBox(height: 20),
          pw.Table.fromTextArray(
            headers: ['الصنف', 'المشتريات', 'المبيعات', 'الحالية', 'السعر', 'الإجمالي'],
            data: inventory.map((item) {
              return [
                item['item_name'] ?? '-',
                numberFormat.format(int.tryParse(item['total_purchases'].toString()) ?? 0),
                numberFormat.format(int.tryParse(item['total_sales'].toString()) ?? 0),
                numberFormat.format(int.tryParse(item['current_quantity'].toString()) ?? 0),
                currencyFormat.format(double.tryParse(item['price'].toString()) ?? 0.0),
                currencyFormat.format(double.tryParse(item['total_value'].toString()) ?? 0.0),
              ];
            }).toList(),
            border: null,
            headerStyle: pw.TextStyle(font: fontBold, color: PdfColors.black, fontSize: 11),
            headerDecoration: pw.BoxDecoration(color: PdfColors.blueGrey50),
            cellHeight: 30,
            cellStyle: pw.TextStyle(font: font, fontSize: 10),
            rowDecoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300))),
            cellAlignments: {
              0: pw.Alignment.centerRight, 1: pw.Alignment.center, 2: pw.Alignment.center,
              3: pw.Alignment.center, 4: pw.Alignment.centerRight, 5: pw.Alignment.centerRight,
            },
          ),
        ];
      },
    ));
    final bytes = await pdf.save();
    await _savePdf(bytes, 'تقرير_جرد_الإطارات.pdf');
  }

  Future<void> exportTruckToPdf() async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.amiriRegular();
    final fontBold = await PdfGoogleFonts.amiriBold();

    String dateRangeText = 'لكل التواريخ';
    if (_startDate != null && _endDate != null) {
      dateRangeText = 'من: ${_dateFormatter.format(_startDate!)}  إلى: ${_dateFormatter.format(_endDate!)}';
    }

    List<List> processedData = trucks.map((t) {
      String wrapText(String? text, int lineLength) {
        if (text == null || text.isEmpty) return '-';
        text = text.replaceAll(' | ', ', ');
        StringBuffer buffer = StringBuffer();
        for (int i = 0; i < text.length; i += lineLength) {
          int end = (i + lineLength < text.length) ? i + lineLength : text.length;
          buffer.write(text.substring(i, end));
          if (end < text.length) buffer.write('\n');
        }
        return buffer.toString();
      }
      return [
        t['truck_plate'] ?? '-',
        t['truck_name'] ?? '-',
        t['driver_name'] ?? '-',
        t['total_changes'].toString(),
        wrapText(t['all_locations'], 20),
        wrapText(t['all_serials'], 20),
      ];
    }).toList();

    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      textDirection: pw.TextDirection.rtl,
      header: (context) => _buildPdfHeader(context, font, fontBold),
      footer: (context) => _buildPdfFooter(context, font),
      build: (pw.Context context) {
        return [
          pw.Text('تقرير الشاحنات', style: pw.TextStyle(font: fontBold, fontSize: 24)),
          pw.SizedBox(height: 15),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            child: pw.Text('نطاق التقرير: $dateRangeText', style: pw.TextStyle(font: fontBold, fontSize: 14)),
          ),
          pw.SizedBox(height: 20),
          pw.Table.fromTextArray(
            headers: ['لوحة الشاحنة', 'اسم الشاحنة', 'السائق', 'التغييرات', 'المواقع', 'الأرقام التسلسلية'],
            data: processedData,
            border: null,
            headerStyle: pw.TextStyle(font: fontBold, color: PdfColors.black, fontSize: 10),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey50),
            cellHeight: 30,
            cellStyle: pw.TextStyle(font: font, fontSize: 9),
            rowDecoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300))),
            columnWidths: {
              0: const pw.FlexColumnWidth(1.2), 1: const pw.FlexColumnWidth(1.2), 2: const pw.FlexColumnWidth(1.2),
              3: const pw.FlexColumnWidth(0.8), 4: const pw.FlexColumnWidth(1.8), 5: const pw.FlexColumnWidth(1.8),
            },
            cellAlignments: {
              0: pw.Alignment.centerRight, 1: pw.Alignment.centerRight, 2: pw.Alignment.centerRight,
              3: pw.Alignment.center, 4: pw.Alignment.centerRight, 5: pw.Alignment.centerRight,
            },
          ),
        ];
      },
    ));
    final bytes = await pdf.save();
    await _savePdf(bytes, 'تقرير_الشاحنات.pdf');
  }

  Future<void> exportTireChangeToPdf() async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.amiriRegular();
    final fontBold = await PdfGoogleFonts.amiriBold();

    String dateRangeText = 'لكل التواريخ';
    if (_startDate != null && _endDate != null) {
      dateRangeText = 'من: ${_dateFormatter.format(_startDate!)}  إلى: ${_dateFormatter.format(_endDate!)}';
    }

    final processedData = tireChanges.map((tc) {
      return [
        tc['date'] ?? '-',
        tc['driver_name'] ?? '-',
        tc['truck_plate'] ?? '-',
        tc['trailer_plate'] ?? '-',
        tc['type_name'] ?? '-',
        tc['locations'] ?? '-',
        numberFormat.format(tc['odometer'] ?? 0),
        tc['serial_no'] ?? '-',
        tc['action'] ?? '-',
      ];
    }).toList();

    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape, // استخدام وضع أفقي لاستيعاب الأعمدة
      textDirection: pw.TextDirection.rtl,
      header: (context) => _buildPdfHeader(context, font, fontBold),
      footer: (context) => _buildPdfFooter(context, font),
      build: (pw.Context context) {
        return [
          pw.Text('تقرير تغيير الإطارات', style: pw.TextStyle(font: fontBold, fontSize: 24)),
          pw.SizedBox(height: 15),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            child: pw.Text('نطاق التقرير: $dateRangeText', style: pw.TextStyle(font: fontBold, fontSize: 14)),
          ),
          pw.SizedBox(height: 20),
          pw.Table.fromTextArray(
            headers: ['تاريخ التغيير', 'السائق', 'لوحة الشاحنة', 'لوحة المقطورة', 'الإطار', 'الموقع', 'العداد الحالي', 'الرقم التسلسلي', 'الإجراء'],
            data: processedData,
            border: null,
            headerStyle: pw.TextStyle(font: fontBold, color: PdfColors.black, fontSize: 8),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey50),
            cellHeight: 30,
            cellStyle: pw.TextStyle(font: font, fontSize: 7),
            rowDecoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300))),
            columnWidths: {
              0: const pw.FlexColumnWidth(1.0), 1: const pw.FlexColumnWidth(1.2), 2: const pw.FlexColumnWidth(1.2),
              3: const pw.FlexColumnWidth(1.2), 4: const pw.FlexColumnWidth(1.5), 5: const pw.FlexColumnWidth(1.5),
              6: const pw.FlexColumnWidth(1.0), 7: const pw.FlexColumnWidth(1.5), 8: const pw.FlexColumnWidth(1.0),
            },
            cellAlignments: {
              0: pw.Alignment.center, 1: pw.Alignment.centerRight, 2: pw.Alignment.centerRight,
              3: pw.Alignment.centerRight, 4: pw.Alignment.centerRight, 5: pw.Alignment.centerRight,
              6: pw.Alignment.center, 7: pw.Alignment.centerRight, 8: pw.Alignment.centerRight,
            },
          ),
        ];
      },
    ));
    final bytes = await pdf.save();
    await _savePdf(bytes, 'تقرير_تغيير_الإطارات.pdf');
  }

  Future<void> exportDriverToPdf() async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.amiriRegular();
    final fontBold = await PdfGoogleFonts.amiriBold();

    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      textDirection: pw.TextDirection.rtl,
      header: (context) => _buildPdfHeader(context, font, fontBold),
      footer: (context) => _buildPdfFooter(context, font),
      build: (pw.Context context) {
        return [
          pw.Text('تقرير السائقين', style: pw.TextStyle(font: fontBold, fontSize: 24)),
          pw.SizedBox(height: 20),
          pw.Table.fromTextArray(
            headers: ['اسم السائق', 'رقم السائق', 'الشاحنات التي عمل عليها', 'إجمالي التغييرات'],
            data: drivers.map((d) {
              return [
                d['driver_name'] ?? '-',
                d['driver_no'] ?? '-',
                d['changed_trucks'] ?? 'لا يوجد',
                (d['total_tire_changes'] ?? 0).toString(),
              ];
            }).toList(),
            border: null,
            headerStyle: pw.TextStyle(font: fontBold, color: PdfColors.black, fontSize: 11),
            headerDecoration: pw.BoxDecoration(color: PdfColors.blueGrey50),
            cellHeight: 30,
            cellStyle: pw.TextStyle(font: font, fontSize: 10),
            rowDecoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300))),
            cellAlignments: {
              0: pw.Alignment.centerRight, 1: pw.Alignment.centerRight,
              2: pw.Alignment.centerRight, 3: pw.Alignment.center,
            },
          ),
        ];
      },
    ));
    final bytes = await pdf.save();
    await _savePdf(bytes, 'تقرير_السائقين.pdf');
  }

  Future<void> _savePdf(Uint8List bytes, String filename) async {
    if (kIsWeb) {
      await Printing.layoutPdf(onLayout: (format) => bytes);
    } else {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$filename');
      await file.writeAsBytes(bytes);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('PDF تم حفظه في: ${file.path}')));
      }
    }
  }
}
