import 'package:fluid_dialog/fluid_dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/materials/functions/pocketbase.dart';

Future<void> addNewMaterial(
  BuildContext context,
  TextEditingController refCodeController,
  TextEditingController metricController,
  TextEditingController nameController,
  TextEditingController brandController,
  TextEditingController descriptionController,
  TextEditingController priceController,
  String labelRefCode,
  String labelMetric,
  String labelName,
  String labelBrand,
  String labelDescription,
  String labelPrice,
  void Function(String) changeLang,
  Future<void> Function() initload,
  String saveTitle,
  String saveSubtitle,
  String title,
  String companyId,
  String btnSave, {
  bool first = false,
}) async {
  refCodeController.clear();
  metricController.clear();
  nameController.clear();
  brandController.clear();
  descriptionController.clear();
  priceController.clear();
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
              height: 650,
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
                          controller: refCodeController,
                          decoration: InputDecoration(
                            labelText: labelRefCode,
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
                              Icons.code,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: metricController,
                          decoration: InputDecoration(
                            labelText: labelMetric,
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
                              Icons.album_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: nameController,
                          decoration: InputDecoration(
                            labelText: labelName,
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
                              Icons.workspaces,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: brandController,
                          decoration: InputDecoration(
                            labelText: labelBrand,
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
                              Icons.branding_watermark_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: descriptionController,
                          decoration: InputDecoration(
                            labelText: labelDescription,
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
                              Icons.text_fields_outlined,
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
                              Icons.price_change_outlined,
                            ),
                          ),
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
                            await saveNewMaterial(
                              context,
                              changeLang,
                              saveTitle,
                              saveSubtitle,
                              refCodeController.value.text,
                              metricController.value.text,
                              nameController.value.text,
                              brandController.value.text,
                              descriptionController.value.text,
                              double.parse(priceController.value.text),
                              companyId,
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

Future<void> editMaterial(
  BuildContext context,
  TextEditingController refCodeController,
  TextEditingController metricController,
  TextEditingController nameController,
  TextEditingController brandController,
  TextEditingController descriptionController,
  TextEditingController priceController,
  String labelRefCode,
  String labelMetric,
  String labelName,
  String labelBrand,
  String labelDescription,
  String labelPrice,
  void Function(String) changeLang,
  Future<void> Function() initload,
  String saveTitle,
  String saveSubtitle,
  String title,
  String companyId,
  String btnSave,
  String materialId, {
  bool first = false,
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
              height: 650,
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
                          controller: refCodeController,
                          decoration: InputDecoration(
                            labelText: labelRefCode,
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
                              Icons.code,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: metricController,
                          decoration: InputDecoration(
                            labelText: labelMetric,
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
                              Icons.album_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: nameController,
                          decoration: InputDecoration(
                            labelText: labelName,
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
                              Icons.workspaces,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: brandController,
                          decoration: InputDecoration(
                            labelText: labelBrand,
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
                              Icons.branding_watermark_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: descriptionController,
                          decoration: InputDecoration(
                            labelText: labelDescription,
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
                              Icons.text_fields_outlined,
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
                              Icons.price_change_outlined,
                            ),
                          ),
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
                            await updateMaterialItems(
                              context,
                              changeLang,
                              saveTitle,
                              saveSubtitle,
                              refCodeController.value.text,
                              metricController.value.text,
                              nameController.value.text,
                              brandController.value.text,
                              descriptionController.value.text,
                              double.parse(priceController.value.text),
                              companyId,
                              materialId,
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
