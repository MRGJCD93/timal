import 'package:easy_url_launcher/easy_url_launcher.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';

class LegalPage extends StatefulWidget {
  final void Function(int) mobileRouter;
  const LegalPage({
    super.key,
    required this.mobileRouter,
  });

  @override
  State<LegalPage> createState() => _LegalPageState();
}

class _LegalPageState extends State<LegalPage> {
  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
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
                widget.mobileRouter(3);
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
                            url:
                                "https://timaljob.com/index.php/delete-acount/");
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      return MultiStreamLanguage(
        screenRoute: const ['profile'],
        builder: (c, langdata) => Scaffold(
          appBar: AppBar(
            backgroundColor: const Color(0xFF163564),
            title: Text(
              langdata.getValue(route: ['legal']),
              style: const TextStyle(
                color: Colors.white,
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
                Navigator.pop(context);
              },
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.white,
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
                            url:
                                "https://timaljob.com/index.php/delete-acount/");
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
}
