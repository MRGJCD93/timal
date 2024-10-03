import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:timal/pages/company_profile/functions/alerts.dart';
import 'package:timal/pages/company_profile/functions/pocketbase.dart';
import 'package:timal/pages/company_profile/functions/utils.dart';

class CompanyProfilePage extends StatefulWidget {
  final String title;
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const CompanyProfilePage({
    super.key,
    required this.title,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  State<CompanyProfilePage> createState() => _CompanyProfilePageState();
}

class _CompanyProfilePageState extends State<CompanyProfilePage> {
  bool loading = true;
  Map<String, String> companyData = {};
  Map<String, String> companyAddressData = {};
  late TextEditingController nameCompanyController;
  late TextEditingController emailCompanyController;
  late TextEditingController phoneCompanyController;
  late TextEditingController addressCompanyController;
  late TextEditingController cityCompanyController;
  late TextEditingController stateCompanyController;
  late TextEditingController countryCompanyController;

  @override
  void initState() {
    super.initState();
    loadInitCompanyProfile();
  }

  Future<void> loadInitCompanyProfile() async {
    if (context.mounted) {
      setState(() {
        loading = true;
      });
    }
    nameCompanyController = TextEditingController();
    emailCompanyController = TextEditingController();
    phoneCompanyController = TextEditingController();
    addressCompanyController = TextEditingController();
    cityCompanyController = TextEditingController();
    stateCompanyController = TextEditingController();
    countryCompanyController = TextEditingController();
    final company = await getCompanyData(
      context,
      widget.changeLang,
    );
    final companyAddress = await getCompanyAddressData(
      // ignore: use_build_context_synchronously
      context,
      widget.changeLang,
      company['id'].toString(),
    );
    nameCompanyController.text = company['name'].toString();
    emailCompanyController.text = company['email'].toString();
    phoneCompanyController.text = company['phone'].toString();
    addressCompanyController.text = companyAddress['address'].toString();
    cityCompanyController.text = companyAddress['city'].toString();
    stateCompanyController.text = companyAddress['state'].toString();
    countryCompanyController.text = companyAddress['country'].toString();
    if (context.mounted) {
      setState(() {
        companyData = company;
        companyAddressData = companyAddress;
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return MultiStreamLanguage(
        screenRoute: const ['company_profile'],
        builder: (c, langdata) => Scaffold(
          body: SafeArea(
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF163564),
                    ),
                  )
                : SingleChildScrollView(
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Column(
                        children: [
                          Container(
                            margin: const EdgeInsets.symmetric(
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                ClipOval(
                                  child: companyData['img'].toString() == ''
                                      ? Image.asset(
                                          'assets/images/profile_pic.png',
                                          height: 100,
                                          width: 100,
                                        )
                                      : FastCachedImage(
                                          url: companyData['img'].toString(),
                                          height: 100,
                                          width: 100,
                                          fit: BoxFit.cover,
                                          fadeInDuration:
                                              const Duration(microseconds: 1),
                                          errorBuilder:
                                              (context, exception, stacktrace) {
                                            return Text(stacktrace.toString());
                                          },
                                          loadingBuilder: (context, progress) {
                                            return Center(
                                              child: SizedBox(
                                                width: 95,
                                                height: 95,
                                                child:
                                                    CircularProgressIndicator(
                                                  color:
                                                      const Color(0xFF64b5f6),
                                                  value: progress
                                                      .progressPercentage.value,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                ),
                                Expanded(
                                  child: ListTile(
                                    title: Text(
                                      companyData['name'].toString(),
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                    subtitle: Text(
                                      companyData['phone'].toString(),
                                    ),
                                    trailing: GestureDetector(
                                      onTap: () async {
                                        if (context.mounted) {
                                          setState(() {
                                            loading = true;
                                          });
                                        }
                                        await editCompany(
                                          context,
                                          companyData['img'].toString(),
                                          nameCompanyController,
                                          emailCompanyController,
                                          phoneCompanyController,
                                          langdata.getValue(
                                              route: ['name_company']),
                                          langdata.getValue(
                                              route: ['email_company']),
                                          langdata.getValue(
                                              route: ['phone_company']),
                                          widget.changeLang,
                                          loadInitCompanyProfile,
                                          langdata.getValue(route: ['saved']),
                                          langdata.getValue(route: [
                                            'profile_company_updated'
                                          ]),
                                          langdata.getValue(
                                              route: ['edit_company_profile']),
                                          langdata.getValue(route: ['save']),
                                        );
                                        if (context.mounted) {
                                          setState(() {
                                            loading = false;
                                          });
                                        }
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(
                                          6,
                                        ),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF163564),
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(
                                              10,
                                            ),
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.edit,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(
                              Icons.business_outlined,
                            ),
                            title: Text(
                              langdata.getValue(route: ['code']),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              companyData['id'].toString(),
                            ),
                            trailing: const Icon(
                              Icons.copy,
                            ),
                            onTap: () {
                              copyFunction(
                                companyData['id'].toString(),
                                context,
                                langdata.getValue(route: ['copy']),
                                companyData['id'].toString(),
                              );
                            },
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.pin_drop_outlined,
                            ),
                            title: Text(
                              langdata.getValue(route: ['address']),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.navigate_next,
                            ),
                            onTap: () async {
                              await editCompanyAddress(
                                context,
                                addressCompanyController,
                                cityCompanyController,
                                stateCompanyController,
                                countryCompanyController,
                                langdata.getValue(route: ['address_company']),
                                langdata.getValue(route: ['city_company']),
                                langdata.getValue(route: ['state_company']),
                                langdata.getValue(route: ['country_company']),
                                widget.changeLang,
                                loadInitCompanyProfile,
                                langdata.getValue(route: ['saved']),
                                langdata.getValue(
                                    route: ['address_company_updated']),
                                langdata
                                    .getValue(route: ['edit_company_address']),
                                companyData['id'].toString(),
                                langdata.getValue(route: ['save']),
                              );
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
        screenRoute: const ['company_profile'],
        builder: (c, langdata) => Scaffold(
          appBar: AppBar(
            backgroundColor:
                loading ? Colors.transparent : const Color(0xFF163564),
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
                      color: Color(0xFF163564),
                    ),
                  )
                : SingleChildScrollView(
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Column(
                        children: [
                          Container(
                            margin: const EdgeInsets.symmetric(
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                ClipOval(
                                  child: companyData['img'].toString() == ''
                                      ? Image.asset(
                                          'assets/images/profile_pic.png',
                                          height: 100,
                                          width: 100,
                                        )
                                      : FastCachedImage(
                                          url: companyData['img'].toString(),
                                          height: 100,
                                          width: 100,
                                          fit: BoxFit.cover,
                                          fadeInDuration:
                                              const Duration(microseconds: 1),
                                          errorBuilder:
                                              (context, exception, stacktrace) {
                                            return Text(stacktrace.toString());
                                          },
                                          loadingBuilder: (context, progress) {
                                            return Center(
                                              child: SizedBox(
                                                width: 95,
                                                height: 95,
                                                child:
                                                    CircularProgressIndicator(
                                                  color:
                                                      const Color(0xFF64b5f6),
                                                  value: progress
                                                      .progressPercentage.value,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                ),
                                Expanded(
                                  child: ListTile(
                                    title: Text(
                                      companyData['name'].toString(),
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                    subtitle: Text(
                                      companyData['phone'].toString(),
                                    ),
                                    trailing: GestureDetector(
                                      onTap: () async {
                                        if (context.mounted) {
                                          setState(() {
                                            loading = true;
                                          });
                                        }
                                        await editCompany(
                                          context,
                                          companyData['img'].toString(),
                                          nameCompanyController,
                                          emailCompanyController,
                                          phoneCompanyController,
                                          langdata.getValue(
                                              route: ['name_company']),
                                          langdata.getValue(
                                              route: ['email_company']),
                                          langdata.getValue(
                                              route: ['phone_company']),
                                          widget.changeLang,
                                          loadInitCompanyProfile,
                                          langdata.getValue(route: ['saved']),
                                          langdata.getValue(route: [
                                            'profile_company_updated'
                                          ]),
                                          langdata.getValue(
                                              route: ['edit_company_profile']),
                                          langdata.getValue(route: ['save']),
                                        );
                                        if (context.mounted) {
                                          setState(() {
                                            loading = false;
                                          });
                                        }
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(
                                          6,
                                        ),
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF163564),
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(
                                              10,
                                            ),
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.edit,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(
                              Icons.business_outlined,
                            ),
                            title: Text(
                              langdata.getValue(route: ['code']),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              companyData['id'].toString(),
                            ),
                            trailing: const Icon(
                              Icons.copy,
                            ),
                            onTap: () {
                              copyFunction(
                                companyData['id'].toString(),
                                context,
                                langdata.getValue(route: ['copy']),
                                companyData['id'].toString(),
                              );
                            },
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.pin_drop_outlined,
                            ),
                            title: Text(
                              langdata.getValue(route: ['address']),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.navigate_next,
                            ),
                            onTap: () async {
                              await editCompanyAddress(
                                context,
                                addressCompanyController,
                                cityCompanyController,
                                stateCompanyController,
                                countryCompanyController,
                                langdata.getValue(route: ['address_company']),
                                langdata.getValue(route: ['city_company']),
                                langdata.getValue(route: ['state_company']),
                                langdata.getValue(route: ['country_company']),
                                widget.changeLang,
                                loadInitCompanyProfile,
                                langdata.getValue(route: ['saved']),
                                langdata.getValue(
                                    route: ['address_company_updated']),
                                langdata
                                    .getValue(route: ['edit_company_address']),
                                companyData['id'].toString(),
                                langdata.getValue(route: ['save']),
                              );
                            },
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.backup_table_outlined,
                            ),
                            title: Text(
                              langdata.getValue(route: ['materials']),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.navigate_next,
                            ),
                            onTap: () {
                              goToMaterials(
                                context,
                                widget.changeLang,
                              );
                            },
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.design_services_outlined,
                            ),
                            title: Text(
                              langdata.getValue(route: ['services']),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.navigate_next,
                            ),
                            onTap: () {
                              goToServices(
                                context,
                                widget.changeLang,
                              );
                            },
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.assignment_outlined,
                            ),
                            title: Text(
                              langdata.getValue(route: ['permissions']),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.navigate_next,
                            ),
                            onTap: () {
                              goToPermissions(
                                context,
                                widget.changeLang,
                              );
                            },
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.person_outline,
                            ),
                            title: Text(
                              langdata.getValue(route: ['workers']),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.navigate_next,
                            ),
                            onTap: () {
                              goToWorkersCompany(
                                context,
                                widget.changeLang,
                                widget.mobileRouter,
                              );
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
