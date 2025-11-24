import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:truck_tire/api.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';



import '../widgets/main_drawer.dart';

class PurchasesScreen extends StatefulWidget {
  const PurchasesScreen({super.key});

  @override
  State<PurchasesScreen> createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends State<PurchasesScreen> {
  // 🔥 مفتاح التحكم في Drawer
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  DateTime purchaseDate = DateTime.now();
  String notes = '';
  List<Map<String, dynamic>> lines = [];
  List<dynamic> tires = [];

  int? selectedTireId;
  TextEditingController quantityController = TextEditingController(text: '1');
  TextEditingController unitPriceController = TextEditingController();
  int? editingIndex;

  @override
  void initState() {
    super.initState();
    loadTires();
  }

  Future<void> loadTires() async {
    try {
      tires = await Api.getTires();
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('خطأ في تحميل الإطارات')));
    }
  }

  void addOrUpdateLine() {
    if (selectedTireId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('اختر الإطار')));
      return;
    }
    final quantity = int.tryParse(quantityController.text) ?? 0;
    final unitPrice =
        double.tryParse(unitPriceController.text.replaceAll(',', '')) ?? 0.0;

    if (quantity <= 0 || unitPrice <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('أدخل كمية وسعر صالحين')));
      return;
    }

    final selected = tires.firstWhere((t) => t['id'] == selectedTireId);
    final tireName =
        '${selected['type_name'] ?? ''} - ${selected['manufacturer'] ?? ''} - ${selected['size'] ?? ''}';
    final subtotal = quantity * unitPrice;

    if (editingIndex != null) {
      lines[editingIndex!] = {
        'tire_id': selectedTireId,
        'tire_name': tireName,
        'quantity': quantity,
        'unit_price': unitPrice,
        'subtotal': subtotal,
      };
      editingIndex = null;
    } else {
      lines.add({
        'tire_id': selectedTireId,
        'tire_name': tireName,
        'quantity': quantity,
        'unit_price': unitPrice,
        'subtotal': subtotal,
      });
    }

    selectedTireId = null;
    quantityController.text = '1';
    unitPriceController.clear();

    setState(() {});
  }

  void editLine(int index) {
    final line = lines[index];
    selectedTireId = line['tire_id'];
    quantityController.text = line['quantity'].toString();
    unitPriceController.text =
        NumberFormat('#,###.##').format(line['unit_price']);
    editingIndex = index;
    setState(() {});
  }

  void removeLine(int index) {
    lines.removeAt(index);
    setState(() {});
  }

  double getTotal() {
    double total = 0;
    for (var line in lines) {
      total += line['subtotal'];
    }
    return total;
  }

  Future<void> savePurchase() async {
    final formattedDate =
        '${purchaseDate.year}-${purchaseDate.month.toString().padLeft(2, '0')}-${purchaseDate.day.toString().padLeft(2, '0')}';

    final purchaseLines = lines.map((line) {
      return {
        'tire_id': line['tire_id'],
        'quantity': line['quantity'],
        'unit_price': line['unit_price'],
      };
    }).toList();

    final data = {
      'purchase_date': formattedDate,
      'notes': notes,
      'lines': purchaseLines,
    };

    try {
      await Api.addPurchase(data);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('تم حفظ الفاتورة')));

      setState(() {
        lines = [];
        notes = '';
        purchaseDate = DateTime.now();
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('خطأ في حفظ الفاتورة')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final numberFormat = NumberFormat('#,###');

    return Scaffold(
      key: _scaffoldKey,

      // ------------------------ AppBar مع زر القائمة ------------------------
      appBar: AppBar(
        title: Text("شاشة المشتريات"),
        leading: IconButton(
          icon: Icon(Icons.menu, size: 28),
          onPressed: () => _scaffoldKey.currentState!.openDrawer(),
        ),
      ),

      // --------------------------- الـ Drawer -------------------------------
      drawer: MainDrawer(),
      // ---------------------------------------------------------------------

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(50),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 1500),
              child: Container(
                padding: EdgeInsets.all(16),
                margin: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color:
                      Color.fromARGB(255, 2, 82, 119).withOpacity(0.2),
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),

                // ----------------------- محتوى الشاشة كما هو -----------------------
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // تاريخ الشراء
                    ListTile(
                      title: Text("تاريخ الشراء"),
                      subtitle:
                      Text(purchaseDate.toString().split(' ')[0]),
                      trailing: Icon(Icons.calendar_today),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: purchaseDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (date != null) {
                          setState(() {
                            purchaseDate = date;
                          });
                        }
                      },
                    ),
                    SizedBox(height: 12),

                    // إضافة صنف جديد
                    Text("إضافة صنف جديد:",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 12),

                    // اختيار الإطار
                    DropdownButton<dynamic>(
                      isExpanded: true,
                      value: selectedTireId,
                      hint: Text("اختر الإطار"),
                      items: tires.map((tire) {
                        return DropdownMenuItem(
                          value: tire['id'],
                          child: Text(
                              '${tire['type_name']} - ${tire['manufacturer']} - ${tire['size']}'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedTireId = value;
                          if (value != null) {
                            final selected = tires
                                .firstWhere((t) => t['id'] == value);
                            final price =
                                double.tryParse(selected['price'].toString()) ??
                                    0.0;
                            unitPriceController.text =
                                NumberFormat('#,###.##').format(price);
                          }
                        });
                      },
                    ),

                    SizedBox(height: 12),

                    // الكمية
                    TextField(
                      controller: quantityController,
                      decoration: InputDecoration(labelText: "الكمية"),
                      keyboardType: TextInputType.number,
                    ),
                    SizedBox(height: 12),

                    // سعر الوحدة
                    TextField(
                      controller: unitPriceController,
                      decoration: InputDecoration(labelText: "سعر الوحدة"),
                      keyboardType:
                      TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [ThousandsSeparatorInputFormatter()],
                    ),
                    SizedBox(height: 16),

                    // ملاحظات
                    TextField(
                      decoration: InputDecoration(labelText: "ملاحظات"),
                      onChanged: (value) => notes = value,
                    ),
                    SizedBox(height: 20),

                    // زر إضافة / تحديث
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SizedBox(
                        width: 150,
                        child: ElevatedButton.icon(
                          onPressed: addOrUpdateLine,
                          icon: Icon(Icons.add),
                          label: Text(editingIndex == null
                              ? "إضافة إطار"
                              : "تحديث إطار"),
                        ),
                      ),
                    ),

                    SizedBox(height: 24),

                    // جدول الخطوط
                    if (lines.isNotEmpty)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('الإطار')),
                            DataColumn(label: Text('الكمية')),
                            DataColumn(label: Text('سعر الوحدة')),
                            DataColumn(label: Text('المجموع الفرعي')),
                            DataColumn(label: Text('تعديل')),
                            DataColumn(label: Text('حذف')),
                          ],
                          rows: lines.asMap().entries.map((entry) {
                            int index = entry.key;
                            var line = entry.value;
                            return DataRow(
                              cells: [
                                DataCell(Text(line['tire_name'])),
                                DataCell(Text(line['quantity'].toString())),
                                DataCell(Text(NumberFormat('#,###.##')
                                    .format(line['unit_price']))),
                                DataCell(Text(NumberFormat('#,###.##')
                                    .format(line['subtotal']))),
                                DataCell(IconButton(
                                  icon: Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => editLine(index),
                                )),
                                DataCell(IconButton(
                                  icon: Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => removeLine(index),
                                )),
                              ],
                            );
                          }).toList(),
                        ),
                      ),

                    SizedBox(height: 20),

                    // المجموع
                    Text(
                      "المجموع الكلي: ${NumberFormat('#,###.##').format(getTotal())}",
                      style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 20),

                    // زر حفظ الفاتورة
                    if (lines.isNotEmpty)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 140,
                            child: ElevatedButton(
                              onPressed: savePurchase,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                Theme.of(context).primaryColor,
                                foregroundColor: Colors.white,
                                padding:
                                EdgeInsets.symmetric(vertical: 14),
                              ),
                              child: Text("حفظ الفاتورة"),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                // ---------------------------------------------------------------
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) return newValue;

    String cleaned = newValue.text.replaceAll(RegExp(r'[^0-9.]'), '');
    List<String> parts = cleaned.split('.');
    String integerPart = parts[0];
    String decimalPart = parts.length > 1 ? parts[1] : '';

    final formatter = NumberFormat('#,###');
    String formattedInteger =
    formatter.format(int.tryParse(integerPart) ?? 0);

    String formatted = formattedInteger;
    if (decimalPart.isNotEmpty) formatted += '.$decimalPart';

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
