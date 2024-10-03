import 'package:clipboard/clipboard.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:timal/pages/company_profile/functions/alerts.dart';
import 'package:timal/pages/company_workers/company_workers.dart';
import 'package:timal/pages/materials/materials.dart';
import 'package:timal/pages/permissions/permissions.dart';
import 'package:timal/pages/services/services.dart';

String capitalizeFirstLetter(String text) {
  if (text.isEmpty) {
    return text;
  }
  return text[0].toUpperCase() + text.substring(1).toLowerCase();
}

void copyFunction(
  String text,
  BuildContext context,
  String title,
  String subtitle,
) {
  if (text.isNotEmpty) {
    FlutterClipboard.copy(text).then(
      (value) => {
        // ignore: use_build_context_synchronously
        successAlert(context, title, subtitle),
      },
    );
  }
}

void goToMaterials(
  BuildContext context,
  void Function(String) changeLang,
) {
  if (context.mounted) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MaterialsPage(
          changeLang: changeLang,
        ),
      ),
    );
  }
}

void goToServices(
  BuildContext context,
  void Function(String) changeLang,
) {
  if (context.mounted) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ServicesPage(
          changeLang: changeLang,
        ),
      ),
    );
  }
}

void goToPermissions(
  BuildContext context,
  void Function(String) changeLang,
) {
  if (context.mounted) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PermissionsPage(
          changeLang: changeLang,
        ),
      ),
    );
  }
}

void goToWorkersCompany(
  BuildContext context,
  void Function(String) changeLang,
  void Function(int) mobileRouter,
) {
  if (context.mounted) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CompanyWorkersPage(
          changeLang: changeLang,
          mobileRouter: mobileRouter,
        ),
      ),
    );
  }
}

Future<dynamic> selectImage() async {
  final ImagePicker picker = ImagePicker();
  final XFile? image = await picker.pickImage(source: ImageSource.gallery);
  if (image == null) {
    debugPrint('No se seleccionó ningún archivo.');
    return;
  }
  return image;
}
