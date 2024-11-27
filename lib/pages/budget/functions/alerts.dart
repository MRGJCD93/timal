import 'package:fluid_dialog/fluid_dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:number_selector/number_selector.dart';
import 'package:timal/pages/budget/functions/pocketbase.dart';
import 'package:timal/pages/materials/materials.dart';
import 'package:timal/pages/services/services.dart';

Future<void> addNewBudgetMaterial(
  BuildContext context,
  void Function(String) changeLang,
  Future<void> Function() initload,
  void Function(int) mobileRouter,
  String saveTitle,
  String saveSubtitle,
  String title,
  String projectId,
  String btnSave,
  String btnNewMaterial,
  String textSelect,
  String quantyText, {
  bool first = false,
  String? selectedValue = '',
  String? selectedValueId = '',
  List<String> selectedOption = const [''],
  List<String> selectedOptionId = const [''],
  int cantidad = 1,
}) async {
  await showDialog(
    context: context,
    builder: (context) {
      bool loading = first;
      return StatefulBuilder(
        builder: (context, setState) => FluidDialog(
          rootPage: FluidDialogPage(
            alignment: Alignment.center,
            builder: (context) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              width: kIsWeb ? 500 : double.infinity,
              height: 480,
              child: loading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF163564),
                      ),
                    )
                  : Column(
                      children: [
                        const SizedBox(height: 20),
                        Container(
                          width: double.infinity,
                          alignment: Alignment.centerRight,
                          child: CloseButton(
                            onPressed: () {
                              DialogNavigator.of(context).close();
                            },
                          ),
                        ),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 24.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 20),
                        DropdownButtonFormField<String>(
                          value: selectedValue,
                          items: selectedOption.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            int index =
                                selectedOption.indexOf(newValue.toString());
                            if (context.mounted) {
                              setState(() {
                                selectedValue = newValue;
                                selectedValueId = selectedOptionId[index];
                              });
                            }
                          },
                          decoration: InputDecoration(
                            labelText: textSelect,
                            border: const OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(8)),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: const OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(8)),
                              borderSide: BorderSide(
                                color: Color.fromARGB(124, 219, 217, 217),
                              ),
                            ),
                            filled: true,
                            fillColor: const Color.fromARGB(124, 219, 217, 217),
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 8.0, horizontal: 12.0),
                            labelStyle: const TextStyle(
                                color: Colors.black, fontSize: 16.0),
                          ),
                          style: const TextStyle(
                              color: Colors.black, fontSize: 16.0),
                          dropdownColor: Colors.white,
                        ),
                        const SizedBox(height: 16),
                        Column(
                          children: [
                            Text(
                              quantyText,
                            ),
                            NumberSelector.plain(
                              current: 1,
                              onUpdate: (number) {
                                if (context.mounted) {
                                  setState(() {
                                    cantidad = number;
                                  });
                                }
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const SizedBox(height: 20),
                        MaterialButton(
                          padding: const EdgeInsets.symmetric(
                            vertical: kIsWeb ? 30 : 10,
                          ),
                          minWidth: double.infinity,
                          color: const Color(0xFF163564),
                          onPressed: () async {
                            if (context.mounted) {
                              setState(() {
                                loading = true;
                              });
                            }
                            await saveNewBudget(
                              context,
                              changeLang,
                              selectedValueId.toString(),
                              cantidad,
                              projectId,
                              saveTitle,
                              saveSubtitle,
                            );
                            await initload();
                            if (context.mounted) {
                              setState(() {
                                loading = false;
                              });
                            }
                            // ignore: use_build_context_synchronously
                            Navigator.of(context).pop();
                            // ignore: use_build_context_synchronously
                            Navigator.of(context).pop();
                          },
                          child: Text(
                            btnSave,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        MaterialButton(
                          padding: const EdgeInsets.symmetric(
                            vertical: kIsWeb ? 30 : 10,
                          ),
                          minWidth: double.infinity,
                          color: const Color(0xFF163564),
                          onPressed: () async {
                            var screenWidth = MediaQuery.of(context).size.width;
                            if (screenWidth > 600 && kIsWeb) {
                              mobileRouter(17);
                            } else {
                              if (context.mounted) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => MaterialsPage(
                                      changeLang: changeLang,
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                          child: Text(
                            btnNewMaterial,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const SizedBox(height: 20),
                      ],
                    ),
            ),
          ),
        ),
      );
    },
  );
}

Future<void> addNewBudgetService(
  BuildContext context,
  void Function(String) changeLang,
  Future<void> Function() initload,
  void Function(int) mobileRouter,
  String saveTitle,
  String saveSubtitle,
  String title,
  String projectId,
  String btnSave,
  String btnNewMaterial,
  String textSelect,
  String quantyText, {
  bool first = false,
  String? selectedValue = '',
  String? selectedValueId = '',
  List<String> selectedOption = const [''],
  List<String> selectedOptionId = const [''],
  int cantidad = 1,
}) async {
  await showDialog(
    context: context,
    builder: (context) {
      bool loading = first;
      return StatefulBuilder(
        builder: (context, setState) => FluidDialog(
          rootPage: FluidDialogPage(
            alignment: Alignment.center,
            builder: (context) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              width: kIsWeb ? 500 : double.infinity,
              height: 480,
              child: loading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF163564),
                      ),
                    )
                  : Column(
                      children: [
                        const SizedBox(height: 20),
                        Container(
                          width: double.infinity,
                          alignment: Alignment.centerRight,
                          child: CloseButton(
                            onPressed: () {
                              DialogNavigator.of(context).close();
                            },
                          ),
                        ),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 24.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 20),
                        DropdownButtonFormField<String>(
                          value: selectedValue,
                          items: selectedOption.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            int index =
                                selectedOption.indexOf(newValue.toString());
                            if (context.mounted) {
                              setState(() {
                                selectedValue = newValue;
                                selectedValueId = selectedOptionId[index];
                              });
                            }
                          },
                          decoration: InputDecoration(
                            labelText: textSelect,
                            border: const OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(8)),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: const OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(8)),
                              borderSide: BorderSide(
                                color: Color.fromARGB(124, 219, 217, 217),
                              ),
                            ),
                            filled: true,
                            fillColor: const Color.fromARGB(124, 219, 217, 217),
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 8.0, horizontal: 12.0),
                            labelStyle: const TextStyle(
                                color: Colors.black, fontSize: 16.0),
                          ),
                          style: const TextStyle(
                              color: Colors.black, fontSize: 16.0),
                          dropdownColor: Colors.white,
                        ),
                        const SizedBox(height: 16),
                        Column(
                          children: [
                            Text(
                              quantyText,
                            ),
                            NumberSelector.plain(
                              current: 1,
                              onUpdate: (number) {
                                if (context.mounted) {
                                  setState(() {
                                    cantidad = number;
                                  });
                                }
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const SizedBox(height: 20),
                        MaterialButton(
                          padding: const EdgeInsets.symmetric(
                            vertical: kIsWeb ? 30 : 10,
                          ),
                          minWidth: double.infinity,
                          color: const Color(0xFF163564),
                          onPressed: () async {
                            if (context.mounted) {
                              setState(() {
                                loading = true;
                              });
                            }
                            await saveNewBudget(
                              context,
                              changeLang,
                              selectedValueId.toString(),
                              cantidad,
                              projectId,
                              saveTitle,
                              saveSubtitle,
                            );
                            await initload();
                            if (context.mounted) {
                              setState(() {
                                loading = false;
                              });
                            }
                            // ignore: use_build_context_synchronously
                            Navigator.of(context).pop();
                            // ignore: use_build_context_synchronously
                            Navigator.of(context).pop();
                          },
                          child: Text(
                            btnSave,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        MaterialButton(
                          padding: const EdgeInsets.symmetric(
                            vertical: kIsWeb ? 30 : 10,
                          ),
                          minWidth: double.infinity,
                          color: const Color(0xFF163564),
                          onPressed: () async {
                            var screenWidth = MediaQuery.of(context).size.width;
                            if (screenWidth > 600 && kIsWeb) {
                              mobileRouter(17);
                            } else {
                              if (context.mounted) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ServicesPage(
                                      changeLang: changeLang,
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                          child: Text(
                            btnNewMaterial,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const SizedBox(height: 20),
                      ],
                    ),
            ),
          ),
        ),
      );
    },
  );
}

Future<void> addNewBudgetEmpty(
  BuildContext context,
  void Function(String) changeLang,
  Future<void> Function() initload,
  void Function(int) mobileRouter,
  TextEditingController nameController,
  String laberName,
  TextEditingController priceController,
  String labelPrice,
  String saveTitle,
  String saveSubtitle,
  String title,
  String projectId,
  String btnSave,
  String quantyText, {
  bool first = false,
  int cantidad = 1,
}) async {
  await showDialog(
    context: context,
    builder: (context) {
      bool loading = first;
      return StatefulBuilder(
        builder: (context, setState) => FluidDialog(
          rootPage: FluidDialogPage(
            alignment: Alignment.center,
            builder: (context) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              width: kIsWeb ? 500 : double.infinity,
              height: 480,
              child: loading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF163564),
                      ),
                    )
                  : Column(
                      children: [
                        const SizedBox(height: 20),
                        Container(
                          width: double.infinity,
                          alignment: Alignment.centerRight,
                          child: CloseButton(
                            onPressed: () {
                              DialogNavigator.of(context).close();
                            },
                          ),
                        ),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 24.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: nameController,
                          decoration: InputDecoration(
                            labelText: laberName,
                            border: const OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(8)),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: const OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(8)),
                              borderSide: BorderSide(
                                  color: Color.fromARGB(124, 219, 217, 217)),
                            ),
                            filled: true,
                            fillColor: const Color.fromARGB(124, 219, 217, 217),
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 8.0, horizontal: 12.0),
                            labelStyle: const TextStyle(
                                color: Colors.black, fontSize: 16.0),
                            suffixIcon: const Icon(
                              Icons.text_fields,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: priceController,
                          decoration: InputDecoration(
                            labelText: labelPrice,
                            border: const OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(8)),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: const OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(8)),
                              borderSide: BorderSide(
                                  color: Color.fromARGB(124, 219, 217, 217)),
                            ),
                            filled: true,
                            fillColor: const Color.fromARGB(124, 219, 217, 217),
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 8.0, horizontal: 12.0),
                            labelStyle: const TextStyle(
                                color: Colors.black, fontSize: 16.0),
                            suffixIcon: const Icon(
                              Icons.text_fields,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Column(
                          children: [
                            Text(
                              quantyText,
                            ),
                            NumberSelector.plain(
                              current: 1,
                              onUpdate: (number) {
                                if (context.mounted) {
                                  setState(() {
                                    cantidad = number;
                                  });
                                }
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const SizedBox(height: 20),
                        MaterialButton(
                          padding: const EdgeInsets.symmetric(
                            vertical: kIsWeb ? 30 : 10,
                          ),
                          minWidth: double.infinity,
                          color: const Color(0xFF163564),
                          onPressed: () async {
                            if (context.mounted) {
                              setState(() {
                                loading = true;
                              });
                            }
                            await saveNewCustomBudget(
                              context,
                              changeLang,
                              cantidad,
                              nameController.value.text,
                              priceController.value.text,
                              projectId,
                              saveTitle,
                              saveSubtitle,
                            );
                            await initload();
                            if (context.mounted) {
                              setState(() {
                                loading = false;
                              });
                            }
                            // ignore: use_build_context_synchronously
                            Navigator.of(context).pop();
                            // ignore: use_build_context_synchronously
                            Navigator.of(context).pop();
                          },
                          child: Text(
                            btnSave,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const SizedBox(height: 20),
                      ],
                    ),
            ),
          ),
        ),
      );
    },
  );
}
