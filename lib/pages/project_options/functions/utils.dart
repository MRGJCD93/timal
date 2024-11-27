import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/booking_job/booking_job.dart';
import 'package:timal/pages/budget/budget.dart';
import 'package:timal/pages/chat/chat.dart';
import 'package:timal/pages/documents/documents.dart';
import 'package:timal/pages/workers/workers.dart';
import 'package:timal/pages/calendar/calendar.dart';

Future<void> goToWorkeres(
    BuildContext context, changeLang, mobileRouter) async {
  var screenWidth = MediaQuery.of(context).size.width;
  if (screenWidth > 600 && kIsWeb) {
    mobileRouter(13);
  } else {
    if (context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => WorkersPage(
            changeLang: changeLang,
            mobileRouter: mobileRouter,
          ),
        ),
      );
    }
  }
}

Future<void> goToBookingJob(
    BuildContext context, changeLang, mobileRouter) async {
  var screenWidth = MediaQuery.of(context).size.width;
  if (screenWidth > 600 && kIsWeb) {
    mobileRouter(14);
  } else {
    if (context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BookingJobPage(
            changeLang: changeLang,
            mobileRouter: mobileRouter,
          ),
        ),
      );
    }
  }
}

Future<void> goToBudget(BuildContext context, changeLang, mobileRouter) async {
  var screenWidth = MediaQuery.of(context).size.width;
  if (screenWidth > 600 && kIsWeb) {
    mobileRouter(15);
  } else {
    if (context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BudgetPage(
            changeLang: changeLang,
            mobileRouter: mobileRouter,
          ),
        ),
      );
    }
  }
}

Future<void> goToDocuments(
    BuildContext context, changeLang, mobileRouter) async {
  var screenWidth = MediaQuery.of(context).size.width;
  if (screenWidth > 600 && kIsWeb) {
    mobileRouter(16);
  } else {
    if (context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DocumentsPage(
            changeLang: changeLang,
            mobileRouter: mobileRouter,
          ),
        ),
      );
    }
  }
}

Future<void> goToChat(BuildContext context, changeLang, mobileRouter) async {
  var screenWidth = MediaQuery.of(context).size.width;
  if (screenWidth > 600 && kIsWeb) {
    mobileRouter(17);
  } else {
    if (context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChatPage(
            changeLang: changeLang,
            mobileRouter: mobileRouter,
          ),
        ),
      );
    }
  }
}

Future<void> goToCalendar(
    BuildContext context, changeLang, mobileRouter) async {
  var screenWidth = MediaQuery.of(context).size.width;
  if (screenWidth > 600 && kIsWeb) {
    mobileRouter(19);
  } else {
    if (context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CalendarPage(
            changeLang: changeLang,
            mobileRouter: mobileRouter,
          ),
        ),
      );
    }
  }
}
