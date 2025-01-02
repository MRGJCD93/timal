import 'package:flutter/material.dart';
import 'package:timal/pages/documents/views/documents_mobile.dart';
import 'package:timal/pages/documents/views/documents_web.dart';
import 'package:flutter/foundation.dart';

class DocumentsPage extends StatefulWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const DocumentsPage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  State<DocumentsPage> createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> {
  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return DocumentsWebView(
          changeLang: widget.changeLang, mobileRouter: widget.mobileRouter);
    } else {
      return DocumentsMobileView(
          changeLang: widget.changeLang, mobileRouter: widget.mobileRouter);
    }
  }
}
