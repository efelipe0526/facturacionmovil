import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'dart:convert';
import '../models.dart';
import '../pdf_invoice.dart';
import '../utils/storage_utils.dart';

class InvoicesScreen extends StatefulWidget {
  const InvoicesScreen({super.key});

  @override
  _InvoicesScreenState createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends State<InvoicesScreen> {
  List<Invoice> invoices = [];
  List<Product> products = [];
  List<Client> clients = [];
  List<PaymentMethod> paymentMethods = [];
  final List<SaleItem> _items = [];
  Client? _selectedClient;
  String? _selectedPaymentMethod;
  int _invoiceNumber = 1;
  int _page = 0;
  final int _itemsPerPage = 5;
  bool _isEditing = false;
  Invoice? _editingInvoice;
  Map<String, int> _backupStock = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await initializeDateFormatting('es_CO');
    final prefs = await SharedPreferences.getInstance();
    final loadedInvoices = await loadInvoices();
    final loadedProducts = await loadProducts();
    final loadedClients = await loadClients();
    final loadedPaymentMethods = await loadPaymentMethods();
    final invoiceNumber = prefs.getInt('next_invoice_number') ?? 1;

    setState(() {
      invoices = loadedInvoices;
      products = loadedProducts;
      clients = loadedClients;
      paymentMethods = loadedPaymentMethods;
      _invoiceNumber = invoiceNumber;
    });
  }

  void _addItem() {
    final _productController = TextEditingController();
    final _quantityController = TextEditingController();
    Product? _selectedProduct;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: Text('Agregar Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<Product>(
                hint: Text('Producto'),
                value: _selectedProduct,
                onChanged: (value) => setStateDialog(() {
                  _selectedProduct = value;
                  _productController.text = value!.name;
                }),
                items: products
                    .map((p) => DropdownMenuItem(value: p, child: Text(p.name)))
                    .toList(),
              ),
              TextField(
                controller: _quantityController,
                decoration: InputDecoration(
                  labelText:
                      'Cantidad (${_selectedProduct?.unidad_medida ?? 'Seleccione producto'})',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.format_list_numbered,
                      color: Color(0xFF4FC3F7)),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                if (_selectedProduct != null &&
                    _quantityController.text.isNotEmpty) {
                  // Validate input format (allows 0.095 or 0,095)
                  final input = _quantityController.text.replaceAll(',', '.');
                  if (!RegExp(r'^\d*\.?\d+$').hasMatch(input)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Formato de cantidad inválido')),
                    );
                    return;
                  }
                  final format = NumberFormat.decimalPattern(
                      Localizations.localeOf(context).toString());
                  final quantity = format.parse(_quantityController.text);
                  if (quantity <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text('La cantidad debe ser mayor que 0')),
                    );
                    return;
                  }

                  double quantityInInternalUnits;
                  if (_selectedProduct!.tipo_venta == 'unidad') {
                    quantityInInternalUnits = quantity.toDouble();
                  } else {
                    quantityInInternalUnits = quantity.toDouble() *
                        _getConversionFactor(_selectedProduct!.unidad_medida);
                  }

                  // Debug prints
                  print('Product: ${_selectedProduct!.name}');
                  print('StockInternal: ${_selectedProduct!.stockInternal}');
                  print(
                      'Stock (display): ${_selectedProduct!.stock} ${_selectedProduct!.unidad_medida}');
                  print('Quantity Entered: $quantity');
                  print('Quantity in Internal Units: $quantityInInternalUnits');
                  print('Unit: ${_selectedProduct!.unidad_medida}');
                  print('Tipo Venta: ${_selectedProduct!.tipo_venta}');

                  if (quantityInInternalUnits >
                      _selectedProduct!.stockInternal) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Stock insuficiente')),
                    );
                    return;
                  }

                  setState(() {
                    _items.add(SaleItem(
                      _selectedProduct!.name,
                      quantity.toDouble(),
                      _selectedProduct!.unidad_medida,
                      _selectedProduct!.precio_base,
                    ));
                    _selectedProduct!.stockInternal -=
                        quantityInInternalUnits.round();
                    print(
                        'New StockInternal: ${_selectedProduct!.stockInternal}');
                    print(
                        'New Stock (display): ${_selectedProduct!.stock} ${_selectedProduct!.unidad_medida}');
                    saveProducts(products);
                  });
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('Seleccione un producto y cantidad')),
                  );
                }
              },
              child: Text('Agregar'),
            ),
          ],
        ),
      ),
    );
  }

  double _getConversionFactor(String unit) {
    switch (unit) {
      case 'kg':
        return 1000.0; // kg to grams
      case 'g':
        return 1.0;
      case 'lb':
        return 453.592; // lb to grams
      case 'unidad':
        return 1.0;
      default:
        return 1.0;
    }
  }

  void _saveInvoice() async {
    if (_selectedClient == null ||
        _selectedPaymentMethod == null ||
        _items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Complete todos los campos')),
      );
      return;
    }
    final total = _items.fold(
        0.0, (sum, item) => sum + item.quantity * item.pricePerUnit);
    if (_isEditing) {
      setState(() {
        _editingInvoice!.client = _selectedClient!;
        _editingInvoice!.items = List.from(_items);
        _editingInvoice!.paymentMethod = _selectedPaymentMethod!;
        _editingInvoice!.total = total;
        _items.clear();
        _selectedClient = null;
        _selectedPaymentMethod = null;
        _isEditing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Factura actualizada exitosamente')),
      );
    } else {
      final invoice = Invoice(
        _invoiceNumber,
        _selectedClient!,
        List.from(_items),
        _selectedPaymentMethod!,
        total,
        DateTime.now(),
      );
      setState(() {
        invoices.add(invoice);
        _items.clear();
        _selectedClient = null;
        _selectedPaymentMethod = null;
        _invoiceNumber++;
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('next_invoice_number', _invoiceNumber);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Factura creada exitosamente')),
      );
    }
    await saveInvoices(invoices);
  }

  void _startEdit(Invoice invoice) {
    _backupStock = {for (var p in products) p.name: p.stockInternal};
    setState(() {
      _isEditing = true;
      _editingInvoice = invoice;
      _selectedClient = clients.firstWhere((c) => c.name == invoice.client.name,
          orElse: () => invoice.client);
      _selectedPaymentMethod = invoice.paymentMethod;
      _items.clear();
      _items.addAll(invoice.items
          .map((item) => SaleItem(
              item.productName, item.quantity, item.unit, item.pricePerUnit))
          .toList());
    });
  }

  void _cancelEdit() {
    for (var p in products) {
      p.stockInternal = _backupStock[p.name] ?? p.stockInternal;
    }
    saveProducts(products);
    setState(() {
      _items.clear();
      _selectedClient = null;
      _selectedPaymentMethod = null;
      _isEditing = false;
    });
  }

  void _deleteInvoice(Invoice invoice) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirmar Eliminación'),
        content: Text('¿Está seguro de que desea eliminar esta factura?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              _restoreStock(invoice);
              setState(() {
                invoices.removeWhere((i) => i.number == invoice.number);
              });
              saveInvoices(invoices);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Factura eliminada exitosamente')),
              );
            },
            child: Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _restoreStock(Invoice invoice) {
    for (var item in invoice.items) {
      final product = products.firstWhere((p) => p.name == item.productName);
      double quantityInInternalUnits;
      if (product.tipo_venta == 'unidad') {
        quantityInInternalUnits = item.quantity;
      } else {
        quantityInInternalUnits =
            item.quantity * _getConversionFactor(item.unit);
      }
      product.stockInternal += quantityInInternalUnits.round();
    }
    saveProducts(products);
  }

  @override
  Widget build(BuildContext context) {
    final int totalPages = (invoices.length / _itemsPerPage).ceil();
    final List<Invoice> pageInvoices =
        invoices.skip(_page * _itemsPerPage).take(_itemsPerPage).toList();
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm:ss', 'es_CO');

    return Scaffold(
      appBar: AppBar(title: Text('Facturas')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    DropdownButton<Client>(
                      hint: Text('Cliente'),
                      value: _selectedClient,
                      onChanged: (value) => setState(() {
                        _selectedClient = value;
                      }),
                      items: clients
                          .map((c) =>
                              DropdownMenuItem(value: c, child: Text(c.name)))
                          .toList(),
                    ),
                    DropdownButton<String>(
                      hint: Text('Método de Pago'),
                      value: _selectedPaymentMethod,
                      onChanged: (value) => setState(() {
                        _selectedPaymentMethod = value;
                      }),
                      items: paymentMethods
                          .map((pm) => DropdownMenuItem(
                              value: pm.name, child: Text(pm.name)))
                          .toList(),
                    ),
                    ElevatedButton(
                      onPressed: _addItem,
                      child: Text('Agregar Item'),
                    ),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return ListTile(
                          title: Text(item.productName),
                          subtitle: Text(
                              'Cantidad: ${item.quantity} ${item.unit} - Precio: \$${item.pricePerUnit}'),
                          trailing: IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              setState(() {
                                final product = products.firstWhere(
                                    (p) => p.name == item.productName);
                                double quantityInInternalUnits;
                                if (product.tipo_venta == 'unidad') {
                                  quantityInInternalUnits = item.quantity;
                                } else {
                                  quantityInInternalUnits = item.quantity *
                                      _getConversionFactor(
                                          product.unidad_medida);
                                }
                                product.stockInternal +=
                                    quantityInInternalUnits.round();
                                _items.removeAt(index);
                                saveProducts(products);
                              });
                            },
                          ),
                        );
                      },
                    ),
                    ElevatedButton(
                      onPressed: _saveInvoice,
                      child: Text(
                          _isEditing ? 'Actualizar Factura' : 'Crear Factura'),
                    ),
                    if (_isEditing)
                      ElevatedButton(
                        onPressed: _cancelEdit,
                        child: Text('Cancelar'),
                      ),
                  ],
                ),
              ),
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
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _startEdit(invoice),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteInvoice(invoice),
                        ),
                        IconButton(
                          icon: Icon(Icons.share, color: Color(0xFF4FC3F7)),
                          onPressed: () async {
                            final prefs = await SharedPreferences.getInstance();
                            final companyData = prefs.getString('company');
                            Company company;
                            if (companyData != null) {
                              final c = jsonDecode(companyData);
                              company = Company(
                                c['name'] ?? '',
                                c['resolution'] ?? '',
                                c['address'] ?? '',
                                c['nit'] ?? '',
                                c['phone'] ?? '',
                                c['email'] ?? '',
                              );
                            } else {
                              company = Company('', '', '', '', '', '');
                            }
                            final filePath =
                                await generateInvoicePdf(invoice, company);
                            await Share.shareFiles([filePath],
                                text: 'Factura #${invoice.number}');
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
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
      ),
    );
  }
}
