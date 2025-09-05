import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models.dart';
import '../utils/storage_utils.dart';

class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _resolutionController = TextEditingController();
  final _addressController = TextEditingController();
  final _nitController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _nextInvoiceController = TextEditingController();
  final _nextPurchaseController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    String? userData = prefs.getString('user');
    String? companyData = prefs.getString('company');
    int nextInvoice = prefs.getInt('next_invoice_number') ?? 1;
    int nextPurchase = prefs.getInt('next_purchase_id') ?? 1;
    if (userData != null) {
      var user = jsonDecode(userData);
      _usernameController.text = user['username'];
      _passwordController.text = user['password'];
    }
    if (companyData != null) {
      var company = jsonDecode(companyData);
      _companyNameController.text = company['name'];
      _resolutionController.text = company['resolution'];
      _addressController.text = company['address'];
      _nitController.text = company['nit'];
      _phoneController.text = company['phone'];
      _emailController.text = company['email'];
    }
    _nextInvoiceController.text = nextInvoice.toString();
    _nextPurchaseController.text = nextPurchase.toString();
  }

  void _saveUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'user',
        jsonEncode({
          'username': _usernameController.text,
          'password': _passwordController.text
        }));
  }

  void _saveCompany() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'company',
        jsonEncode({
          'name': _companyNameController.text,
          'resolution': _resolutionController.text,
          'address': _addressController.text,
          'nit': _nitController.text,
          'phone': _phoneController.text,
          'email': _emailController.text,
        }));
    await prefs.setInt(
        'next_invoice_number', int.tryParse(_nextInvoiceController.text) ?? 1);
    await prefs.setInt(
        'next_purchase_id', int.tryParse(_nextPurchaseController.text) ?? 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Configuración')),
      body: Container(
        decoration: BoxDecoration(color: Colors.grey[100]),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              children: [
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text('Datos de Usuario',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0D47A1))),
                        SizedBox(height: 16),
                        TextField(
                          controller: _usernameController,
                          decoration: InputDecoration(
                            labelText: 'Usuario',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                            prefixIcon:
                                Icon(Icons.person, color: Color(0xFF4FC3F7)),
                          ),
                        ),
                        SizedBox(height: 16),
                        TextField(
                          controller: _passwordController,
                          decoration: InputDecoration(
                            labelText: 'Contraseña',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                            prefixIcon:
                                Icon(Icons.lock, color: Color(0xFF4FC3F7)),
                          ),
                          obscureText: true,
                        ),
                        SizedBox(height: 16),
                        ElevatedButton(
                            onPressed: _saveUser,
                            child: Text('Guardar Usuario')),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text('Datos de la Empresa',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0D47A1))),
                        SizedBox(height: 16),
                        TextField(
                          controller: _companyNameController,
                          decoration: InputDecoration(
                            labelText: 'Razón Social',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                            prefixIcon:
                                Icon(Icons.business, color: Color(0xFF4FC3F7)),
                          ),
                        ),
                        SizedBox(height: 16),
                        TextField(
                          controller: _resolutionController,
                          decoration: InputDecoration(
                            labelText: 'Resolución',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                            prefixIcon: Icon(Icons.description,
                                color: Color(0xFF4FC3F7)),
                          ),
                        ),
                        SizedBox(height: 16),
                        TextField(
                          controller: _addressController,
                          decoration: InputDecoration(
                            labelText: 'Dirección',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                            prefixIcon: Icon(Icons.location_on,
                                color: Color(0xFF4FC3F7)),
                          ),
                        ),
                        SizedBox(height: 16),
                        TextField(
                          controller: _nitController,
                          decoration: InputDecoration(
                            labelText: 'NIT',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                            prefixIcon:
                                Icon(Icons.badge, color: Color(0xFF4FC3F7)),
                          ),
                        ),
                        SizedBox(height: 16),
                        TextField(
                          controller: _phoneController,
                          decoration: InputDecoration(
                            labelText: 'Teléfono',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                            prefixIcon:
                                Icon(Icons.phone, color: Color(0xFF4FC3F7)),
                          ),
                        ),
                        SizedBox(height: 16),
                        TextField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            labelText: 'Correo Electrónico',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                            prefixIcon:
                                Icon(Icons.email, color: Color(0xFF4FC3F7)),
                          ),
                        ),
                        SizedBox(height: 16),
                        TextField(
                          controller: _nextInvoiceController,
                          decoration: InputDecoration(
                            labelText: 'Próximo Número de Factura',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                            prefixIcon:
                                Icon(Icons.receipt, color: Color(0xFF4FC3F7)),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        SizedBox(height: 16),
                        TextField(
                          controller: _nextPurchaseController,
                          decoration: InputDecoration(
                            labelText: 'Próximo ID de Compra',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                            prefixIcon: Icon(Icons.shopping_cart,
                                color: Color(0xFF4FC3F7)),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        SizedBox(height: 16),
                        ElevatedButton(
                            onPressed: _saveCompany,
                            child: Text('Guardar Empresa')),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
