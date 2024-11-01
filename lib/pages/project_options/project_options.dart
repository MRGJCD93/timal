// ignore_for_file: use_build_context_synchronously

import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/project_options/functions/alerts.dart';
import 'package:timal/pages/project_options/functions/pocketbase.dart';
import 'package:timal/pages/project_options/functions/utils.dart';
import 'package:timal/pages/projects/functions/pocketbase.dart';
import 'package:timal/pages/projects/functions/utils.dart';

class ProjectOptionsPage extends StatefulWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const ProjectOptionsPage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  State<ProjectOptionsPage> createState() => _ProjectOptionsPageState();
}

class _ProjectOptionsPageState extends State<ProjectOptionsPage> {
  bool loading = true;
  Map<String, dynamic> project = {};
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController clientController = TextEditingController();
  final TextEditingController namePayController = TextEditingController();
  final TextEditingController accountPayController = TextEditingController();
  final TextEditingController amountPayController = TextEditingController();
  String projectIdSave = '';
  int statusProject = 0;
  String selectStatus = 'Deleted';
  String profiePic = 'empty';
  bool projectBool = true;
  bool workersBool = true;
  bool bookingJobBool = true;
  bool calendar = true;
  bool budgetBool = true;
  bool paymentInformationBool = true;
  bool documentBool = true;
  bool chatBool = true;
  String userType = '';

  @override
  void initState() {
    super.initState();
    loadProject();
  }

  Future<void> loadProject() async {
    if (context.mounted) {
      setState(() {
        loading = true;
      });
    }
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? projectId = prefs.getString('projectId');
    final String? companyId = prefs.getString('companyId');
    Map<String, dynamic> user = await getUserData(context, widget.changeLang);
    if (user['type'] == 'company') {
      final Map<String, dynamic> projectData = await getProjectDataById(
        context,
        widget.changeLang,
        projectId.toString(),
      );
      String pic =
          'https://api.timaljob.com/api/files/${projectData['collectionId']}/${projectData['id']}/${projectData['img']}';

      if (projectData['img'] == '') {
        pic = 'empty';
      }
      if (context.mounted) {
        setState(() {
          projectIdSave = projectId.toString();
          project = projectData;
          nameController.text = projectData['name'];
          descriptionController.text = projectData['description'];
          addressController.text = projectData['address'];
          clientController.text = projectData['client'];
          statusProject = projectData['status'];
          selectStatus = projectData['status'] == 0
              ? 'Delete'
              : projectData['status'] == 1
                  ? 'Active'
                  : projectData['status'] == 2
                      ? 'Pending'
                      : projectData['status'] == 3
                          ? 'Complete'
                          : projectData['status'] == 4
                              ? 'Cancelled'
                              : 'Delete';
          profiePic = pic;
          userType = user['type'];
          loading = false;
        });
      }
    } else {
      final Map<String, dynamic> permission =
          await getPermission(context, widget.changeLang, companyId.toString());
      if (permission.isEmpty) {
        final Map<String, dynamic> projectData = await getProjectDataById(
          context,
          widget.changeLang,
          projectId.toString(),
        );
        String pic =
            'https://api.timaljob.com/api/files/${projectData['collectionId']}/${projectData['id']}/${projectData['img']}';

        if (projectData['img'] == '') {
          pic = 'empty';
        }
        if (context.mounted) {
          setState(() {
            projectIdSave = projectId.toString();
            project = projectData;
            nameController.text = projectData['name'];
            descriptionController.text = projectData['description'];
            addressController.text = projectData['address'];
            clientController.text = projectData['client'];
            statusProject = projectData['status'];
            selectStatus = projectData['status'] == 0
                ? 'Delete'
                : projectData['status'] == 1
                    ? 'Active'
                    : projectData['status'] == 2
                        ? 'Pending'
                        : projectData['status'] == 3
                            ? 'Complete'
                            : projectData['status'] == 4
                                ? 'Cancelled'
                                : 'Delete';
            profiePic = pic;
            userType = user['type'];
            loading = false;
          });
        }
      } else {
        final Map<String, dynamic> projectData = await getProjectDataById(
          context,
          widget.changeLang,
          projectId.toString(),
        );
        String pic =
            'https://api.timaljob.com/api/files/${projectData['collectionId']}/${projectData['id']}/${projectData['img']}';

        if (projectData['img'] == '') {
          pic = 'empty';
        }
        if (context.mounted) {
          setState(() {
            projectIdSave = projectId.toString();
            project = projectData;
            nameController.text = projectData['name'];
            descriptionController.text = projectData['description'];
            addressController.text = projectData['address'];
            clientController.text = projectData['client'];
            statusProject = projectData['status'];
            selectStatus = projectData['status'] == 0
                ? 'Delete'
                : projectData['status'] == 1
                    ? 'Active'
                    : projectData['status'] == 2
                        ? 'Pending'
                        : projectData['status'] == 3
                            ? 'Complete'
                            : projectData['status'] == 4
                                ? 'Cancelled'
                                : 'Delete';
            profiePic = pic;
            projectBool = permission['project'];
            workersBool = permission['worker'];
            bookingJobBool = permission['booking'];
            budgetBool = permission['budget'];
            paymentInformationBool = permission['payment'];
            documentBool = permission['documents'];
            chatBool = permission['chat'];
            calendar = permission['calendar'];
            userType = user['type'];
            loading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return MultiStreamLanguage(
        screenRoute: const ['permissions'],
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
                            margin: const EdgeInsets.only(
                              top: 10,
                              bottom: 30,
                            ),
                            child: Row(
                              children: [
                                ClipOval(
                                  child: project['img'] == ''
                                      ? Image.asset(
                                          'assets/images/newproject.png',
                                          height: 100,
                                          width: 100,
                                        )
                                      : FastCachedImage(
                                          url:
                                              'https://api.timaljob.com/api/files/${project['collectionId']}/${project['id']}/${project['img']}',
                                          height: 100,
                                          width: 100,
                                          fit: BoxFit.cover,
                                          fadeInDuration:
                                              const Duration(seconds: 1),
                                          errorBuilder:
                                              (context, exception, stacktrace) {
                                            return Text(stacktrace.toString());
                                          },
                                          loadingBuilder: (context, progress) {
                                            return Center(
                                              child: SizedBox(
                                                width: 90,
                                                height: 90,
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
                                const SizedBox(
                                  width: 16,
                                ),
                                Expanded(
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          capitalizeFirstLetter(
                                              project['name']),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                          ),
                                        ),
                                        RichText(
                                          text: TextSpan(
                                            children: [
                                              TextSpan(
                                                text:
                                                    '${langdata.getValue(route: [
                                                      'status'
                                                    ])}: ',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight
                                                      .bold, // Negrita para "Description"
                                                  color: Colors
                                                      .black, // Color del texto
                                                  fontSize: 13,
                                                ),
                                              ),
                                              TextSpan(
                                                text: project['status'] == 0
                                                    ? langdata.getValue(
                                                        route: ['deleted'])
                                                    : project['status'] == 1
                                                        ? langdata.getValue(
                                                            route: ['active'])
                                                        : project['status'] == 2
                                                            ? langdata.getValue(
                                                                route: [
                                                                    'pending'
                                                                  ])
                                                            : project['status'] ==
                                                                    3
                                                                ? langdata
                                                                    .getValue(
                                                                        route: [
                                                                        'complete'
                                                                      ])
                                                                : project['status'] ==
                                                                        4
                                                                    ? langdata
                                                                        .getValue(
                                                                            route: [
                                                                            'cancelled'
                                                                          ])
                                                                    : '',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight
                                                      .normal, // Estilo normal para el resto
                                                  color: Colors
                                                      .black, // Color del texto
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        RichText(
                                          text: TextSpan(
                                            children: [
                                              TextSpan(
                                                text:
                                                    '${langdata.getValue(route: [
                                                      'client'
                                                    ])}: ',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight
                                                      .bold, // Negrita para "Description"
                                                  color: Colors
                                                      .black, // Color del texto
                                                  fontSize: 13,
                                                ),
                                              ),
                                              TextSpan(
                                                text: project[
                                                    'client'], // Texto normal
                                                style: const TextStyle(
                                                  fontWeight: FontWeight
                                                      .normal, // Estilo normal para el resto
                                                  color: Colors
                                                      .black, // Color del texto
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        RichText(
                                          text: TextSpan(
                                            children: [
                                              TextSpan(
                                                text:
                                                    '${langdata.getValue(route: [
                                                      'address'
                                                    ])}: ',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight
                                                      .bold, // Negrita para "Description"
                                                  color: Colors
                                                      .black, // Color del texto
                                                  fontSize: 13,
                                                ),
                                              ),
                                              TextSpan(
                                                text: project[
                                                    'address'], // Texto normal
                                                style: const TextStyle(
                                                  fontWeight: FontWeight
                                                      .normal, // Estilo normal para el resto
                                                  color: Colors
                                                      .black, // Color del texto
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        RichText(
                                          text: TextSpan(
                                            children: [
                                              TextSpan(
                                                text:
                                                    '${langdata.getValue(route: [
                                                      'description'
                                                    ])}: ',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight
                                                      .bold, // Negrita para "Description"
                                                  color: Colors
                                                      .black, // Color del texto
                                                  fontSize: 13,
                                                ),
                                              ),
                                              TextSpan(
                                                text: project[
                                                    'description'], // Texto normal
                                                style: const TextStyle(
                                                  fontWeight: FontWeight
                                                      .normal, // Estilo normal para el resto
                                                  color: Colors
                                                      .black, // Color del texto
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          projectBool
                              ? ListTile(
                                  leading: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF163564),
                                      shape: BoxShape
                                          .circle, // Forma del contenedor
                                    ),
                                    padding: const EdgeInsets.all(
                                        8.0), // Espacio alrededor del icono
                                    child: const Icon(
                                      Icons.architecture,
                                      color: Colors.white, // Color del icono
                                      size: 24.0,
                                    ),
                                  ),
                                  title: Text(
                                    langdata.getValue(route: ['project']),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_sharp,
                                  ),
                                  onTap: () {
                                    updateProject(
                                      context,
                                      nameController,
                                      descriptionController,
                                      addressController,
                                      clientController,
                                      langdata
                                          .getValue(route: ['project_name']),
                                      langdata.getValue(
                                          route: ['project_description']),
                                      langdata
                                          .getValue(route: ['project_address']),
                                      langdata
                                          .getValue(route: ['project_client']),
                                      widget.changeLang,
                                      loadProject,
                                      langdata.getValue(route: ['saved']),
                                      langdata
                                          .getValue(route: ['project_saved']),
                                      langdata.getValue(route: ['new_project']),
                                      projectIdSave,
                                      langdata.getValue(route: ['save']),
                                      langdata.getValue(
                                          route: ['select_an_option']),
                                      userType,
                                      langdata.getValue(
                                          route: ['Write_to_find_the_address']),
                                      indexSelectedValue: statusProject,
                                      selectedValue: selectStatus,
                                      profiePic: profiePic,
                                    );
                                  },
                                )
                              : Container(),
                          projectBool ? const Divider() : Container(),
                          workersBool
                              ? ListTile(
                                  leading: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF163564),
                                      shape: BoxShape
                                          .circle, // Forma del contenedor
                                    ),
                                    padding: const EdgeInsets.all(
                                        8.0), // Espacio alrededor del icono
                                    child: const Icon(
                                      Icons.person,
                                      color: Colors.white, // Color del icono
                                      size: 24.0,
                                    ),
                                  ),
                                  title: Text(
                                    langdata.getValue(route: ['workers']),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_sharp,
                                  ),
                                  onTap: () {
                                    goToWorkeres(
                                      context,
                                      widget.changeLang,
                                      widget.mobileRouter,
                                    );
                                  },
                                )
                              : Container(),
                          workersBool ? const Divider() : Container(),
                          bookingJobBool
                              ? ListTile(
                                  leading: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF163564),
                                      shape: BoxShape
                                          .circle, // Forma del contenedor
                                    ),
                                    padding: const EdgeInsets.all(
                                        8.0), // Espacio alrededor del icono
                                    child: const Icon(
                                      Icons.work,
                                      color: Colors.white, // Color del icono
                                      size: 24.0,
                                    ),
                                  ),
                                  title: Text(
                                    langdata.getValue(route: ['booking_job']),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_sharp,
                                  ),
                                  onTap: () {
                                    goToBookingJob(
                                      context,
                                      widget.changeLang,
                                      widget.mobileRouter,
                                    );
                                  },
                                )
                              : Container(),
                          bookingJobBool ? const Divider() : Container(),
                          budgetBool
                              ? ListTile(
                                  leading: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF163564),
                                      shape: BoxShape
                                          .circle, // Forma del contenedor
                                    ),
                                    padding: const EdgeInsets.all(
                                        8.0), // Espacio alrededor del icono
                                    child: const Icon(
                                      Icons.description_outlined,
                                      color: Colors.white, // Color del icono
                                      size: 24.0,
                                    ),
                                  ),
                                  title: Text(
                                    langdata.getValue(route: ['budget']),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_sharp,
                                  ),
                                  onTap: () {
                                    goToBudget(
                                      context,
                                      widget.changeLang,
                                      widget.mobileRouter,
                                    );
                                  },
                                )
                              : Container(),
                          budgetBool ? const Divider() : Container(),
                          paymentInformationBool
                              ? ListTile(
                                  leading: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF163564),
                                      shape: BoxShape
                                          .circle, // Forma del contenedor
                                    ),
                                    padding: const EdgeInsets.all(
                                        8.0), // Espacio alrededor del icono
                                    child: const Icon(
                                      Icons.monetization_on,
                                      color: Colors.white, // Color del icono
                                      size: 24.0,
                                    ),
                                  ),
                                  title: Text(
                                    langdata.getValue(
                                        route: ['payment_information']),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_sharp,
                                  ),
                                  onTap: () {
                                    savePayProject(
                                      context,
                                      namePayController,
                                      accountPayController,
                                      amountPayController,
                                      langdata
                                          .getValue(route: ['account_owner']),
                                      langdata
                                          .getValue(route: ['account_number']),
                                      langdata
                                          .getValue(route: ['account_amount']),
                                      widget.changeLang,
                                      loadProject,
                                      langdata.getValue(route: ['saved']),
                                      langdata.getValue(
                                          route: ['payment_information_saved']),
                                      langdata.getValue(
                                          route: ['payment_information']),
                                      projectIdSave,
                                      langdata.getValue(route: ['save']),
                                      userType,
                                    );
                                  },
                                )
                              : Container(),
                          paymentInformationBool
                              ? const Divider()
                              : Container(),
                          documentBool
                              ? ListTile(
                                  leading: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF163564),
                                      shape: BoxShape
                                          .circle, // Forma del contenedor
                                    ),
                                    padding: const EdgeInsets.all(
                                        8.0), // Espacio alrededor del icono
                                    child: const Icon(
                                      Icons.folder,
                                      color: Colors.white, // Color del icono
                                      size: 24.0,
                                    ),
                                  ),
                                  title: Text(
                                    langdata.getValue(route: ['documents']),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_sharp,
                                  ),
                                  onTap: () {
                                    goToDocuments(
                                      context,
                                      widget.changeLang,
                                      widget.mobileRouter,
                                    );
                                  },
                                )
                              : Container(),
                          documentBool ? const Divider() : Container(),
                          chatBool
                              ? ListTile(
                                  leading: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF163564),
                                      shape: BoxShape
                                          .circle, // Forma del contenedor
                                    ),
                                    padding: const EdgeInsets.all(
                                        8.0), // Espacio alrededor del icono
                                    child: const Icon(
                                      Icons.chat,
                                      color: Colors.white, // Color del icono
                                      size: 24.0,
                                    ),
                                  ),
                                  title: Text(
                                    langdata.getValue(route: ['chat']),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_sharp,
                                  ),
                                  onTap: () {
                                    goToChat(
                                      context,
                                      widget.changeLang,
                                      widget.mobileRouter,
                                    );
                                  },
                                )
                              : Container(),
                          chatBool ? const Divider() : Container(),
                          calendar
                              ? ListTile(
                                  leading: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF163564),
                                      shape: BoxShape
                                          .circle, // Forma del contenedor
                                    ),
                                    padding: const EdgeInsets.all(
                                      8.0,
                                    ), // Espacio alrededor del icono
                                    child: const Icon(
                                      Icons.calendar_today,
                                      color: Colors.white, // Color del icono
                                      size: 24.0,
                                    ),
                                  ),
                                  title: Text(
                                    langdata.getValue(route: ['calendar']),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_sharp,
                                  ),
                                  onTap: () {
                                    goToCalendar(
                                      context,
                                      widget.changeLang,
                                      widget.mobileRouter,
                                    );
                                  },
                                )
                              : Container(),
                          calendar ? const Divider() : Container(),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      );
    } else {
      return MultiStreamLanguage(
        screenRoute: const ['permissions'],
        builder: (c, langdata) => Scaffold(
          appBar: AppBar(
            backgroundColor:
                loading ? Colors.transparent : const Color(0xFF163564),
            title: Text(
              langdata.getValue(route: ['title_project']),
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
                            margin: const EdgeInsets.only(
                              top: 10,
                              bottom: 30,
                            ),
                            child: Row(
                              children: [
                                ClipOval(
                                  child: project['img'] == ''
                                      ? Image.asset(
                                          'assets/images/newproject.png',
                                          height: 100,
                                          width: 100,
                                        )
                                      : FastCachedImage(
                                          url:
                                              'https://api.timaljob.com/api/files/${project['collectionId']}/${project['id']}/${project['img']}',
                                          height: 100,
                                          width: 100,
                                          fit: BoxFit.cover,
                                          fadeInDuration:
                                              const Duration(seconds: 1),
                                          errorBuilder:
                                              (context, exception, stacktrace) {
                                            return Text(stacktrace.toString());
                                          },
                                          loadingBuilder: (context, progress) {
                                            return Center(
                                              child: SizedBox(
                                                width: 90,
                                                height: 90,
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
                                const SizedBox(
                                  width: 16,
                                ),
                                Expanded(
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          capitalizeFirstLetter(
                                              project['name']),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                          ),
                                        ),
                                        RichText(
                                          text: TextSpan(
                                            children: [
                                              TextSpan(
                                                text:
                                                    '${langdata.getValue(route: [
                                                      'status'
                                                    ])}: ',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight
                                                      .bold, // Negrita para "Description"
                                                  color: Colors
                                                      .black, // Color del texto
                                                  fontSize: 13,
                                                ),
                                              ),
                                              TextSpan(
                                                text: project['status'] == 0
                                                    ? langdata.getValue(
                                                        route: ['deleted'])
                                                    : project['status'] == 1
                                                        ? langdata.getValue(
                                                            route: ['active'])
                                                        : project['status'] == 2
                                                            ? langdata.getValue(
                                                                route: [
                                                                    'pending'
                                                                  ])
                                                            : project['status'] ==
                                                                    3
                                                                ? langdata
                                                                    .getValue(
                                                                        route: [
                                                                        'complete'
                                                                      ])
                                                                : project['status'] ==
                                                                        4
                                                                    ? langdata
                                                                        .getValue(
                                                                            route: [
                                                                            'cancelled'
                                                                          ])
                                                                    : '',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight
                                                      .normal, // Estilo normal para el resto
                                                  color: Colors
                                                      .black, // Color del texto
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        RichText(
                                          text: TextSpan(
                                            children: [
                                              TextSpan(
                                                text:
                                                    '${langdata.getValue(route: [
                                                      'client'
                                                    ])}: ',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight
                                                      .bold, // Negrita para "Description"
                                                  color: Colors
                                                      .black, // Color del texto
                                                  fontSize: 13,
                                                ),
                                              ),
                                              TextSpan(
                                                text: project[
                                                    'client'], // Texto normal
                                                style: const TextStyle(
                                                  fontWeight: FontWeight
                                                      .normal, // Estilo normal para el resto
                                                  color: Colors
                                                      .black, // Color del texto
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        RichText(
                                          text: TextSpan(
                                            children: [
                                              TextSpan(
                                                text:
                                                    '${langdata.getValue(route: [
                                                      'address'
                                                    ])}: ',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight
                                                      .bold, // Negrita para "Description"
                                                  color: Colors
                                                      .black, // Color del texto
                                                  fontSize: 13,
                                                ),
                                              ),
                                              TextSpan(
                                                text: project[
                                                    'address'], // Texto normal
                                                style: const TextStyle(
                                                  fontWeight: FontWeight
                                                      .normal, // Estilo normal para el resto
                                                  color: Colors
                                                      .black, // Color del texto
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        RichText(
                                          text: TextSpan(
                                            children: [
                                              TextSpan(
                                                text:
                                                    '${langdata.getValue(route: [
                                                      'description'
                                                    ])}: ',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight
                                                      .bold, // Negrita para "Description"
                                                  color: Colors
                                                      .black, // Color del texto
                                                  fontSize: 13,
                                                ),
                                              ),
                                              TextSpan(
                                                text: project[
                                                    'description'], // Texto normal
                                                style: const TextStyle(
                                                  fontWeight: FontWeight
                                                      .normal, // Estilo normal para el resto
                                                  color: Colors
                                                      .black, // Color del texto
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          projectBool
                              ? ListTile(
                                  leading: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF163564),
                                      shape: BoxShape
                                          .circle, // Forma del contenedor
                                    ),
                                    padding: const EdgeInsets.all(
                                        8.0), // Espacio alrededor del icono
                                    child: const Icon(
                                      Icons.architecture,
                                      color: Colors.white, // Color del icono
                                      size: 24.0,
                                    ),
                                  ),
                                  title: Text(
                                    langdata.getValue(route: ['project']),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_sharp,
                                  ),
                                  onTap: () {
                                    updateProject(
                                      context,
                                      nameController,
                                      descriptionController,
                                      addressController,
                                      clientController,
                                      langdata
                                          .getValue(route: ['project_name']),
                                      langdata.getValue(
                                          route: ['project_description']),
                                      langdata
                                          .getValue(route: ['project_address']),
                                      langdata
                                          .getValue(route: ['project_client']),
                                      widget.changeLang,
                                      loadProject,
                                      langdata.getValue(route: ['saved']),
                                      langdata
                                          .getValue(route: ['project_saved']),
                                      langdata.getValue(route: ['new_project']),
                                      projectIdSave,
                                      langdata.getValue(route: ['save']),
                                      langdata.getValue(
                                          route: ['select_an_option']),
                                      userType,
                                      langdata.getValue(
                                          route: ['Write_to_find_the_address']),
                                      indexSelectedValue: statusProject,
                                      selectedValue: selectStatus,
                                      profiePic: profiePic,
                                    );
                                  },
                                )
                              : Container(),
                          projectBool ? const Divider() : Container(),
                          workersBool
                              ? ListTile(
                                  leading: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF163564),
                                      shape: BoxShape
                                          .circle, // Forma del contenedor
                                    ),
                                    padding: const EdgeInsets.all(
                                        8.0), // Espacio alrededor del icono
                                    child: const Icon(
                                      Icons.person,
                                      color: Colors.white, // Color del icono
                                      size: 24.0,
                                    ),
                                  ),
                                  title: Text(
                                    langdata.getValue(route: ['workers']),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_sharp,
                                  ),
                                  onTap: () {
                                    goToWorkeres(
                                      context,
                                      widget.changeLang,
                                      widget.mobileRouter,
                                    );
                                  },
                                )
                              : Container(),
                          workersBool ? const Divider() : Container(),
                          bookingJobBool
                              ? ListTile(
                                  leading: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF163564),
                                      shape: BoxShape
                                          .circle, // Forma del contenedor
                                    ),
                                    padding: const EdgeInsets.all(
                                        8.0), // Espacio alrededor del icono
                                    child: const Icon(
                                      Icons.work,
                                      color: Colors.white, // Color del icono
                                      size: 24.0,
                                    ),
                                  ),
                                  title: Text(
                                    langdata.getValue(route: ['booking_job']),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_sharp,
                                  ),
                                  onTap: () {
                                    goToBookingJob(
                                      context,
                                      widget.changeLang,
                                      widget.mobileRouter,
                                    );
                                  },
                                )
                              : Container(),
                          bookingJobBool ? const Divider() : Container(),
                          budgetBool
                              ? ListTile(
                                  leading: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF163564),
                                      shape: BoxShape
                                          .circle, // Forma del contenedor
                                    ),
                                    padding: const EdgeInsets.all(
                                        8.0), // Espacio alrededor del icono
                                    child: const Icon(
                                      Icons.description_outlined,
                                      color: Colors.white, // Color del icono
                                      size: 24.0,
                                    ),
                                  ),
                                  title: Text(
                                    langdata.getValue(route: ['budget']),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_sharp,
                                  ),
                                  onTap: () {
                                    goToBudget(
                                      context,
                                      widget.changeLang,
                                      widget.mobileRouter,
                                    );
                                  },
                                )
                              : Container(),
                          budgetBool ? const Divider() : Container(),
                          paymentInformationBool
                              ? ListTile(
                                  leading: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF163564),
                                      shape: BoxShape
                                          .circle, // Forma del contenedor
                                    ),
                                    padding: const EdgeInsets.all(
                                        8.0), // Espacio alrededor del icono
                                    child: const Icon(
                                      Icons.monetization_on,
                                      color: Colors.white, // Color del icono
                                      size: 24.0,
                                    ),
                                  ),
                                  title: Text(
                                    langdata.getValue(
                                        route: ['payment_information']),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_sharp,
                                  ),
                                  onTap: () {
                                    savePayProject(
                                      context,
                                      namePayController,
                                      accountPayController,
                                      amountPayController,
                                      langdata
                                          .getValue(route: ['account_owner']),
                                      langdata
                                          .getValue(route: ['account_number']),
                                      langdata
                                          .getValue(route: ['account_amount']),
                                      widget.changeLang,
                                      loadProject,
                                      langdata.getValue(route: ['saved']),
                                      langdata.getValue(
                                          route: ['payment_information_saved']),
                                      langdata.getValue(
                                          route: ['payment_information']),
                                      projectIdSave,
                                      langdata.getValue(route: ['save']),
                                      userType,
                                    );
                                  },
                                )
                              : Container(),
                          paymentInformationBool
                              ? const Divider()
                              : Container(),
                          documentBool
                              ? ListTile(
                                  leading: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF163564),
                                      shape: BoxShape
                                          .circle, // Forma del contenedor
                                    ),
                                    padding: const EdgeInsets.all(
                                        8.0), // Espacio alrededor del icono
                                    child: const Icon(
                                      Icons.folder,
                                      color: Colors.white, // Color del icono
                                      size: 24.0,
                                    ),
                                  ),
                                  title: Text(
                                    langdata.getValue(route: ['documents']),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_sharp,
                                  ),
                                  onTap: () {
                                    goToDocuments(
                                      context,
                                      widget.changeLang,
                                      widget.mobileRouter,
                                    );
                                  },
                                )
                              : Container(),
                          documentBool ? const Divider() : Container(),
                          chatBool
                              ? ListTile(
                                  leading: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF163564),
                                      shape: BoxShape
                                          .circle, // Forma del contenedor
                                    ),
                                    padding: const EdgeInsets.all(
                                        8.0), // Espacio alrededor del icono
                                    child: const Icon(
                                      Icons.chat,
                                      color: Colors.white, // Color del icono
                                      size: 24.0,
                                    ),
                                  ),
                                  title: Text(
                                    langdata.getValue(route: ['chat']),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_sharp,
                                  ),
                                  onTap: () {
                                    goToChat(
                                      context,
                                      widget.changeLang,
                                      widget.mobileRouter,
                                    );
                                  },
                                )
                              : Container(),
                          chatBool ? const Divider() : Container(),
                          calendar
                              ? ListTile(
                                  leading: Container(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF163564),
                                      shape: BoxShape
                                          .circle, // Forma del contenedor
                                    ),
                                    padding: const EdgeInsets.all(
                                      8.0,
                                    ), // Espacio alrededor del icono
                                    child: const Icon(
                                      Icons.calendar_today,
                                      color: Colors.white, // Color del icono
                                      size: 24.0,
                                    ),
                                  ),
                                  title: Text(
                                    langdata.getValue(route: ['calendar']),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_sharp,
                                  ),
                                  onTap: () {
                                    goToCalendar(
                                      context,
                                      widget.changeLang,
                                      widget.mobileRouter,
                                    );
                                  },
                                )
                              : Container(),
                          calendar ? const Divider() : Container(),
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
