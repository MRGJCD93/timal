import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/calendar/views/calendar_mobile.dart';
import 'package:timal/pages/calendar/views/calendar_web.dart';

class CalendarPage extends StatelessWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;

  const CalendarPage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return CalendarWebView(
          changeLang: changeLang, mobileRouter: mobileRouter);
    } else {
      return CalendarMobileView(
          changeLang: changeLang, mobileRouter: mobileRouter);
    }
  }
}
