import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:timal/pages/notifications/views/notifications_mobile.dart';
import 'package:timal/pages/notifications/views/notifications_web.dart';

final pb = PocketBase("https://api.timaljob.com");

class NotificationsPage extends StatelessWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const NotificationsPage(
      {super.key, required this.changeLang, required this.mobileRouter});

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return NotificationsWebView(
          changeLang: changeLang, mobileRouter: mobileRouter);
    } else {
      return NotificationsMobileView(
          changeLang: changeLang, mobileRouter: mobileRouter);
    }
  }
}
