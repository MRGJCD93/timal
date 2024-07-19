import 'package:flutter/material.dart';

String capitalizeFirstLetter(String text) {
  if (text.isEmpty) {
    return text;
  }
  return text[0].toUpperCase() + text.substring(1).toLowerCase();
}

void goToProjectById(BuildContext context, String id) {
  if (context.mounted) {
    print(id);
  }
}
