import 'package:flutter/material.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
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
            if (res.toString() == 'error') {
              QuickAlert.show(
                // ignore: use_build_context_synchronously
                context: context,
                type: QuickAlertType.error,
                title: "Error",
                text: langdata.getValue(route: ['pass_error']),
                confirmBtnText: 'OK',
                confirmBtnTextStyle: const TextStyle(
                  color: Colors.black,
                ),
                confirmBtnColor: const Color.fromARGB(245, 251, 200, 139),
              );
            } else {
              QuickAlert.show(
                // ignore: use_build_context_synchronously
                context: context,
                type: QuickAlertType.success,
                title: langdata.getValue(route: ['succes_title']),
                text: langdata.getValue(route: ['succes_subtitle']),
                confirmBtnText: 'OK',
                confirmBtnTextStyle: const TextStyle(
                  color: Colors.black,
                ),
                confirmBtnColor: const Color.fromARGB(245, 251, 200, 139),
              );
            }
          } else {
            QuickAlert.show(
              context: context,
              type: QuickAlertType.error,
              title: 'Error',
              text: langdata.getValue(route: ['fill']),
              confirmBtnText: 'OK',
              confirmBtnTextStyle: const TextStyle(
                color: Colors.black,
              ),
              confirmBtnColor: const Color.fromARGB(245, 251, 200, 139),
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
            type: QuickAlertType.success,
            title: langdata.getValue(route: ['succes_title']),
            text: langdata.getValue(route: ['succes_subtitle']),
            confirmBtnText: 'OK',
            confirmBtnTextStyle: const TextStyle(
              color: Colors.black,
            ),
            confirmBtnColor: const Color.fromARGB(245, 251, 200, 139),
          );
        }
      } else {
        QuickAlert.show(
          // ignore: use_build_context_synchronously
          context: context,
          type: QuickAlertType.error,
          title: "Error",
          text: langdata.getValue(route: ['companyId_error']),
          confirmBtnText: 'OK',
          confirmBtnTextStyle: const TextStyle(
            color: Colors.black,
          ),
          confirmBtnColor: const Color.fromARGB(245, 251, 200, 139),
        );
      }
    } else {
      QuickAlert.show(
        context: context,
        type: QuickAlertType.error,
        title: 'Error',
        text: langdata.getValue(route: ['error_email']),
        confirmBtnText: 'OK',
        confirmBtnTextStyle: const TextStyle(
          color: Colors.black,
        ),
        confirmBtnColor: const Color.fromARGB(245, 251, 200, 139),
      );
    }
  } else {
    QuickAlert.show(
      context: context,
      type: QuickAlertType.error,
      title: 'Error',
      text: langdata.getValue(route: ['fill']),
      confirmBtnText: 'OK',
      confirmBtnTextStyle: const TextStyle(
        color: Colors.black,
      ),
      confirmBtnColor: const Color.fromARGB(245, 251, 200, 139),
    );
  }
}
