import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/legal/views/legal_mobile.dart';
import 'package:timal/pages/legal/views/legal_web.dart';

class LegalPage extends StatelessWidget {
  final void Function(int) mobileRouter;
  const LegalPage({
    super.key,
    required this.mobileRouter,
  });

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return LegalWebView(mobileRouter: mobileRouter);
    } else {
      return LegalMobileView(mobileRouter: mobileRouter);
    }
  }
}
