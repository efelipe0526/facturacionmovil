import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'dart:convert';
import '../models.dart';
import '../utils/storage_utils.dart';

class AccountingScreen extends StatefulWidget {
  @override
  _AccountingScreenState createState() => _AccountingScreenState();
}

class _AccountingScreenState extends State<AccountingScreen> {
  List<Invoice> invoices = [];
  List<Purchase> purchases = [];
  double balance = 0.0;
  int _invoicePage = 0;
  int _purchasePage = 0;
  final int _itemsPerPage = 5;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await initializeDateFormatting('es_CO');
    final prefs = await SharedPreferences.getInstance();
    String? invoicesData = prefs.getString('invoices');
    String? purchasesData = prefs.getString('purchases');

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
    if (purchasesData != null) {
      List<dynamic> list = jsonDecode(purchasesData);
      setState(() {
        purchases = list
            .map((e) => Purchase(
                  e['id'],
                  Supplier(
                    e['supplier']['name'] ?? '',
                    e['supplier']['address'] ?? '',
                    e['supplier']['phone'] ?? '',
                    e['supplier']['email'] ?? '',
                    e['supplier']['nit'] ?? '',
                  ),
                  (e['items'] as List<dynamic>)
                      .map((i) => PurchaseItem(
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
                  e['description'] ?? '',
                  DateTime.parse(e['date']),
                ))
            .toList();
      });
    }
    _calculateBalance();
  }

  void _calculateBalance() {
    double income = invoices.fold(0, (sum, inv) => sum + inv.total);
    double expenses = purchases.fold(0, (sum, pur) => sum + pur.value);
    setState(() {
      balance = income - expenses;
    });
  }

  @override
  Widget build(BuildContext context) {
    final int totalInvoicePages = (invoices.length / _itemsPerPage).ceil();
    final int totalPurchasePages = (purchases.length / _itemsPerPage).ceil();
    final List<Invoice> pageInvoices = invoices
        .skip(_invoicePage * _itemsPerPage)
        .take(_itemsPerPage)
        .toList();
    final List<Purchase> pagePurchases = purchases
        .skip(_purchasePage * _itemsPerPage)
        .take(_itemsPerPage)
        .toList();
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm:ss', 'es_CO');

    return Scaffold(
      appBar: AppBar(title: Text('Contabilidad')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text('Balance: \$${balance.toStringAsFixed(2)}',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0D47A1))),
                    SizedBox(height: 16),
                    Text(
                        'Ingresos: \$${invoices.fold(0.0, (sum, inv) => sum + inv.total).toStringAsFixed(2)}'),
                    Text(
                        'Gastos: \$${purchases.fold(0.0, (sum, pur) => sum + pur.value).toStringAsFixed(2)}'),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(8.0),
              child: Text('Facturas',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _invoicePage > 0
                      ? () => setState(() => _invoicePage--)
                      : null,
                  icon: Icon(Icons.arrow_back),
                ),
                Text('Página ${_invoicePage + 1} de $totalInvoicePages'),
                IconButton(
                  onPressed: _invoicePage < totalInvoicePages - 1
                      ? () => setState(() => _invoicePage++)
                      : null,
                  icon: Icon(Icons.arrow_forward),
                ),
              ],
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: pageInvoices.length,
              itemBuilder: (context, index) {
                final invoice = pageInvoices[index];
                return Card(
                  child: ListTile(
                    title: Text('Factura #${invoice.number}'),
                    subtitle: Text(
                        '${dateFormat.format(invoice.date)} - \$${invoice.total} - ${invoice.paymentMethod}'),
                  ),
                );
              },
            ),
            Padding(
              padding: EdgeInsets.all(8.0),
              child: Text('Compras',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _purchasePage > 0
                      ? () => setState(() => _purchasePage--)
                      : null,
                  icon: Icon(Icons.arrow_back),
                ),
                Text('Página ${_purchasePage + 1} de $totalPurchasePages'),
                IconButton(
                  onPressed: _purchasePage < totalPurchasePages - 1
                      ? () => setState(() => _purchasePage++)
                      : null,
                  icon: Icon(Icons.arrow_forward),
                ),
              ],
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: pagePurchases.length,
              itemBuilder: (context, index) {
                final purchase = pagePurchases[index];
                return Card(
                  child: ListTile(
                    title: Text('Compra #${purchase.id}'),
                    subtitle: Text(
                        '${dateFormat.format(purchase.date)} - \$${purchase.value} - ${purchase.supplier.name}'),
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
