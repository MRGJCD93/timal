import 'package:easy_url_launcher/easy_url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';

class LegalWebView extends StatefulWidget {
  final void Function(int) mobileRouter;
  const LegalWebView({
    super.key,
    required this.mobileRouter,
  });

  @override
  State<LegalWebView> createState() => _LegalWebViewState();
}

class _LegalWebViewState extends State<LegalWebView> {
  @override
  Widget build(BuildContext context) {
    return MultiStreamLanguage(
      screenRoute: const ['profile'],
      builder: (c, langdata) => Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: Text(
            langdata.getValue(route: ['legal']),
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          leading: InkWell(
            borderRadius: const BorderRadius.all(
              Radius.circular(
                4,
              ),
            ),
            onTap: () {
              widget.mobileRouter(4);
            },
            child: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.black,
            ),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Container(
              margin: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.document_scanner,
                    ),
                    title: Text(
                      langdata.getValue(route: ['terms']),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.navigate_next,
                    ),
                    onTap: () async {
                      await EasyLauncher.url(
                          url:
                              "https://timaljob.com/index.php/terms-and-conditions-of-use/");
                    },
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.privacy_tip,
                    ),
                    title: Text(
                      langdata.getValue(route: ['privacity']),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.navigate_next,
                    ),
                    onTap: () async {
                      await EasyLauncher.url(
                          url:
                              "https://timaljob.com/index.php/timal-jobs-privacy-policy/");
                    },
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.no_accounts_rounded,
                    ),
                    title: Text(
                      langdata.getValue(route: ['delete_account']),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.navigate_next,
                    ),
                    onTap: () async {
                      await EasyLauncher.url(
                          url: "https://timaljob.com/index.php/delete-acount/");
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
