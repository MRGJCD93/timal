import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/workers/workers.dart';

Future<void> goToWorkeres(
    BuildContext context, changeLang, mobileRouter) async {
  if (kIsWeb) {
    mobileRouter(10);
  } else {
    if (context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => WorkersPage(
            changeLang: changeLang,
          ),
        ),
      );
    }
  }
}

Future<void> goToBookingJob(
    BuildContext context, changeLang, mobileRouter) async {
  if (context.mounted) {
    if (kDebugMode) {
      print('goto');
    }
    /* Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProjectOptionsPage(
            changeLang: changeLang,
          ),
        ),
      ); */
  }
}

Future<void> goToBudget(BuildContext context, changeLang, mobileRouter) async {
  if (context.mounted) {
    if (kDebugMode) {
      print('goto');
    }
    /* Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProjectOptionsPage(
            changeLang: changeLang,
          ),
        ),
      ); */
  }
}

Future<void> goToDocuments(
    BuildContext context, changeLang, mobileRouter) async {
  if (context.mounted) {
    if (kDebugMode) {
      print('goto');
    }
    /* Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProjectOptionsPage(
            changeLang: changeLang,
          ),
        ),
      ); */
  }
}

Future<void> goToChat(BuildContext context, changeLang, mobileRouter) async {
  if (context.mounted) {
    if (kDebugMode) {
      print('goto');
    }
    /* Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProjectOptionsPage(
            changeLang: changeLang,
          ),
        ),
      ); */
  }
}
