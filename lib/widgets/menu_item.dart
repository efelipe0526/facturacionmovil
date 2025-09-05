import 'package:flutter/material.dart';

class MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String route;
  final bool isLogout;

  MenuItem({
    required this.icon,
    required this.title,
    required this.route,
    this.isLogout = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, size: 30, color: Color(0xFF4FC3F7)),
        title: Text(title,
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Color(0xFF0D47A1))),
        tileColor: Colors.white.withOpacity(0.9),
        onTap: () {
          if (isLogout) {
            Navigator.pushNamedAndRemoveUntil(context, route, (route) => false);
          } else {
            Navigator.pushNamed(context, route);
          }
        },
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        hoverColor: Color(0xFF4FC3F7).withOpacity(0.2),
      ),
    );
  }
}
