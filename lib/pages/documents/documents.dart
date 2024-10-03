// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/documents/functions/alerts.dart';
import 'package:timal/pages/documents/functions/pocketbase.dart';
import 'package:timal/pages/projects/functions/pocketbase.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:universal_html/html.dart' as html;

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
  bool loading = true;
  List<dynamic> documents = [];
  String project = '';
  String userType = '';
  String companyId = '';
  String rootDocument = 'root';
  String beforeDocument = 'root';
  final TextEditingController nameController = TextEditingController();
  TextEditingController fileController = TextEditingController();
  bool isBack = false;
  String titleHeader = '';

  @override
  void initState() {
    super.initState();
    loadDocuments();
  }

  Future<void> loadDocuments() async {
    if (context.mounted) {
      setState(() {
        loading = true;
      });
    }
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? projectId = prefs.getString('projectId');
    final String? companyIdget = prefs.getString('companyId');
    Map<String, dynamic> user = await getUserData(context, widget.changeLang);
    List<dynamic> listDocument = await getDocuments(
      context,
      widget.changeLang,
      projectId.toString(),
      rootDocument,
    );
    if (context.mounted) {
      setState(() {
        userType = user['type'];
        project = projectId.toString();
        companyId = companyIdget.toString();
        documents = listDocument;
        loading = false;
      });
    }
  }

  Future<void> navigatorInFolder(
    String newRoot,
    String newBefore,
    String projectId,
    String name,
  ) async {
    if (context.mounted) {
      setState(() {
        loading = true;
      });
    }
    List<dynamic> listDocument = await getDocuments(
      context,
      widget.changeLang,
      projectId,
      newRoot,
    );
    bool backbutton = true;
    for (var i = 0; i < listDocument.length; i++) {
      dynamic item = listDocument[i].toJson();
      backbutton = item['root'] == 'root' ? false : true;
    }
    if (context.mounted) {
      setState(() {
        beforeDocument = newBefore;
        rootDocument = newRoot;
        documents = listDocument;
        isBack = backbutton;
        loading = false;
        titleHeader = name;
      });
    }
  }

  Future<void> navigatorToBack(
    String newRoot,
    String projectId,
  ) async {
    if (context.mounted) {
      setState(() {
        loading = true;
      });
    }
    List<dynamic> listDocument = await getDocuments(
      context,
      widget.changeLang,
      projectId,
      newRoot,
    );
    String newBefore = newRoot;
    bool backbutton = true;
    String name = '';
    for (var i = 0; i < listDocument.length; i++) {
      dynamic item = listDocument[i].toJson();
      backbutton = item['root'] == 'root' ? false : true;
      newBefore = item['before'];
      name = item['root'] == 'root' ? '' : item['name'];
    }
    if (context.mounted) {
      setState(() {
        beforeDocument = newBefore;
        rootDocument = newRoot;
        documents = listDocument;
        isBack = backbutton;
        loading = false;
        titleHeader = name;
      });
    }
  }

  Future<void> openFile(String url) async {
    try {
      if (context.mounted) {
        // Show loading state
        setState(() {
          loading = true;
        });
      }

      var screenWidth = MediaQuery.of(context).size.width;
      if (screenWidth > 600 && kIsWeb) {
        // For web: use the universal_html package to open the file in the browser
        html.AnchorElement anchor = html.AnchorElement(href: url);
        anchor.target = '_blank';
        anchor.click();
      } else {
        // For Android and iOS: Download and open the file
        Dio dio = Dio();
        String fileName = url.split('/').last;

        // Get the directory to save the file
        Directory? directory;
        if (Platform.isAndroid || Platform.isIOS) {
          directory = await getApplicationDocumentsDirectory();
        }

        if (directory != null) {
          String filePath = '${directory.path}/$fileName';

          // Download the file
          await dio.download(url, filePath);

          // Open the file using open_filex
          await OpenFilex.open(filePath);
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error opening file: $e");
      }
    } finally {
      if (context.mounted) {
        // Hide loading state
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return MultiStreamLanguage(
        screenRoute: const ['documents'],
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
                  widget.mobileRouter(11);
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
                      child: Column(
                        children: [
                          isBack
                              ? InkWell(
                                  child: Container(
                                    width: double.infinity,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade300,
                                    ),
                                    child: const Icon(
                                      Icons.upgrade,
                                    ),
                                  ),
                                  onTap: () {
                                    navigatorToBack(beforeDocument, project);
                                  },
                                )
                              : Container(),
                          Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            child: documents.isEmpty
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
                                : Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.start,
                                    alignment: WrapAlignment.start,
                                    spacing: 8.0,
                                    runSpacing: 8.0,
                                    children: documents.map((itemElement) {
                                      final item = itemElement.toJson();
                                      return Container(
                                        padding: const EdgeInsets.all(10.0),
                                        /* decoration: BoxDecoration(
                                      color: Color(0xFF163564),
                                      borderRadius: BorderRadius.circular(8.0),
                                    ), */
                                        child: InkWell(
                                          child: SizedBox(
                                            width: 70,
                                            child: Column(
                                              children: [
                                                Image.asset(
                                                  item['type'] == 'file'
                                                      ? 'assets/images/file.png'
                                                      : 'assets/images/folder.png',
                                                  height: 70,
                                                  width: 70,
                                                ),
                                                Text(
                                                  item['name'],
                                                  overflow: TextOverflow.clip,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          onDoubleTap: () {
                                            if (item['type'] == 'file') {
                                              //open file
                                              openFile(
                                                'https://api.timaljob.com/api/files/${item['collectionId']}/${item['id']}/${item['file']}',
                                              );
                                            } else {
                                              navigatorInFolder(
                                                item['id'],
                                                item['root'],
                                                project,
                                                item['name'],
                                              );
                                            }
                                          },
                                          onLongPress: () {
                                            if (userType == 'company') {
                                              nameController.text =
                                                  item['name'];
                                              editFolderOrFileName(
                                                context,
                                                nameController,
                                                item['type'] == 'file'
                                                    ? langdata.getValue(
                                                        route: ['file_name'])
                                                    : langdata.getValue(
                                                        route: ['folder_name']),
                                                widget.changeLang,
                                                loadDocuments,
                                                langdata.getValue(
                                                    route: ['are_you_sure']),
                                                langdata
                                                    .getValue(route: ['yes']),
                                                langdata
                                                    .getValue(route: ['no']),
                                                item['type'] == 'file'
                                                    ? langdata.getValue(route: [
                                                        'edit_file_name'
                                                      ])
                                                    : langdata.getValue(route: [
                                                        'edit_folder_name'
                                                      ]),
                                                langdata
                                                    .getValue(route: ['save']),
                                                item['type'] == 'file'
                                                    ? langdata.getValue(
                                                        route: ['delete_file'])
                                                    : langdata.getValue(route: [
                                                        'delete_folder'
                                                      ]),
                                                item['id'],
                                              );
                                            }
                                          },
                                        ),
                                      );
                                    }).toList(),
                                  ),
                          ),
                        ],
                      ),
                    ),
            ),
            bottomNavigationBar: Container(
              padding: const EdgeInsets.only(
                top: 20,
              ),
              height: 100,
              color: const Color(0xFF163564),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  InkWell(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.folder,
                          color: Colors.white,
                        ),
                        Text(
                          langdata.getValue(route: ['new_folder']),
                          style: const TextStyle(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    onTap: () {
                      addNewFolder(
                        context,
                        nameController,
                        langdata.getValue(route: ['folder_name']),
                        widget.changeLang,
                        loadDocuments,
                        langdata.getValue(route: ['new_folder']),
                        project,
                        langdata.getValue(route: ['save']),
                        rootDocument,
                        beforeDocument,
                      );
                    },
                  ),
                  InkWell(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.file_present,
                          color: Colors.white,
                        ),
                        Text(
                          langdata.getValue(route: ['new_file']),
                          style: const TextStyle(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    onTap: () {
                      addNewFile(
                        context,
                        nameController,
                        fileController,
                        langdata.getValue(route: ['file_name']),
                        langdata.getValue(route: ['select_a_file']),
                        widget.changeLang,
                        loadDocuments,
                        langdata.getValue(route: ['new_file']),
                        project,
                        langdata.getValue(route: ['save']),
                        rootDocument,
                        beforeDocument,
                      );
                    },
                  ),
                ],
              ),
            )),
      );
    } else {
      return MultiStreamLanguage(
        screenRoute: const ['documents'],
        builder: (c, langdata) => Scaffold(
          appBar: AppBar(
            backgroundColor:
                loading ? Colors.transparent : const Color(0xFF163564),
            title: Text(
              titleHeader == ''
                  ? langdata.getValue(route: ['title'])
                  : titleHeader,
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
                    child: Column(
                      children: [
                        isBack
                            ? InkWell(
                                child: Container(
                                  width: double.infinity,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade300,
                                  ),
                                  child: const Icon(
                                    Icons.upgrade,
                                  ),
                                ),
                                onTap: () {
                                  navigatorToBack(beforeDocument, project);
                                },
                              )
                            : Container(),
                        Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: documents.isEmpty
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
                              : Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.start,
                                  alignment: WrapAlignment.start,
                                  spacing: 8.0,
                                  runSpacing: 8.0,
                                  children: documents.map((itemElement) {
                                    final item = itemElement.toJson();
                                    return Container(
                                      padding: const EdgeInsets.all(10.0),
                                      /* decoration: BoxDecoration(
                                      color: Color(0xFF163564),
                                      borderRadius: BorderRadius.circular(8.0),
                                    ), */
                                      child: InkWell(
                                        child: SizedBox(
                                          width: 70,
                                          child: Column(
                                            children: [
                                              Image.asset(
                                                item['type'] == 'file'
                                                    ? 'assets/images/file.png'
                                                    : 'assets/images/folder.png',
                                                height: 70,
                                                width: 70,
                                              ),
                                              Text(
                                                item['name'],
                                                overflow: TextOverflow.clip,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        onDoubleTap: () {
                                          if (item['type'] == 'file') {
                                            //open file
                                            openFile(
                                              'https://api.timaljob.com/api/files/${item['collectionId']}/${item['id']}/${item['file']}',
                                            );
                                          } else {
                                            navigatorInFolder(
                                              item['id'],
                                              item['root'],
                                              project,
                                              item['name'],
                                            );
                                          }
                                        },
                                        onLongPress: () {
                                          if (userType == 'company') {
                                            nameController.text = item['name'];
                                            editFolderOrFileName(
                                              context,
                                              nameController,
                                              item['type'] == 'file'
                                                  ? langdata.getValue(
                                                      route: ['file_name'])
                                                  : langdata.getValue(
                                                      route: ['folder_name']),
                                              widget.changeLang,
                                              loadDocuments,
                                              langdata.getValue(
                                                  route: ['are_you_sure']),
                                              langdata.getValue(route: ['yes']),
                                              langdata.getValue(route: ['no']),
                                              item['type'] == 'file'
                                                  ? langdata.getValue(
                                                      route: ['edit_file_name'])
                                                  : langdata.getValue(route: [
                                                      'edit_folder_name'
                                                    ]),
                                              langdata
                                                  .getValue(route: ['save']),
                                              item['type'] == 'file'
                                                  ? langdata.getValue(
                                                      route: ['delete_file'])
                                                  : langdata.getValue(
                                                      route: ['delete_folder']),
                                              item['id'],
                                            );
                                          }
                                        },
                                      ),
                                    );
                                  }).toList(),
                                ),
                        ),
                      ],
                    ),
                  ),
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.only(
              top: 20,
            ),
            height: 100,
            color: const Color(0xFF163564),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                InkWell(
                  child: Column(
                    children: [
                      const Icon(
                        Icons.folder,
                        color: Colors.white,
                      ),
                      Text(
                        langdata.getValue(route: ['new_folder']),
                        style: const TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  onTap: () {
                    addNewFolder(
                      context,
                      nameController,
                      langdata.getValue(route: ['folder_name']),
                      widget.changeLang,
                      loadDocuments,
                      langdata.getValue(route: ['new_folder']),
                      project,
                      langdata.getValue(route: ['save']),
                      rootDocument,
                      beforeDocument,
                    );
                  },
                ),
                InkWell(
                  child: Column(
                    children: [
                      const Icon(
                        Icons.file_present,
                        color: Colors.white,
                      ),
                      Text(
                        langdata.getValue(route: ['new_file']),
                        style: const TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  onTap: () {
                    addNewFile(
                      context,
                      nameController,
                      fileController,
                      langdata.getValue(route: ['file_name']),
                      langdata.getValue(route: ['select_a_file']),
                      widget.changeLang,
                      loadDocuments,
                      langdata.getValue(route: ['new_file']),
                      project,
                      langdata.getValue(route: ['save']),
                      rootDocument,
                      beforeDocument,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }
  }
}
