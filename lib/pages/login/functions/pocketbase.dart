import 'package:flutter/foundation.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:shared_preferences/shared_preferences.dart';

final pb = PocketBase("https://api.timaljob.com");

bool isValidEmail(String email) {
  // Expresión regular para validar el correo electrónico
  final RegExp emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
  return emailRegex.hasMatch(email);
}

bool isValidLength(String text, int minLength) {
  // Verifica si la longitud del texto está dentro del rango permitido
  return text.length >= minLength;
}

Future<dynamic> loginFunction(String user, String pass) async {
  try {
    final dynamic authData = await pb.collection('users').authWithPassword(
          user,
          pass,
        );

    final datalogin = authData.toJson();
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setBool('loginpage', true);
    await prefs.setString('token', pb.authStore.token);
    await prefs.setString('model', pb.authStore.model.id);
    await prefs.setString('email', user);
    await prefs.setString('type', datalogin['record']['type']);
    await prefs.setString('name', datalogin['record']['name']);
    await prefs.setString('lastname', datalogin['record']['lastname']);
    await prefs.setString('companyId', datalogin['record']['company_id']);

    if (!kIsWeb) {
      await OneSignal.User.addTagWithKey('email', user);
      await OneSignal.login(user);
    }

    return authData;
  } catch (e) {
    return 'error';
  }
}

Future<void> recoveryPass(String user) async {
  await pb.collection('users').requestPasswordReset(user);
}
