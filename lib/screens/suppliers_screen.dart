import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models.dart';
import '../utils/storage_utils.dart';

class SuppliersScreen extends StatefulWidget {
  @override
  _SuppliersScreenState createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  List<Supplier> suppliers = [];
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _nitController = TextEditingController();
  int _page = 0;
  final int _itemsPerPage = 5;

  @override
  void initState() {
    super.initState();
    _loadSuppliers();
  }

  void _loadSuppliers() async {
    final prefs = await SharedPreferences.getInstance();
    String? suppliersData = prefs.getString('suppliers');
    if (suppliersData != null) {
      List<dynamic> list = jsonDecode(suppliersData);
      setState(() {
        suppliers = list
            .map((e) => Supplier(
                  e['name'] ?? '',
                  e['address'] ?? '',
                  e['phone'] ?? '',
                  e['email'] ?? '',
                  e['nit'] ?? '',
                ))
            .toList();
      });
    }
  }

  void _saveSuppliers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'suppliers',
        jsonEncode(suppliers
            .map((e) => {
                  'name': e.name,
                  'address': e.address,
                  'phone': e.phone,
                  'email': e.email,
                  'nit': e.nit,
                })
            .toList()));
  }

  void _addOrEditSupplier({Supplier? supplier, int? index}) {
    if (supplier != null) {
      _nameController.text = supplier.name;
      _addressController.text = supplier.address;
      _phoneController.text = supplier.phone;
      _emailController.text = supplier.email;
      _nitController.text = supplier.nit;
    } else {
      _nameController.clear();
      _addressController.clear();
      _phoneController.clear();
      _emailController.clear();
      _nitController.clear();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title:
            Text(supplier == null ? 'Agregar Proveedor' : 'Editar Proveedor'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nombre',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.business, color: Color(0xFF4FC3F7)),
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: 'Dirección',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.location_on, color: Color(0xFF4FC3F7)),
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: 'Teléfono',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.phone, color: Color(0xFF4FC3F7)),
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Correo',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.email, color: Color(0xFF4FC3F7)),
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: _nitController,
                decoration: InputDecoration(
                  labelText: 'NIT',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.badge, color: Color(0xFF4FC3F7)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final supplier = Supplier(
                _nameController.text,
                _addressController.text,
                _phoneController.text,
                _emailController.text,
                _nitController.text,
              );
              setState(() {
                if (index == null) {
                  suppliers.add(supplier);
                } else {
                  suppliers[index] = supplier;
                }
                _saveSuppliers();
              });
              Navigator.pop(context);
            },
            child: Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalPages = (suppliers.length / _itemsPerPage).ceil();
    List<Supplier> pageSuppliers =
        suppliers.skip(_page * _itemsPerPage).take(_itemsPerPage).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Proveedores')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: pageSuppliers.length,
              itemBuilder: (context, index) {
                final supplier = pageSuppliers[index];
                return Card(
                  child: ListTile(
                    title: Text(supplier.name),
                    subtitle: Text(
                        'NIT: ${supplier.nit}\nTeléfono: ${supplier.phone}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Color(0xFF4FC3F7)),
                          onPressed: () => _addOrEditSupplier(
                              supplier: supplier,
                              index: _page * _itemsPerPage + index),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            setState(() {
                              suppliers.removeAt(_page * _itemsPerPage + index);
                              _saveSuppliers();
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
        onPressed: () => _addOrEditSupplier(),
        child: Icon(Icons.add),
      ),
    );
  }
}
