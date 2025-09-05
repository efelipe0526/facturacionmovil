import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models.dart';

Future<void> saveProducts(List<Product> products) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(
      'products',
      jsonEncode(products
          .map((e) => {
                'id': e.id,
                'name': e.name,
                'precio_base': e.precio_base,
                'unidad_medida': e.unidad_medida,
                'tipo_venta': e.tipo_venta,
                'stockInternal': e.stockInternal,
              })
          .toList()));
}

Future<List<Product>> loadProducts() async {
  final prefs = await SharedPreferences.getInstance();
  String? productsData = prefs.getString('products');
  if (productsData != null) {
    List<dynamic> list = jsonDecode(productsData);
    return list.map((e) {
      int stockInternal;
      if (e['stockInternal'] != null) {
        stockInternal = e['stockInternal'];
      } else if (e['stock'] != null) {
        double oldStock =
            (e['stock'] is int) ? e['stock'].toDouble() : e['stock'];
        String tipo = e['tipo_venta'] ?? 'peso';
        if (tipo == 'unidad') {
          stockInternal = oldStock.toInt();
        } else {
          String unidad = e['unidad_medida'] ?? 'kg';
          switch (unidad) {
            case 'kg':
              stockInternal = (oldStock * 1000).round();
              break;
            case 'g':
              stockInternal = oldStock.round();
              break;
            case 'lb':
              stockInternal = (oldStock * 453.592).round();
              break;
            default:
              stockInternal = oldStock.round();
              break;
          }
        }
      } else {
        stockInternal = 0;
      }
      return Product(
        e['id'] ?? '',
        e['name'] ?? '',
        (e['precio_base'] is int)
            ? e['precio_base'].toDouble()
            : e['precio_base'] ?? 0.0,
        e['unidad_medida'] ?? 'kg',
        e['tipo_venta'] ?? 'peso',
        stockInternal,
      );
    }).toList();
  }
  return [];
}

Future<void> saveClients(List<Client> clients) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(
      'clients',
      jsonEncode(clients
          .map((e) => {
                'name': e.name,
                'address': e.address,
                'phone': e.phone,
                'email': e.email,
                'id': e.id,
                'type': e.type,
              })
          .toList()));
}

Future<List<Client>> loadClients() async {
  final prefs = await SharedPreferences.getInstance();
  String? clientsData = prefs.getString('clients');
  if (clientsData != null) {
    List<dynamic> list = jsonDecode(clientsData);
    return list
        .map((e) => Client(
              e['name'] ?? '',
              e['address'] ?? '',
              e['phone'] ?? '',
              e['email'] ?? '',
              e['id'] ?? '',
              e['type'] ?? 'Persona',
            ))
        .toList();
  }
  return [];
}

Future<void> saveSuppliers(List<Supplier> suppliers) async {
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

Future<List<Supplier>> loadSuppliers() async {
  final prefs = await SharedPreferences.getInstance();
  String? suppliersData = prefs.getString('suppliers');
  if (suppliersData != null) {
    List<dynamic> list = jsonDecode(suppliersData);
    return list
        .map((e) => Supplier(
              e['name'] ?? '',
              e['address'] ?? '',
              e['phone'] ?? '',
              e['email'] ?? '',
              e['nit'] ?? '',
            ))
        .toList();
  }
  return [];
}

Future<void> saveInvoices(List<Invoice> invoices) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(
      'invoices',
      jsonEncode(invoices
          .map((e) => {
                'number': e.number,
                'client': {
                  'name': e.client.name,
                  'address': e.client.address,
                  'phone': e.client.phone,
                  'email': e.client.email,
                  'id': e.client.id,
                  'type': e.client.type,
                },
                'items': e.items
                    .map((i) => {
                          'productName': i.productName,
                          'quantity': i.quantity,
                          'unit': i.unit,
                          'pricePerUnit': i.pricePerUnit,
                        })
                    .toList(),
                'paymentMethod': e.paymentMethod,
                'total': e.total,
                'date': e.date.toIso8601String(),
              })
          .toList()));
}

Future<List<Invoice>> loadInvoices() async {
  final prefs = await SharedPreferences.getInstance();
  String? invoicesData = prefs.getString('invoices');
  if (invoicesData != null) {
    List<dynamic> list = jsonDecode(invoicesData);
    return list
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
              (e['total'] is int) ? e['total'].toDouble() : e['total'] ?? 0.0,
              DateTime.parse(e['date']),
            ))
        .toList();
  }
  return [];
}

Future<void> savePurchases(List<Purchase> purchases) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(
      'purchases',
      jsonEncode(purchases
          .map((e) => {
                'id': e.id,
                'supplier': {
                  'name': e.supplier.name,
                  'address': e.supplier.address,
                  'phone': e.supplier.phone,
                  'email': e.supplier.email,
                  'nit': e.supplier.nit,
                },
                'items': e.items
                    .map((i) => {
                          'productName': i.productName,
                          'quantity': i.quantity,
                          'unit': i.unit,
                          'pricePerUnit': i.pricePerUnit,
                        })
                    .toList(),
                'description': e.description,
                'date': e.date.toIso8601String(),
              })
          .toList()));
}

Future<List<Purchase>> loadPurchases() async {
  final prefs = await SharedPreferences.getInstance();
  String? purchasesData = prefs.getString('purchases');
  if (purchasesData != null) {
    List<dynamic> list = jsonDecode(purchasesData);
    return list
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
  }
  return [];
}

Future<void> savePaymentMethods(List<PaymentMethod> paymentMethods) async {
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

Future<List<PaymentMethod>> loadPaymentMethods() async {
  final prefs = await SharedPreferences.getInstance();
  String? paymentMethodsData = prefs.getString('payment_methods');
  if (paymentMethodsData != null) {
    List<dynamic> list = jsonDecode(paymentMethodsData);
    return list
        .map((e) => PaymentMethod(
              e['name'] ?? '',
              e['type'] ?? '',
              account: e['account'],
            ))
        .toList();
  }
  return [];
}
