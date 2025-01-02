import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/budget/views/budget_mobile.dart';
import 'package:timal/pages/budget/views/budget_web.dart';

class BudgetPage extends StatelessWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const BudgetPage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return BudgetWebView(changeLang: changeLang, mobileRouter: mobileRouter);
    } else {
      return BudgetMobileView(
          changeLang: changeLang, mobileRouter: mobileRouter);
    }
  }
}
