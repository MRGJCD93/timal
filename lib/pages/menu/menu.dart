import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  bool showLoginPage = false;

  @override
  void initState() {
    super.initState();
    loadInitFunction();
  }

  @override
  void dispose() {
    super.dispose();
  }

  loadInitFunction() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool? loginPage = prefs.getBool('loginpage');
    setState(() {
      showLoginPage = loginPage.toString() == 'true' ? true : false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Text('hola'),
    );
  }
}
