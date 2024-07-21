import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';

class CompanyProfilePage extends StatefulWidget {
  final String title;
  const CompanyProfilePage({super.key, required this.title});

  @override
  State<CompanyProfilePage> createState() => _CompanyProfilePageState();
}

class _CompanyProfilePageState extends State<CompanyProfilePage> {
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadInitCompanyProfile();
  }

  Future<void> loadInitCompanyProfile() async {
    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return MultiStreamLanguage(
        screenRoute: const ['company_profile'],
        builder: (c, langdata) => Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            title: Text(
              widget.title,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            leading: Container(),
          ),
          body: SafeArea(
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Colors.blue,
                    ),
                  )
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        Text('data'),
                      ],
                    ),
                  ),
          ),
        ),
      );
    } else {
      return MultiStreamLanguage(
        screenRoute: const ['company_profile'],
        builder: (c, langdata) => Scaffold(
          appBar: AppBar(
            backgroundColor: loading ? Colors.transparent : Colors.black,
            title: Text(
              widget.title,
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
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Colors.blue,
                    ),
                  )
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        Text('data'),
                      ],
                    ),
                  ),
          ),
        ),
      );
    }
  }
}
