import 'package:flutter/material.dart';
import '../models.dart';
import '../utils/storage_utils.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  _ProductsScreenState createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<Product> products = [];
  final _nameController = TextEditingController();
  final _precioBaseController = TextEditingController();
  final _stockController = TextEditingController();
  String _unidadMedida = 'kg';
  String _tipoVenta = 'peso';
  int _page = 0;
  final int _itemsPerPage = 5;
  final List<String> unidadesMedida = ['kg', 'g', 'lb', 'unidad'];
  final List<String> tiposVenta = ['peso', 'unidad'];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final loadedProducts = await loadProducts();
    setState(() {
      products = loadedProducts;
    });
  }

  void _addOrEditProduct({Product? product, int? index}) {
    if (product != null) {
      _nameController.text = product.name;
      _precioBaseController.text = product.precio_base.toString();
      _stockController.text =
          product.stock.toStringAsFixed(3); // Use getter for display
      _unidadMedida = product.unidad_medida;
      _tipoVenta = product.tipo_venta;
    } else {
      _nameController.clear();
      _precioBaseController.clear();
      _stockController.clear();
      _unidadMedida = 'kg';
      _tipoVenta = 'peso';
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: Text(product == null ? 'Agregar Producto' : 'Editar Producto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Nombre del Producto',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: Icon(Icons.label, color: Color(0xFF4FC3F7)),
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: _precioBaseController,
                  decoration: InputDecoration(
                    labelText: 'Precio Base',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon:
                        Icon(Icons.attach_money, color: Color(0xFF4FC3F7)),
                  ),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: _stockController,
                  decoration: InputDecoration(
                    labelText: 'Stock ($_unidadMedida)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: Icon(Icons.inventory, color: Color(0xFF4FC3F7)),
                  ),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                ),
                SizedBox(height: 16),
                DropdownButton<String>(
                  value: _unidadMedida,
                  onChanged: (value) => setStateDialog(() {
                    _unidadMedida = value!;
                  }),
                  items: unidadesMedida
                      .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                      .toList(),
                  hint: Text('Unidad de Medida'),
                ),
                SizedBox(height: 16),
                DropdownButton<String>(
                  value: _tipoVenta,
                  onChanged: (value) => setStateDialog(() {
                    _tipoVenta = value!;
                  }),
                  items: tiposVenta
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  hint: Text('Tipo de Venta'),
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
                final newProduct = Product(
                  product?.id ??
                      DateTime.now().millisecondsSinceEpoch.toString(),
                  _nameController.text,
                  double.tryParse(_precioBaseController.text) ?? 0.0,
                  _unidadMedida,
                  _tipoVenta,
                  0, // Temporary value
                );
                newProduct.stock = double.tryParse(_stockController.text) ??
                    0.0; // Use setter for conversion
                setState(() {
                  if (index == null) {
                    products.add(newProduct);
                  } else {
                    products[index] = newProduct;
                  }
                  saveProducts(products);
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
    final int totalPages = (products.length / _itemsPerPage).ceil();
    final List<Product> pageProducts =
        products.skip(_page * _itemsPerPage).take(_itemsPerPage).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Productos')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: pageProducts.length,
              itemBuilder: (context, index) {
                final product = pageProducts[index];
                return Card(
                  child: ListTile(
                    title: Text(product.name),
                    subtitle: Text(
                        'Precio: \$${product.precio_base} - Stock: ${product.stock.toStringAsFixed(3)} ${product.unidad_medida}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Color(0xFF4FC3F7)),
                          onPressed: () => _addOrEditProduct(
                              product: product,
                              index: _page * _itemsPerPage + index),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            setState(() {
                              products.removeAt(_page * _itemsPerPage + index);
                              saveProducts(products);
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
        onPressed: () => _addOrEditProduct(),
        child: Icon(Icons.add),
      ),
    );
  }
}
