import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:fluid_dialog/fluid_dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mime/mime.dart';
import 'package:timal/pages/documents/functions/pocketbase.dart';

Future<void> addNewFolder(
  BuildContext context,
  TextEditingController nameController,
  String labelName,
  void Function(String) changeLang,
  Future<void> Function() initload,
  String title,
  String projectId,
  String btnSave,
  String rootDocument,
  String beforeDocument, {
  bool first = false,
}) async {
  nameController.clear();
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
              height: 305,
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
                              Icons.text_fields_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(height: 36),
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
                            await saveNewFolder(
                              context,
                              changeLang,
                              rootDocument,
                              beforeDocument,
                              projectId,
                              nameController.value.text,
                            );
                            await initload();
                            if (context.mounted) {
                              setState(() {
                                loading = false;
                              });
                            }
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

Future<void> addNewFile(
  BuildContext context,
  TextEditingController nameController,
  TextEditingController fileController,
  String labelName,
  String labelFile,
  void Function(String) changeLang,
  Future<void> Function() initload,
  String title,
  String projectId,
  String btnSave,
  String rootDocument,
  String beforeDocument, {
  bool first = false,
  dynamic file = '',
  List<int>? fileBytes = const [],
  String? mimeType = '',
}) async {
  nameController.clear();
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
              height: 380,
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
                          readOnly: true,
                          controller: fileController,
                          decoration: InputDecoration(
                            labelText: labelFile,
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
                              Icons.file_present,
                            ),
                          ),
                          onTap: () async {
                            try {
                              if (kIsWeb) {
                                FilePickerResult? result =
                                    await FilePicker.platform.pickFiles();

                                if (result != null) {
                                  //File file = File(result.files.single.path!);
                                  String fileName = result.files.single.name;

                                  List<int>? fileBytesRes =
                                      result.files.single.bytes?.toList();
                                  String? mimeTypeRes =
                                      lookupMimeType(fileName) ??
                                          'application/octet-stream';
                                  if (context.mounted) {
                                    setState(() {
                                      fileBytes = fileBytesRes;
                                      mimeType = mimeTypeRes;
                                      fileController.text = fileName;
                                      nameController.text = fileName;
                                    });
                                  }
                                }
                              } else {
                                FilePickerResult? result =
                                    await FilePicker.platform.pickFiles();

                                if (result != null) {
                                  //File file = File(result.files.single.path!);
                                  String fileName = result.files.single.name;
                                  // Para móviles (Android/iOS)
                                  String filePath = result.files.single.path!;
                                  List<int>? fileBytesRes =
                                      await File(filePath).readAsBytes();
                                  String? mimeTypeRes =
                                      lookupMimeType(filePath) ??
                                          'application/octet-stream';
                                  if (context.mounted) {
                                    setState(() {
                                      fileBytes = fileBytesRes;
                                      mimeType = mimeTypeRes;
                                      fileController.text = fileName;
                                      nameController.text = fileName;
                                    });
                                  }
                                }
                              }
                            } catch (e) {
                              if (kDebugMode) {
                                print('Error while picking file: $e');
                              }
                            }
                          },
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
                              Icons.text_fields_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(height: 36),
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
                            await saveNewFile(
                              context,
                              changeLang,
                              fileBytes,
                              fileController.value.text,
                              mimeType,
                              rootDocument,
                              beforeDocument,
                              projectId,
                              nameController.value.text,
                            );
                            await initload();
                            if (context.mounted) {
                              setState(() {
                                loading = false;
                              });
                            }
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

Future<void> editFolderOrFileName(
  BuildContext context,
  TextEditingController nameController,
  String labelName,
  void Function(String) changeLang,
  Future<void> Function() initload,
  String questiontext,
  String yes,
  String no,
  String title,
  String btnSave,
  String btnSaveDelete,
  String idDocument, {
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
              height: 390,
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
                              Icons.text_fields_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(height: 36),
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
                            await editNameDocuments(
                              context,
                              changeLang,
                              nameController.value.text,
                              idDocument,
                            );
                            await initload();
                            if (context.mounted) {
                              setState(() {
                                loading = false;
                              });
                            }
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
                          color: Colors.red,
                          onPressed: () async {
                            if (context.mounted) {
                              setState(() {
                                loading = true;
                              });
                            }
                            await deleteDocuments(
                              context,
                              changeLang,
                              initload,
                              questiontext,
                              yes,
                              no,
                              idDocument,
                            );
                            if (context.mounted) {
                              setState(() {
                                loading = false;
                              });
                            }
                          },
                          child: Text(
                            btnSaveDelete,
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
