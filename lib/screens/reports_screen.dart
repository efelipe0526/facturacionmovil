import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import '../models.dart';
import '../utils/storage_utils.dart';

class ReportsScreen extends StatefulWidget {
  @override
  _ReportsScreenState createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  List<Invoice> invoices = [];
  List<PaymentMethod> paymentMethods = [];
  String period = 'Día';
  DateTime? selectedDate;
  int? selectedMonth;
  int? selectedYear;
  String paymentFilter = 'Total';
  double total = 0.0;
  double cashTotal = 0.0;
  double bankTotal = 0.0;
  int _page = 0;
  final int _itemsPerPage = 5;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    String? invoicesData = prefs.getString('invoices');
    String? paymentMethodsData = prefs.getString('payment_methods');
    if (invoicesData != null) {
      List<dynamic> list = jsonDecode(invoicesData);
      setState(() {
        invoices = list
            .map((e) => Invoice(
                  e['number'],
                  Client(
                    e['client']['name'] ?? '',
                    e['client']['address'] ?? '',
                    e['client']['phone'] ?? '',
                    e['client']['email'] ?? '',
                    e['client']['id'] ?? '',
                    e['client']['type'] ?? 'Persona',
                  ),
                  (e['items'] as List<dynamic>)
                      .map((i) => SaleItem(
                            i['productName'] ?? '',
                            (i['quantity'] is int)
                                ? i['quantity'].toDouble()
                                : i['quantity'] ?? 0.0,
                            i['unit'] ?? '',
                            (i['pricePerUnit'] is int)
                                ? i['pricePerUnit'].toDouble()
                                : i['pricePerUnit'] ?? 0.0,
                          ))
                      .toList(),
                  e['paymentMethod'] ?? '',
                  (e['total'] is int)
                      ? e['total'].toDouble()
                      : e['total'] ?? 0.0,
                  DateTime.parse(e['date']),
                ))
            .toList();
      });
    }
    if (paymentMethodsData != null) {
      List<dynamic> list = jsonDecode(paymentMethodsData);
      setState(() {
        paymentMethods = list
            .map((e) => PaymentMethod(
                  e['name'] ?? '',
                  e['type'] ?? '',
                  account: e['account'],
                ))
            .toList();
      });
    }
    _calculateTotals();
  }

  void _calculateTotals() {
    List<Invoice> filteredInvoices = invoices;
    if (period == 'Día' && selectedDate != null) {
      filteredInvoices = invoices
          .where((inv) =>
              inv.date.year == selectedDate!.year &&
              inv.date.month == selectedDate!.month &&
              inv.date.day == selectedDate!.day)
          .toList();
    } else if (period == 'Mes' &&
        selectedMonth != null &&
        selectedYear != null) {
      filteredInvoices = invoices
          .where((inv) =>
              inv.date.month == selectedMonth && inv.date.year == selectedYear)
          .toList();
    } else if (period == 'Año' && selectedYear != null) {
      filteredInvoices =
          invoices.where((inv) => inv.date.year == selectedYear).toList();
    }

    if (paymentFilter != 'Total') {
      filteredInvoices = filteredInvoices
          .where((inv) => inv.paymentMethod == paymentFilter)
          .toList();
    }

    setState(() {
      total = filteredInvoices.fold(0, (sum, inv) => sum + inv.total);
      cashTotal = filteredInvoices
          .where((inv) =>
              paymentMethods
                  .firstWhere((pm) => pm.name == inv.paymentMethod)
                  .type ==
              'Efectivo')
          .fold(0, (sum, inv) => sum + inv.total);
      bankTotal = filteredInvoices
          .where((inv) =>
              paymentMethods
                  .firstWhere((pm) => pm.name == inv.paymentMethod)
                  .type ==
              'Banco')
          .fold(0, (sum, inv) => sum + inv.total);
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Invoice> filteredInvoices = invoices;
    if (period == 'Día' && selectedDate != null) {
      filteredInvoices = invoices
          .where((inv) =>
              inv.date.year == selectedDate!.year &&
              inv.date.month == selectedDate!.month &&
              inv.date.day == selectedDate!.day)
          .toList();
    } else if (period == 'Mes' &&
        selectedMonth != null &&
        selectedYear != null) {
      filteredInvoices = invoices
          .where((inv) =>
              inv.date.month == selectedMonth && inv.date.year == selectedYear)
          .toList();
    } else if (period == 'Año' && selectedYear != null) {
      filteredInvoices =
          invoices.where((inv) => inv.date.year == selectedYear).toList();
    }

    if (paymentFilter != 'Total') {
      filteredInvoices = filteredInvoices
          .where((inv) => inv.paymentMethod == paymentFilter)
          .toList();
    }

    int totalPages = (filteredInvoices.length / _itemsPerPage).ceil();
    List<Invoice> pageInvoices = filteredInvoices
        .skip(_page * _itemsPerPage)
        .take(_itemsPerPage)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text('Reportes')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            DropdownButton<String>(
              value: period,
              onChanged: (value) => setState(() {
                period = value!;
                _calculateTotals();
              }),
              items: ['Día', 'Mes', 'Año', 'Todo']
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
            ),
            if (period == 'Día')
              ElevatedButton(
                onPressed: () async {
                  selectedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100));
                  setState(() {
                    _calculateTotals();
                  });
                },
                child: Text(selectedDate == null
                    ? 'Seleccionar Día'
                    : DateFormat('yyyy-MM-dd').format(selectedDate!)),
              ),
            if (period == 'Mes')
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  DropdownButton<int>(
                    hint: Text('Mes'),
                    value: selectedMonth,
                    onChanged: (value) => setState(() {
                      selectedMonth = value;
                      _calculateTotals();
                    }),
                    items: List.generate(12, (i) => i + 1)
                        .map((m) => DropdownMenuItem(
                            value: m, child: Text(m.toString())))
                        .toList(),
                  ),
                  DropdownButton<int>(
                    hint: Text('Año'),
                    value: selectedYear,
                    onChanged: (value) => setState(() {
                      selectedYear = value;
                      _calculateTotals();
                    }),
                    items:
                        List.generate(50, (i) => DateTime.now().year - 25 + i)
                            .map((y) => DropdownMenuItem(
                                value: y, child: Text(y.toString())))
                            .toList(),
                  ),
                ],
              ),
            if (period == 'Año')
              DropdownButton<int>(
                hint: Text('Año'),
                value: selectedYear,
                onChanged: (value) => setState(() {
                  selectedYear = value;
                  _calculateTotals();
                }),
                items: List.generate(50, (i) => DateTime.now().year - 25 + i)
                    .map((y) =>
                        DropdownMenuItem(value: y, child: Text(y.toString())))
                    .toList(),
              ),
            DropdownButton<String>(
              value: paymentFilter,
              onChanged: (value) => setState(() {
                paymentFilter = value!;
                _calculateTotals();
              }),
              items: ['Total', ...paymentMethods.map((pm) => pm.name)]
                  .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                  .toList(),
            ),
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text('Total: \$${total.toStringAsFixed(2)}'),
                    if (paymentFilter == 'Total') ...[
                      Text('Efectivo: \$${cashTotal.toStringAsFixed(2)}'),
                      Text('Banco: \$${bankTotal.toStringAsFixed(2)}'),
                    ],
                  ],
                ),
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: pageInvoices.length,
              itemBuilder: (context, index) {
                final inv = pageInvoices[index];
                return Card(
                  child: ListTile(
                    title: Text('Factura #${inv.number}'),
                    subtitle: Text(
                        '${inv.date} - \$${inv.total} - ${inv.paymentMethod}'),
                  ),
                );
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                    onPressed: _page > 0 ? () => setState(() => _page--) : null,
                    icon: Icon(Icons.arrow_back)),
                Text('Página ${_page + 1} de $totalPages'),
                IconButton(
                    onPressed: _page < totalPages - 1
                        ? () => setState(() => _page++)
                        : null,
                    icon: Icon(Icons.arrow_forward)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
