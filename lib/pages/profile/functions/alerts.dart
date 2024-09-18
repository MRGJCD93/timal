import 'package:fluid_dialog/fluid_dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';

void langAlert(
  BuildContext context,
  void Function(String) changeLang,
) {
  showDialog(
    context: context,
    builder: (context) => FluidDialog(
      // Set the first page of the dialog.
      rootPage: FluidDialogPage(
        alignment: Alignment.center, //Aligns the dialog to the bottom left.
        builder: (context) => Container(
          margin: const EdgeInsets.symmetric(
            horizontal: 20,
          ),
          height: 300,
          width: kIsWeb ? 300 : double.infinity,
          child: Column(
            children: [
              const SizedBox(
                height: 20,
              ),
              const Text(
                'Select your language',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 24.0,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Text(
                'Escoge tu idioma',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.blueGrey,
                  fontSize: 20.0,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(
                height: 40,
              ),
              ListTile(
                leading: Image.asset(
                  'assets/images/usa.png',
                  width: 30,
                ),
                title: const Text('English'),
                onTap: () {
                  changeLang('en_US');
                  DialogNavigator.of(context).close();
                },
              ),
              ListTile(
                leading: Image.asset(
                  'assets/images/esp.png',
                  width: 30,
                ),
                title: const Text('Español'),
                onTap: () {
                  changeLang('es_ES');
                  DialogNavigator.of(context).close();
                },
              ),
              const SizedBox(
                height: 20,
              ),
            ],
          ),
        ), // This can be any widget.
      ),
    ),
  );
}

void emailRecoveryAlert(
  BuildContext context,
  String title,
  String subtitle,
) {
  QuickAlert.show(
    context: context,
    width: kIsWeb ? 500 : double.infinity,
    type: QuickAlertType.success,
    title: title,
    text: subtitle,
    confirmBtnText: 'OK',
    confirmBtnTextStyle: const TextStyle(
      color: Colors.white,
    ),
    confirmBtnColor: const Color(0xFF163564),
  );
}
