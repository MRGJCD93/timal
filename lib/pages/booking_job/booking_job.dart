import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/booking_job/views/booking_job_mobile.dart';
import 'package:timal/pages/booking_job/views/booking_job_web.dart';

class BookingJobPage extends StatelessWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const BookingJobPage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return BookingJobWebView(
          changeLang: changeLang, mobileRouter: mobileRouter);
    } else {
      return BookingJobMobileView(
          changeLang: changeLang, mobileRouter: mobileRouter);
    }
  }
}
