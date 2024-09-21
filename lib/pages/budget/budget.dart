// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/budget/functions/alerts.dart';
import 'package:timal/pages/budget/functions/pocketbase.dart';
import 'package:timal/pages/projects/functions/pocketbase.dart';
import 'package:timal/pages/projects/functions/utils.dart';

class BudgetPage extends StatefulWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const BudgetPage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  bool loading = true;
  List<dynamic> budget = [];
  String project = '';
  String userType = '';
  String companyId = '';
  List<String> materials = [''];
  List<String> materialsId = [''];
  dynamic total = 0;

  @override
  void initState() {
    super.initState();
    loadBudget();
  }

  Future<void> loadBudget() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? projectId = prefs.getString('projectId');
    final String? companyIdget = prefs.getString('companyId');
    Map<String, dynamic> user = await getUserData(context, widget.changeLang);
    final List<dynamic> materialsAvalible = await getMaterialsAvailable(
      context,
      widget.changeLang,
      companyIdget.toString(),
    );
    materials = [''];
    materialsId = [''];
    for (var i = 0; i < materialsAvalible.length; i++) {
      final dynamic item = materialsAvalible[i].toJson();
      materialsId.add(item['id']);
      materials
          .add("${item['ref_code']} - ${capitalizeFirstLetter(item['name'])}");
    }
    final List<dynamic> resBudget = await getBudget(
      context,
      widget.changeLang,
      projectId.toString(),
    );
    dynamic restotal = 0;
    for (var i = 0; i < resBudget.length; i++) {
      final item = resBudget[i].toJson();
      dynamic price = item['expand']['material']['price'] * item['amount'];
      restotal += price;
    }
    if (context.mounted) {
      setState(() {
        total = restotal;
        budget = resBudget;
        userType = user['type'];
        project = projectId.toString();
        companyId = companyIdget.toString();
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return MultiStreamLanguage(
        screenRoute: const ['budget'],
        builder: (c, langdata) => Scaffold(
          appBar: AppBar(
            backgroundColor: loading ? Colors.transparent : Colors.white,
            title: Text(
              langdata.getValue(route: ['title']),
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
                widget.mobileRouter(10);
              },
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.black,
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
                      child: budget.isEmpty
                          ? Container(
                              margin: const EdgeInsets.only(
                                top: 20,
                              ),
                              child: Center(
                                child: Image.asset(
                                  'assets/images/empty_folder.png',
                                  height: 300,
                                  width: 300,
                                  opacity: const AlwaysStoppedAnimation(
                                    0.1,
                                  ),
                                ),
                              ),
                            )
                          : Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      langdata.getValue(route: ['product']),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      langdata.getValue(route: ['price']),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(
                                  color: Colors.black,
                                ),
                                Column(
                                  children: budget.map((itemElement) {
                                    final item = itemElement.toJson();
                                    dynamic price = item['expand']['material']
                                            ['price'] *
                                        item['amount'];
                                    //total += price;
                                    return Container(
                                      margin: const EdgeInsets.symmetric(
                                        vertical: 3,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              userType == 'company'
                                                  ? InkWell(
                                                      child: const Icon(
                                                        Icons.delete,
                                                        color: Colors.red,
                                                      ),
                                                      onTap: () {
                                                        deleteBudget(
                                                          context,
                                                          widget.changeLang,
                                                          loadBudget,
                                                          langdata.getValue(
                                                              route: [
                                                                'are_you_sure'
                                                              ]),
                                                          langdata.getValue(
                                                              route: [
                                                                'deleted'
                                                              ]),
                                                          langdata.getValue(
                                                              route: [
                                                                'material_removed'
                                                              ]),
                                                          langdata.getValue(
                                                              route: ['yes']),
                                                          langdata.getValue(
                                                              route: ['no']),
                                                          item['id'],
                                                        );
                                                      },
                                                    )
                                                  : Container(),
                                              const SizedBox(
                                                width: 4,
                                              ),
                                              Text(
                                                  "${item['expand']['material']['ref_code']} - ${capitalizeFirstLetter(item['expand']['material']['name'])}(x${item['amount']})"),
                                            ],
                                          ),
                                          Text(
                                            "${price.toString()} \$",
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                                const Divider(
                                  color: Colors.black,
                                ),
                                Container(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  width: double.infinity,
                                  child: Text(
                                    textAlign: TextAlign.end,
                                    "${langdata.getValue(route: [
                                          'total'
                                        ])}: ${total.toString()} \$",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          floatingActionButton: userType == 'company'
              ? FloatingActionButton(
                  onPressed: () {
                    addNewBudget(
                      context,
                      widget.changeLang,
                      loadBudget,
                      widget.mobileRouter,
                      'Saved',
                      'Material added',
                      'Add material',
                      project,
                      'Save',
                      'Add new material',
                      'Select a material',
                      'Quantity',
                      selectedOption: materials,
                      selectedOptionId: materialsId,
                    );
                  },
                  backgroundColor: const Color(0xFF163564),
                  child: const Icon(
                    Icons.add,
                    color: Colors.white,
                  ),
                )
              : Container(),
        ),
      );
    } else {
      return MultiStreamLanguage(
        screenRoute: const ['budget'],
        builder: (c, langdata) => Scaffold(
          appBar: AppBar(
            backgroundColor:
                loading ? Colors.transparent : const Color(0xFF163564),
            title: Text(
              langdata.getValue(route: ['title']),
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
                      child: budget.isEmpty
                          ? Container(
                              margin: const EdgeInsets.only(
                                top: 20,
                              ),
                              child: Center(
                                child: Image.asset(
                                  'assets/images/empty_folder.png',
                                  height: 300,
                                  width: 300,
                                  opacity: const AlwaysStoppedAnimation(
                                    0.1,
                                  ),
                                ),
                              ),
                            )
                          : Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      langdata.getValue(route: ['product']),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      langdata.getValue(route: ['price']),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(
                                  color: Colors.black,
                                ),
                                Column(
                                  children: budget.map((itemElement) {
                                    final item = itemElement.toJson();
                                    dynamic price = item['expand']['material']
                                            ['price'] *
                                        item['amount'];
                                    //total += price;
                                    return Container(
                                      margin: const EdgeInsets.symmetric(
                                        vertical: 3,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              userType == 'company'
                                                  ? InkWell(
                                                      child: const Icon(
                                                        Icons.delete,
                                                        color: Colors.red,
                                                      ),
                                                      onTap: () {
                                                        deleteBudget(
                                                          context,
                                                          widget.changeLang,
                                                          loadBudget,
                                                          langdata.getValue(
                                                              route: [
                                                                'are_you_sure'
                                                              ]),
                                                          langdata.getValue(
                                                              route: [
                                                                'deleted'
                                                              ]),
                                                          langdata.getValue(
                                                              route: [
                                                                'material_removed'
                                                              ]),
                                                          langdata.getValue(
                                                              route: ['yes']),
                                                          langdata.getValue(
                                                              route: ['no']),
                                                          item['id'],
                                                        );
                                                      },
                                                    )
                                                  : Container(),
                                              const SizedBox(
                                                width: 4,
                                              ),
                                              Text(
                                                  "${item['expand']['material']['ref_code']} - ${capitalizeFirstLetter(item['expand']['material']['name'])}(x${item['amount']})"),
                                            ],
                                          ),
                                          Text(
                                            "${price.toString()} \$",
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                                const Divider(
                                  color: Colors.black,
                                ),
                                Container(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  width: double.infinity,
                                  child: Text(
                                    textAlign: TextAlign.end,
                                    "${langdata.getValue(route: [
                                          'total'
                                        ])}: ${total.toString()} \$",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          floatingActionButton: userType == 'company'
              ? FloatingActionButton(
                  onPressed: () {
                    addNewBudget(
                      context,
                      widget.changeLang,
                      loadBudget,
                      widget.mobileRouter,
                      'Saved',
                      'Material added',
                      'Add material',
                      project,
                      'Save',
                      'Add new material',
                      'Select a material',
                      'Quantity',
                      selectedOption: materials,
                      selectedOptionId: materialsId,
                    );
                  },
                  backgroundColor: const Color(0xFF163564),
                  child: const Icon(
                    Icons.add,
                    color: Colors.white,
                  ),
                )
              : Container(),
        ),
      );
    }
  }
}
