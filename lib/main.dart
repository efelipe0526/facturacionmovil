import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/products_screen.dart';
import 'screens/clients_screen.dart';
import 'screens/invoices_screen.dart';
import 'screens/suppliers_screen.dart';
import 'screens/purchases_screen.dart';
import 'screens/accounting_screen.dart';
import 'screens/payment_methods_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/settings_screen.dart';
import 'demo_restrictions.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventory App',
      theme: ThemeData(
        colorScheme: ColorScheme.light(
          primary: Color(0xFF0D47A1),
          secondary: Color(0xFF4FC3F7),
        ),
        scaffoldBackgroundColor: Colors.grey[100],
        appBarTheme: AppBarTheme(
          backgroundColor: Color(0xFF0D47A1),
          foregroundColor: Colors.white,
          elevation: 4,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF0D47A1),
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 24),
          ),
        ),
        textTheme: TextTheme(
          bodyLarge: TextStyle(color: Colors.black87),
          bodyMedium: TextStyle(color: Colors.black54),
          headlineSmall:
              TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        cardTheme: CardThemeData(
          elevation: 4,
          margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      home: FutureBuilder<bool>(
        future: DemoRestrictions.isDemoValid(context),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasData && snapshot.data == true) {
            return LoginScreen();
          }
          // If demo is invalid or expired, the dialog is shown in DemoRestrictions
          return Container(); // Empty container, app will exit via dialog
        },
      ),
      routes: {
        '/login': (context) => LoginScreen(),
        '/home': (context) => HomeScreen(),
        '/products': (context) => ProductsScreen(),
        '/clients': (context) => ClientsScreen(),
        '/invoices': (context) => InvoicesScreen(),
        '/suppliers': (context) => SuppliersScreen(),
        '/purchases': (context) => PurchasesScreen(),
        '/accounting': (context) => AccountingScreen(),
        '/payment_methods': (context) => PaymentMethodsScreen(),
        '/reports': (context) => ReportsScreen(),
        '/settings': (context) => SettingsScreen(),
      },
    );
  }
}
