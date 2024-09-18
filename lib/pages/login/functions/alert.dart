import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/login/functions/pocketbase.dart';
import 'package:timal/pages/menu/menu.dart';

void forgotFunctionAlert(
  dynamic context,
  dynamic langdata,
) {
  String emailRecovery = '';
  QuickAlert.show(
    context: context,
    width: kIsWeb ? 500 : double.infinity,
    type: QuickAlertType.warning,
    barrierDismissible: true,
    confirmBtnText: langdata.getValue(route: ['save']),
    confirmBtnTextStyle: const TextStyle(
      color: Colors.white,
    ),
    confirmBtnColor: const Color(0xFF163564),
    title: langdata.getValue(route: ['email']),
    text: '',
    widget: TextFormField(
      decoration: InputDecoration(
        alignLabelWithHint: true,
        hintText: langdata.getValue(route: ['email_alert']),
        prefixIcon: const Icon(
          Icons.email,
        ),
      ),
      textInputAction: TextInputAction.next,
      keyboardType: TextInputType.phone,
      onChanged: (value) => {
        emailRecovery = value,
      },
    ),
    onConfirmBtnTap: () async {
      if (emailRecovery.length < 5) {
        await QuickAlert.show(
          context: context,
          width: kIsWeb ? 500 : double.infinity,
          type: QuickAlertType.error,
          text: langdata.getValue(route: ['error_email']),
          confirmBtnText: 'OK',
          confirmBtnTextStyle: const TextStyle(
            color: Colors.white,
          ),
          confirmBtnColor: const Color(0xFF163564),
        );
        return;
      } else {
        recoveryPass(emailRecovery);
      }
      Navigator.pop(context);
      await Future.delayed(const Duration(milliseconds: 1000));
      await QuickAlert.show(
        // ignore: use_build_context_synchronously
        context: context,
        width: kIsWeb ? 500 : double.infinity,
        type: QuickAlertType.success,
        text: langdata.getValue(route: ['response_email']),
        confirmBtnText: 'OK',
        confirmBtnTextStyle: const TextStyle(
          color: Colors.white,
        ),
        confirmBtnColor: const Color(0xFF163564),
      );
    },
  );
}

Future<void> loginFunctionAlert(
  String user,
  String pass,
  dynamic context,
  dynamic langdata,
  void Function(String) changeLang,
) async {
  if (isValidEmail(user)) {
    if (isValidLength(pass, 1) && isValidLength(user, 1)) {
      final res = await loginFunction(
        user,
        pass,
      );
      if (res.toString() == 'error') {
        QuickAlert.show(
          // ignore: use_build_context_synchronously
          context: context,
          width: kIsWeb ? 500 : double.infinity,
          type: QuickAlertType.error,
          title: "Error",
          text: langdata.getValue(route: ['wrong']),
          confirmBtnText: 'OK',
          confirmBtnTextStyle: const TextStyle(
            color: Colors.white,
          ),
          confirmBtnColor: const Color(0xFF163564),
        );
      } else {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final bool? loginPage = prefs.getBool('loginpage');
        if (loginPage.toString() == 'true') {
          //
          Navigator.pushAndRemoveUntil(
            // ignore: use_build_context_synchronously
            context,
            MaterialPageRoute(
              builder: (context) => MenuPage(
                changeLang: changeLang,
              ),
            ),
            (Route<dynamic> route) => false,
          );
          //
        } else {
          QuickAlert.show(
            // ignore: use_build_context_synchronously
            context: context,
            width: kIsWeb ? 500 : double.infinity,
            type: QuickAlertType.error,
            title: "Error",
            text: langdata.getValue(route: ['error']),
            confirmBtnText: 'OK',
            confirmBtnTextStyle: const TextStyle(
              color: Colors.white,
            ),
            confirmBtnColor: const Color(0xFF163564),
          );
        }
      }
    } else {
      QuickAlert.show(
        context: context,
        width: kIsWeb ? 500 : double.infinity,
        type: QuickAlertType.error,
        title: 'Error',
        text: langdata.getValue(route: ['fill']),
        confirmBtnText: 'OK',
        confirmBtnTextStyle: const TextStyle(
          color: Colors.white,
        ),
        confirmBtnColor: const Color(0xFF163564),
      );
    }
  } else {
    QuickAlert.show(
      context: context,
      width: kIsWeb ? 500 : double.infinity,
      type: QuickAlertType.error,
      title: 'Error',
      text: langdata.getValue(route: ['error_email']),
      confirmBtnText: 'OK',
      confirmBtnTextStyle: const TextStyle(
        color: Colors.white,
      ),
      confirmBtnColor: const Color(0xFF163564),
    );
  }
}
