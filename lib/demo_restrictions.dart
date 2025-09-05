import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';
import 'package:flutter/services.dart';

class DemoRestrictions {
  static const String _installKey = 'install_timestamp';
  static const String _deviceIdKey = 'device_id';
  static const int _demoDays = 2;

  // Check if the app is still within the demo period and valid installation
  static Future<bool> isDemoValid(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final deviceInfo = DeviceInfoPlugin();
    String? storedDeviceId = prefs.getString(_deviceIdKey);
    String currentDeviceId;

    // Get device ID
    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        currentDeviceId = androidInfo.id; // Unique device ID
      } else {
        // Handle other platforms (iOS, etc.) if needed
        currentDeviceId = 'unknown';
      }
    } catch (e) {
      currentDeviceId = 'error';
    }

    // Check if device ID matches (prevents running on different device)
    if (storedDeviceId != null && storedDeviceId != currentDeviceId) {
      _showInvalidDeviceDialog(context);
      return false;
    }

    // Store device ID if not already stored
    if (storedDeviceId == null) {
      await prefs.setString(_deviceIdKey, currentDeviceId);
    }

    // Check installation timestamp
    int? installTimestamp = prefs.getInt(_installKey);
    if (installTimestamp == null) {
      // First run, store current timestamp
      installTimestamp = DateTime.now().millisecondsSinceEpoch;
      await prefs.setInt(_installKey, installTimestamp);
    }

    // Check if demo period has expired
    final now = DateTime.now().millisecondsSinceEpoch;
    final daysPassed = (now - installTimestamp) / (1000 * 60 * 60 * 24);
    if (daysPassed > _demoDays) {
      _showDemoExpiredDialog(context);
      return false;
    }

    return true;
  }

  // Show dialog for invalid device
  static void _showInvalidDeviceDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Instalación no válida'),
        content: Text(
            'Esta aplicación solo puede ejecutarse en el dispositivo donde se instaló originalmente.'),
        actions: [
          TextButton(
            onPressed: () => SystemNavigator.pop(), // Exit app
            child: Text('Salir'),
          ),
        ],
      ),
    );
  }

  // Show dialog for demo expiration
  static void _showDemoExpiredDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Período de demostración finalizado'),
        content: Text(
            'La versión de demostración ha expirado después de $_demoDays días. Por favor, adquira la versión completa.'),
        actions: [
          TextButton(
            onPressed: () => SystemNavigator.pop(), // Exit app
            child: Text('Salir'),
          ),
        ],
      ),
    );
  }
}
