import 'package:flutter/material.dart';
import '../widgets/menu_item.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sistema de Inventario')),
      drawer: Drawer(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0D47A1), Color(0xFF4FC3F7)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF0D47A1).withOpacity(0.9),
                      Color(0xFF4FC3F7).withOpacity(0.9)
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.store, size: 40, color: Colors.white),
                    SizedBox(height: 10),
                    Text('Menú',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              MenuItem(
                icon: Icons.inventory_2,
                title: 'Productos',
                route: '/products',
              ),
              MenuItem(
                icon: Icons.people,
                title: 'Clientes',
                route: '/clients',
              ),
              MenuItem(
                icon: Icons.receipt,
                title: 'Facturas',
                route: '/invoices',
              ),
              MenuItem(
                icon: Icons.business,
                title: 'Proveedores',
                route: '/suppliers',
              ),
              MenuItem(
                icon: Icons.shopping_cart,
                title: 'Compras',
                route: '/purchases',
              ),
              MenuItem(
                icon: Icons.account_balance,
                title: 'Contabilidad',
                route: '/accounting',
              ),
              MenuItem(
                icon: Icons.payment,
                title: 'Formas de Pago',
                route: '/payment_methods',
              ),
              MenuItem(
                icon: Icons.bar_chart,
                title: 'Reportes',
                route: '/reports',
              ),
              MenuItem(
                icon: Icons.settings,
                title: 'Configuración',
                route: '/settings',
              ),
              MenuItem(
                icon: Icons.logout,
                title: 'Cerrar Sesión',
                route: '/login',
                isLogout: true,
              ),
            ],
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D47A1), Color(0xFF4FC3F7)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Bienvenido al Sistema de Inventario',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0D47A1)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
