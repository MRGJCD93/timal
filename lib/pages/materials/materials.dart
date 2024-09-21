// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:timal/pages/company_profile/functions/pocketbase.dart';
import 'package:timal/pages/materials/functions/alerts.dart';
import 'package:timal/pages/materials/functions/pocketbase.dart';
import 'package:timal/pages/materials/functions/utils.dart';

class MaterialsPage extends StatefulWidget {
  final void Function(String) changeLang;
  const MaterialsPage({
    super.key,
    required this.changeLang,
  });

  @override
  State<MaterialsPage> createState() => _MaterialsPageState();
}

class _MaterialsPageState extends State<MaterialsPage> {
  bool loading = true;
  final TextEditingController newRefCodeController = TextEditingController();
  final TextEditingController newMetricController = TextEditingController();
  final TextEditingController newNameController = TextEditingController();
  final TextEditingController newBrandController = TextEditingController();
  final TextEditingController newDescriptionController =
      TextEditingController();
  final TextEditingController newPriceController = TextEditingController();
  Map<String, String> companyData = {};
  List<dynamic> materials = [];

  @override
  void initState() {
    super.initState();
    loadInitMaterials();
  }

  Future<void> loadInitMaterials() async {
    if (context.mounted) {
      setState(() {
        loading = true;
      });
    }
    final company = await getCompanyData(
      context,
      widget.changeLang,
    );
    final responseMaterials = await getMaterials(
      context,
      widget.changeLang,
      company['id'].toString(),
    );
    newRefCodeController.clear();
    newMetricController.clear();
    newNameController.clear();
    newBrandController.clear();
    newDescriptionController.clear();
    newPriceController.clear();
    if (context.mounted) {
      setState(() {
        companyData = company;
        materials = responseMaterials;
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return MultiStreamLanguage(
        screenRoute: const ['materials'],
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
                        horizontal: 100,
                        vertical: 10,
                      ),
                      child: materials.isEmpty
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
                              children: materials.map((itemElement) {
                                final item = itemElement.toJson();
                                return SizedBox(
                                  child: Column(
                                    children: [
                                      ListTile(
                                        leading: Text(
                                          item['ref_code'],
                                        ),
                                        title: Text(
                                          capitalizeFirstLetter(item['name']),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        subtitle: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "${langdata.getValue(route: [
                                                    'brand'
                                                  ])}: ${capitalizeFirstLetter(item['brand'])}",
                                            ),
                                            Text(
                                              "${langdata.getValue(route: [
                                                    'description'
                                                  ])}: ${capitalizeFirstLetter(item['description'])}",
                                            ),
                                          ],
                                        ),
                                        trailing: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              "\$${item['price']} USD",
                                            ),
                                            Text(
                                              capitalizeFirstLetter(
                                                  item['metric_unit']),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          ElevatedButton.icon(
                                            onPressed: () {
                                              newRefCodeController.text =
                                                  item['ref_code'];
                                              newMetricController.text =
                                                  item['metric_unit'];
                                              newNameController.text =
                                                  item['name'];
                                              newBrandController.text =
                                                  item['brand'];
                                              newDescriptionController.text =
                                                  item['description'];
                                              newPriceController.text =
                                                  item['price'].toString();
                                              editMaterial(
                                                context,
                                                newRefCodeController,
                                                newMetricController,
                                                newNameController,
                                                newBrandController,
                                                newDescriptionController,
                                                newPriceController,
                                                langdata.getValue(
                                                    route: ['reference_code']),
                                                langdata.getValue(
                                                    route: ['metric_unid']),
                                                langdata.getValue(
                                                    route: ['material_name']),
                                                langdata.getValue(
                                                    route: ['material_brand']),
                                                langdata.getValue(route: [
                                                  'material_description'
                                                ]),
                                                langdata.getValue(
                                                    route: ['material_price']),
                                                widget.changeLang,
                                                loadInitMaterials,
                                                langdata.getValue(
                                                    route: ['updated']),
                                                langdata.getValue(route: [
                                                  'material_updated'
                                                ]),
                                                langdata.getValue(
                                                    route: ['update_material']),
                                                companyData['id'].toString(),
                                                langdata
                                                    .getValue(route: ['save']),
                                                item['id'],
                                              );
                                            },
                                            icon: const Icon(
                                              Icons.edit,
                                              color: Color(0xFF163564),
                                            ),
                                            label: Container(
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 5),
                                              width: 100,
                                              child: const Text(
                                                'Edit', // Puedes cambiar este texto según sea necesario.
                                                style: TextStyle(
                                                    color: Color(0xFF163564)),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(
                                            width: 20,
                                          ),
                                          ElevatedButton.icon(
                                            onPressed: () {
                                              deleteMaterial(
                                                context,
                                                widget.changeLang,
                                                loadInitMaterials,
                                                langdata.getValue(
                                                    route: ['are_you_sure']),
                                                langdata.getValue(
                                                    route: ['deleted']),
                                                langdata.getValue(route: [
                                                  'material_deleted'
                                                ]),
                                                langdata
                                                    .getValue(route: ['yes']),
                                                langdata
                                                    .getValue(route: ['no']),
                                                item['id'],
                                              );
                                            },
                                            icon: const Icon(
                                              Icons.delete_forever,
                                              color: Colors.red,
                                            ),
                                            label: Container(
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 5),
                                              width: 100,
                                              child: const Text(
                                                'Delete', // Puedes cambiar este texto según sea necesario.
                                                style: TextStyle(
                                                    color: Colors.red),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Divider(),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                    ),
                  ),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              addNewMaterial(
                context,
                newRefCodeController,
                newMetricController,
                newNameController,
                newBrandController,
                newDescriptionController,
                newPriceController,
                langdata.getValue(route: ['reference_code']),
                langdata.getValue(route: ['metric_unid']),
                langdata.getValue(route: ['material_name']),
                langdata.getValue(route: ['material_brand']),
                langdata.getValue(route: ['material_description']),
                langdata.getValue(route: ['material_price']),
                widget.changeLang,
                loadInitMaterials,
                langdata.getValue(route: ['saved']),
                langdata.getValue(route: ['new_material_saved']),
                langdata.getValue(route: ['new_material']),
                companyData['id'].toString(),
                langdata.getValue(route: ['save']),
              );
            },
            backgroundColor: const Color(0xFF163564),
            child: const Icon(
              Icons.add,
              color: Colors.white,
            ),
          ),
        ),
      );
    } else {
      return MultiStreamLanguage(
        screenRoute: const ['materials'],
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
                      child: materials.isEmpty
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
                              children: materials.map((itemElement) {
                                final item = itemElement.toJson();
                                return Column(
                                  children: [
                                    ListTile(
                                      leading: Text(
                                        item['ref_code'],
                                      ),
                                      title: Text(
                                        capitalizeFirstLetter(item['name']),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "${langdata.getValue(route: [
                                                  'brand'
                                                ])}: ${capitalizeFirstLetter(item['brand'])}",
                                          ),
                                          Text(
                                            "${langdata.getValue(route: [
                                                  'description'
                                                ])}: ${capitalizeFirstLetter(item['description'])}",
                                          ),
                                        ],
                                      ),
                                      trailing: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            "\$${item['price']} USD",
                                          ),
                                          Text(
                                            capitalizeFirstLetter(
                                                item['metric_unit']),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        ElevatedButton.icon(
                                          onPressed: () {
                                            newRefCodeController.text =
                                                item['ref_code'];
                                            newMetricController.text =
                                                item['metric_unit'];
                                            newNameController.text =
                                                item['name'];
                                            newBrandController.text =
                                                item['brand'];
                                            newDescriptionController.text =
                                                item['description'];
                                            newPriceController.text =
                                                item['price'].toString();
                                            editMaterial(
                                              context,
                                              newRefCodeController,
                                              newMetricController,
                                              newNameController,
                                              newBrandController,
                                              newDescriptionController,
                                              newPriceController,
                                              langdata.getValue(
                                                  route: ['reference_code']),
                                              langdata.getValue(
                                                  route: ['metric_unid']),
                                              langdata.getValue(
                                                  route: ['material_name']),
                                              langdata.getValue(
                                                  route: ['material_brand']),
                                              langdata.getValue(route: [
                                                'material_description'
                                              ]),
                                              langdata.getValue(
                                                  route: ['material_price']),
                                              widget.changeLang,
                                              loadInitMaterials,
                                              langdata
                                                  .getValue(route: ['updated']),
                                              langdata.getValue(
                                                  route: ['material_updated']),
                                              langdata.getValue(
                                                  route: ['update_material']),
                                              companyData['id'].toString(),
                                              langdata
                                                  .getValue(route: ['save']),
                                              item['id'],
                                            );
                                          },
                                          icon: const Icon(
                                            Icons
                                                .edit, // Aquí va el ícono que estaba en el label.
                                            color: Color(0xFF163564),
                                          ),
                                          label: Container(
                                            margin: const EdgeInsets.symmetric(
                                                horizontal: 5),
                                            width: 100,
                                            child: const Text(
                                              'Edit', // Puedes personalizar el texto del label según sea necesario.
                                              style: TextStyle(
                                                  color: Color(0xFF163564)),
                                            ),
                                          ),
                                        ),
                                        ElevatedButton.icon(
                                          onPressed: () {
                                            deleteMaterial(
                                              context,
                                              widget.changeLang,
                                              loadInitMaterials,
                                              langdata.getValue(
                                                  route: ['are_you_sure']),
                                              langdata
                                                  .getValue(route: ['deleted']),
                                              langdata.getValue(
                                                  route: ['material_deleted']),
                                              langdata.getValue(route: ['yes']),
                                              langdata.getValue(route: ['no']),
                                              item['id'],
                                            );
                                          },
                                          icon: const Icon(
                                            Icons.delete_forever,
                                            color: Colors.red,
                                          ),
                                          label: Container(
                                            margin: const EdgeInsets.symmetric(
                                                horizontal: 5),
                                            width: 100,
                                            child: const Text(
                                              'Delete',
                                              style:
                                                  TextStyle(color: Colors.red),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Divider(),
                                  ],
                                );
                              }).toList(),
                            ),
                    ),
                  ),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              addNewMaterial(
                context,
                newRefCodeController,
                newMetricController,
                newNameController,
                newBrandController,
                newDescriptionController,
                newPriceController,
                langdata.getValue(route: ['reference_code']),
                langdata.getValue(route: ['metric_unid']),
                langdata.getValue(route: ['material_name']),
                langdata.getValue(route: ['material_brand']),
                langdata.getValue(route: ['material_description']),
                langdata.getValue(route: ['material_price']),
                widget.changeLang,
                loadInitMaterials,
                langdata.getValue(route: ['saved']),
                langdata.getValue(route: ['new_material_saved']),
                langdata.getValue(route: ['new_material']),
                companyData['id'].toString(),
                langdata.getValue(route: ['save']),
              );
            },
            backgroundColor: const Color(0xFF163564),
            child: const Icon(
              Icons.add,
              color: Colors.white,
            ),
          ),
        ),
      );
    }
  }
}
