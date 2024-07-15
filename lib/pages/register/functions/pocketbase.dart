import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

final pb = PocketBase(dotenv.env['URL'].toString());

bool isValidEmail(String email) {
  // Expresión regular para validar el correo electrónico
  final RegExp emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
  return emailRegex.hasMatch(email);
}

bool isValidLength(String text, int minLength) {
  // Verifica si la longitud del texto está dentro del rango permitido
  return text.length >= minLength;
}

Future<dynamic> registerFunction(
  BuildContext context,
  String user,
  String name,
  String lastname,
  String phone,
  String pass,
  String type,
  String companyId,
) async {
  try {
    final body = <String, dynamic>{
      "email": user.toString(),
      "password": pass.toString(),
      "passwordConfirm": pass.toString(),
      "name": name.toString(),
      "lastname": lastname.toString(),
      "phone": phone.toString(),
      "type": type.toString(),
      "company_id": companyId.toString(),
    };

    final record = await pb.collection('users').create(body: body);

    await pb.collection('users').requestVerification(user.toString());

    return record;
  } catch (e) {
    return 'error';
  }
}
