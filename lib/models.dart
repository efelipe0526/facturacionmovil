// lib/models.dart
class User {
  String username;
  String password;
  User(this.username, this.password);
}

class Product {
  String id;
  String name;
  double precio_base;
  String unidad_medida;
  String tipo_venta; // 'peso' or 'unidad'
  int stockInternal; // gramos para 'peso', unidades para 'unidad'
  Product(this.id, this.name, this.precio_base, this.unidad_medida,
      this.tipo_venta, this.stockInternal);

  double get stock {
    if (tipo_venta == 'unidad') return stockInternal.toDouble();
    switch (unidad_medida) {
      case 'kg':
        return stockInternal / 1000.0;
      case 'g':
        return stockInternal.toDouble();
      case 'lb':
        return stockInternal / 453.592;
      default:
        return stockInternal.toDouble();
    }
  }

  void set stock(double value) {
    if (tipo_venta == 'unidad') {
      stockInternal = value.toInt();
    } else {
      switch (unidad_medida) {
        case 'kg':
          stockInternal = (value * 1000).round();
          break;
        case 'g':
          stockInternal = value.round();
          break;
        case 'lb':
          stockInternal = (value * 453.592).round();
          break;
        default:
          stockInternal = value.round();
          break;
      }
    }
  }
}

class Client {
  String name;
  String address;
  String phone;
  String email;
  String id;
  String type;
  Client(this.name, this.address, this.phone, this.email, this.id, this.type);
}

class Invoice {
  int number;
  Client client;
  List<SaleItem> items;
  String paymentMethod;
  double total;
  DateTime date;
  Invoice(this.number, this.client, this.items, this.paymentMethod, this.total,
      this.date);
}

class SaleItem {
  String productName;
  double quantity;
  String unit;
  double pricePerUnit;
  SaleItem(this.productName, this.quantity, this.unit, this.pricePerUnit);
}

class Supplier {
  String name;
  String address;
  String phone;
  String email;
  String nit;
  Supplier(this.name, this.address, this.phone, this.email, this.nit);
}

class PurchaseItem {
  String productName;
  double quantity;
  String unit;
  double pricePerUnit;
  PurchaseItem(this.productName, this.quantity, this.unit, this.pricePerUnit);
}

class Purchase {
  int id;
  Supplier supplier;
  List<PurchaseItem> items;
  String description;
  DateTime date;
  Purchase(this.id, this.supplier, this.items, this.description, this.date);

  double get value =>
      items.fold(0, (sum, item) => sum + item.quantity * item.pricePerUnit);
}

class Company {
  String name;
  String resolution;
  String address;
  String nit;
  String phone;
  String email;
  Company(this.name, this.resolution, this.address, this.nit, this.phone,
      this.email);
}

class PaymentMethod {
  String name;
  String type;
  String? account;
  PaymentMethod(this.name, this.type, {this.account});
}
