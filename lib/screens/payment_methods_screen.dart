import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models.dart';
import '../utils/storage_utils.dart';

class PaymentMethodsScreen extends StatefulWidget {
  @override
  _PaymentMethodsScreenState createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  List<PaymentMethod> paymentMethods = [];
  final _nameController = TextEditingController();
  final _accountController = TextEditingController();
  String _type = 'Efectivo';
  int _page = 0;
  final int _itemsPerPage = 5;
  List<String> types = ['Efectivo', 'Banco'];

  @override
  void initState() {
    super.initState();
    _loadPaymentMethods();
  }

  void _loadPaymentMethods() async {
    final prefs = await SharedPreferences.getInstance();
    String? paymentMethodsData = prefs.getString('payment_methods');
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
  }

  void _savePaymentMethods() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'payment_methods',
        jsonEncode(paymentMethods
            .map((e) => {
                  'name': e.name,
                  'type': e.type,
                  'account': e.account,
                })
            .toList()));
  }

  void _addOrEditPaymentMethod({PaymentMethod? paymentMethod, int? index}) {
    if (paymentMethod != null) {
      _nameController.text = paymentMethod.name;
      _type = paymentMethod.type;
      _accountController.text = paymentMethod.account ?? '';
    } else {
      _nameController.clear();
      _accountController.clear();
      _type = 'Efectivo';
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: Text(paymentMethod == null
              ? 'Agregar Método de Pago'
              : 'Editar Método de Pago'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nombre',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.payment, color: Color(0xFF4FC3F7)),
                ),
              ),
              SizedBox(height: 16),
              DropdownButton<String>(
                value: _type,
                onChanged: (value) => setStateDialog(() {
                  _type = value!;
                }),
                items: types
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                hint: Text('Tipo'),
              ),
              if (_type == 'Banco') ...[
                SizedBox(height: 16),
                TextField(
                  controller: _accountController,
                  decoration: InputDecoration(
                    labelText: 'Cuenta',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon:
                        Icon(Icons.account_balance, color: Color(0xFF4FC3F7)),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final paymentMethod = PaymentMethod(
                  _nameController.text,
                  _type,
                  account: _type == 'Banco' ? _accountController.text : null,
                );
                setState(() {
                  if (index == null) {
                    paymentMethods.add(paymentMethod);
                  } else {
                    paymentMethods[index] = paymentMethod;
                  }
                  _savePaymentMethods();
                });
                Navigator.pop(context);
              },
              child: Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalPages = (paymentMethods.length / _itemsPerPage).ceil();
    List<PaymentMethod> pagePaymentMethods =
        paymentMethods.skip(_page * _itemsPerPage).take(_itemsPerPage).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Formas de Pago')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: pagePaymentMethods.length,
              itemBuilder: (context, index) {
                final paymentMethod = pagePaymentMethods[index];
                return Card(
                  child: ListTile(
                    title: Text(paymentMethod.name),
                    subtitle: Text(
                        '${paymentMethod.type}${paymentMethod.account != null ? ' - ${paymentMethod.account}' : ''}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Color(0xFF4FC3F7)),
                          onPressed: () => _addOrEditPaymentMethod(
                              paymentMethod: paymentMethod,
                              index: _page * _itemsPerPage + index),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            setState(() {
                              paymentMethods
                                  .removeAt(_page * _itemsPerPage + index);
                              _savePaymentMethods();
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _page > 0 ? () => setState(() => _page--) : null,
                icon: Icon(Icons.arrow_back),
              ),
              Text('Página ${_page + 1} de $totalPages'),
              IconButton(
                onPressed: _page < totalPages - 1
                    ? () => setState(() => _page++)
                    : null,
                icon: Icon(Icons.arrow_forward),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOrEditPaymentMethod(),
        child: Icon(Icons.add),
      ),
    );
  }
}
