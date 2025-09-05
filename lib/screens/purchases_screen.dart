import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../models.dart';
import '../utils/storage_utils.dart';

class PurchasesScreen extends StatefulWidget {
  const PurchasesScreen({super.key});

  @override
  _PurchasesScreenState createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends State<PurchasesScreen> {
  List<Purchase> purchases = [];
  List<Product> products = [];
  List<Supplier> suppliers = [];
  final List<PurchaseItem> _items = [];
  Supplier? _selectedSupplier;
  final _descriptionController = TextEditingController();
  int _purchaseId = 1;
  int _page = 0;
  final int _itemsPerPage = 5;
  bool _isEditing = false;
  Purchase? _editingPurchase;
  Map<String, int> _backupStock = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await initializeDateFormatting('es_CO');
    final prefs = await SharedPreferences.getInstance();
    final loadedPurchases = await loadPurchases();
    final loadedProducts = await loadProducts();
    final loadedSuppliers = await loadSuppliers();
    final purchaseId = prefs.getInt('next_purchase_id') ?? 1;

    setState(() {
      purchases = loadedPurchases;
      products = loadedProducts;
      suppliers = loadedSuppliers;
      _purchaseId = purchaseId;
    });
  }

  void _addItem() {
    final _productController = TextEditingController();
    final _quantityController = TextEditingController();
    final _priceController = TextEditingController();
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
                  labelText: 'Cantidad',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.format_list_numbered,
                      color: Color(0xFF4FC3F7)),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
              TextField(
                controller: _priceController,
                decoration: InputDecoration(
                  labelText: 'Precio Unitario',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon:
                      Icon(Icons.attach_money, color: Color(0xFF4FC3F7)),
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
                    _quantityController.text.isNotEmpty &&
                    _priceController.text.isNotEmpty) {
                  final quantity =
                      double.tryParse(_quantityController.text) ?? 0.0;
                  if (quantity <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text('La cantidad debe ser mayor que 0')),
                    );
                    return;
                  }
                  final price = double.tryParse(_priceController.text) ?? 0.0;
                  if (price <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('El precio debe ser mayor que 0')),
                    );
                    return;
                  }
                  setState(() {
                    _items.add(PurchaseItem(
                      _selectedProduct!.name,
                      quantity,
                      _selectedProduct!.unidad_medida,
                      price,
                    ));
                    _selectedProduct!.stockInternal += (quantity *
                            _getConversionFactor(
                                _selectedProduct!.unidad_medida))
                        .round();
                    saveProducts(products);
                  });
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Complete todos los campos')),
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
        return 1000;
      case 'lb':
        return 453.592;
      case 'g':
      case 'unidad':
        return 1;
      default:
        return 1;
    }
  }

  void _savePurchase() async {
    if (_selectedSupplier == null || _items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Complete todos los campos')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    if (_isEditing) {
      setState(() {
        _editingPurchase!.supplier = _selectedSupplier!;
        _editingPurchase!.items = _items.toList();
        _editingPurchase!.description = _descriptionController.text;
        _items.clear();
        _selectedSupplier = null;
        _descriptionController.clear();
        _isEditing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Compra actualizada exitosamente')),
      );
    } else {
      setState(() {
        purchases.add(Purchase(
          _purchaseId,
          _selectedSupplier!,
          _items.toList(),
          _descriptionController.text,
          DateTime.now(),
        ));
        _purchaseId++;
        _items.clear();
        _selectedSupplier = null;
        _descriptionController.clear();
        prefs.setInt('next_purchase_id', _purchaseId);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Compra creada exitosamente')),
      );
    }
    await savePurchases(purchases);
  }

  void _startEdit(Purchase purchase) {
    _backupStock = {for (var p in products) p.name: p.stockInternal};
    setState(() {
      _isEditing = true;
      _editingPurchase = purchase;
      _selectedSupplier = suppliers.firstWhere(
          (s) => s.name == purchase.supplier.name,
          orElse: () => purchase.supplier);
      _descriptionController.text = purchase.description;
      _items.clear();
      _items.addAll(purchase.items
          .map((item) => PurchaseItem(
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
      _selectedSupplier = null;
      _descriptionController.clear();
      _isEditing = false;
    });
  }

  void _deletePurchase(Purchase purchase) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirmar Eliminación'),
        content: Text('¿Está seguro de que desea eliminar esta compra?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              _restoreStock(purchase);
              setState(() {
                purchases.removeWhere((p) => p.id == purchase.id);
              });
              savePurchases(purchases);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Compra eliminada exitosamente')),
              );
            },
            child: Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _restoreStock(Purchase purchase) {
    for (var item in purchase.items) {
      final product = products.firstWhere((p) => p.name == item.productName);
      double quantityInInternalUnits =
          item.quantity * _getConversionFactor(item.unit);
      product.stockInternal -= quantityInInternalUnits.round();
    }
    saveProducts(products);
  }

  @override
  Widget build(BuildContext context) {
    final int totalPages = (purchases.length / _itemsPerPage).ceil();
    final List<Purchase> pagePurchases =
        purchases.skip(_page * _itemsPerPage).take(_itemsPerPage).toList();
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm:ss', 'es_CO');

    return Scaffold(
      appBar: AppBar(title: Text('Compras')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    DropdownButton<Supplier>(
                      hint: Text('Proveedor'),
                      value: _selectedSupplier,
                      onChanged: (value) => setState(() {
                        _selectedSupplier = value;
                      }),
                      items: suppliers
                          .map((s) =>
                              DropdownMenuItem(value: s, child: Text(s.name)))
                          .toList(),
                    ),
                    TextField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Descripción',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon:
                            Icon(Icons.description, color: Color(0xFF4FC3F7)),
                      ),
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
                                product.stockInternal -= (item.quantity *
                                        _getConversionFactor(
                                            product.unidad_medida))
                                    .round();
                                _items.removeAt(index);
                                saveProducts(products);
                              });
                            },
                          ),
                        );
                      },
                    ),
                    ElevatedButton(
                      onPressed: _savePurchase,
                      child: Text(
                          _isEditing ? 'Actualizar Compra' : 'Crear Compra'),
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
              itemCount: pagePurchases.length,
              itemBuilder: (context, index) {
                final purchase = pagePurchases[index];
                return Card(
                  child: ListTile(
                    title: Text('Compra #${purchase.id}'),
                    subtitle: Text(
                        '${dateFormat.format(purchase.date)} - \$${purchase.items.fold<double>(0, (sum, item) => sum + item.quantity * item.pricePerUnit)} - ${purchase.supplier.name}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _startEdit(purchase),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deletePurchase(purchase),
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
