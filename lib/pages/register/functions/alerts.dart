import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:timal/pages/login/login.dart';
import 'package:timal/pages/register/functions/pocketbase.dart';

Future<dynamic> registerFunctionAlert(
  dynamic context,
  String user,
  String name,
  String lastname,
  String number,
  String pass,
  String type,
  String companyId,
  bool showCompanyId,
  dynamic langdata,
  void Function(String) changeLang,
) async {
  if (isValidLength(user, 1) &&
      isValidLength(name, 1) &&
      isValidLength(lastname, 1) &&
      isValidLength(number, 1) &&
      isValidLength(pass, 1) &&
      isValidLength(type, 1)) {
    if (isValidEmail(user)) {
      if (isValidLength(pass, 8)) {
        if (showCompanyId) {
          if (isValidLength(companyId, 1)) {
            final res = await registerFunction(
              context,
              user,
              name,
              lastname,
              number,
              pass,
              type,
              companyId,
            );
            //print(res);
            if (res.toString() == 'error') {
              QuickAlert.show(
                // ignore: use_build_context_synchronously
                context: context,
                width: kIsWeb ? 500 : double.infinity,
                type: QuickAlertType.error,
                title: "Error",
                text: langdata.getValue(route: ['pass_error']),
                confirmBtnText: 'OK',
                confirmBtnTextStyle: const TextStyle(
                  color: Colors.white,
                ),
                confirmBtnColor: const Color(0xFF163564),
              );
            } else {
              QuickAlert.show(
                // ignore: use_build_context_synchronously
                context: context,
                width: kIsWeb ? 500 : double.infinity,
                type: QuickAlertType.success,
                title: langdata.getValue(route: ['succes_title']),
                text: langdata.getValue(route: ['succes_subtitle']),
                confirmBtnText: 'OK',
                confirmBtnTextStyle: const TextStyle(
                  color: Colors.white,
                ),
                confirmBtnColor: const Color(0xFF163564),
              );
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => LoginPage(
                    changeLang: changeLang,
                  ),
                ),
              );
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
          registerFunction(
            context,
            user,
            name,
            lastname,
            number,
            pass,
            type,
            companyId,
          );
          QuickAlert.show(
            context: context,
            width: kIsWeb ? 500 : double.infinity,
            type: QuickAlertType.success,
            title: langdata.getValue(route: ['succes_title']),
            text: langdata.getValue(route: ['succes_subtitle']),
            confirmBtnText: 'OK',
            confirmBtnTextStyle: const TextStyle(
              color: Colors.white,
            ),
            confirmBtnColor: const Color(0xFF163564),
          );
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LoginPage(
                changeLang: changeLang,
              ),
            ),
          );
        }
      } else {
        QuickAlert.show(
          // ignore: use_build_context_synchronously
          context: context,
          width: kIsWeb ? 500 : double.infinity,
          type: QuickAlertType.error,
          title: "Error",
          text: langdata.getValue(route: ['companyId_error']),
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
}
