// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/home/components/databox.dart';
import 'package:timal/pages/home/components/project.dart';
import 'package:timal/pages/home/functions/pocketbase.dart';
import 'package:timal/pages/home/functions/utils.dart';
import 'package:timal/pages/notifications/notifications.dart';

class HomeWebView extends StatefulWidget {
  final void Function(int, {int? statusProject}) mobileRouter;
  final void Function(String) changeLang;
  const HomeWebView({
    super.key,
    required this.mobileRouter,
    required this.changeLang,
  });

  @override
  State<HomeWebView> createState() => _HomeWebViewState();
}

class _HomeWebViewState extends State<HomeWebView> {
  String name = '';
  List<dynamic> projectsArray = [];
  String userType = '';
  String totals = '0';
  String pending = '0';
  String completed = '0';
  String active = '0';
  bool loading = true;
  LatLng? selectedLocation;
  GoogleMapController? mapController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    loadInt();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> loadInt() async {
    if (context.mounted) {
      setState(() {
        loading = true;
      });
    }
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? type = prefs.getString('type');
    if (type.toString() == 'company') {
      final projects = await getLastProjects(
        context,
        widget.changeLang,
      );
      if (context.mounted) {
        if (projects['data'].isNotEmpty) {
          final xproject = projects['data'][0].toJson();
          await prefs.setString(
              'companyId',
              type == 'company'
                  ? xproject['company']
                  : xproject['expand']['project']['company']);
        }

        setState(() {
          projectsArray = projects['data'] as List<dynamic>;
          userType = projects['description'] as String;
          name = projects['name'] as String;
          totals = projects['totals'] as String;
          pending = projects['pending'] as String;
          completed = projects['completed'] as String;
          active = projects['active'] as String;
          if (projectsArray.isNotEmpty) {
            final firstProject = projectsArray[0].toJson();
            selectedLocation =
                getCoordinatesFromAddress(firstProject['address']);
          }
          loading = false;
        });
      }
    } else {
      final projects = await getLastProjectsByWorker(
        context,
        widget.changeLang,
      );
      if (context.mounted) {
        if (projects['data'].isNotEmpty) {
          final xproject = projects['data'][0].toJson();
          await prefs.setString(
              'companyId',
              type == 'company'
                  ? xproject['company']
                  : xproject['expand']['project']['company']);
        }
        setState(() {
          projectsArray = projects['data'] as List<dynamic>;
          userType = projects['description'] as String;
          name = projects['name'] as String;
          totals = projects['totals'] as String;
          pending = projects['pending'] as String;
          completed = projects['completed'] as String;
          active = projects['active'] as String;
          if (projectsArray.isNotEmpty) {
            final firstProject = projectsArray[0].toJson();
            selectedLocation = getCoordinatesFromAddress(userType == 'company'
                ? firstProject['address']
                : firstProject['expand']['project']['address']);
          }
          loading = false;
        });
      }
    }
  }

  void gotoProjects(int statusProject) {
    widget.mobileRouter(1, statusProject: statusProject);
  }

  void gotoNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NotificationsPage(
          changeLang: widget.changeLang,
          mobileRouter: widget.mobileRouter,
        ),
      ),
    );
  }

  LatLng getCoordinatesFromAddress(String address) {
    final RegExp regExp = RegExp(r"\[(-?\d+\.\d+),\s*(-?\d+\.\d+)\]");
    final match = regExp.firstMatch(address);
    double lat = double.parse(match!.group(1)!);
    double lon = double.parse(match.group(2)!);
    return LatLng(lat, lon); // Reemplaza con la lógica real
  }

  @override
  Widget build(BuildContext context) {
    return MultiStreamLanguage(
      screenRoute: const ['home'],
      builder: (c, langdata) => Scaffold(
        body: SafeArea(
          child: loading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF163564),
                  ),
                )
              : Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 40,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(
                            top: 10,
                          ),
                          child: Text(
                            name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.only(
                            bottom: 10,
                            top: 4,
                          ),
                          child: Text(
                            langdata.getValue(route: ['welcome']),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        if (selectedLocation != null)
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                  color:
                                      const Color.fromARGB(133, 230, 229, 229),
                                  width: 2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: SizedBox(
                              height: 450,
                              child: GoogleMap(
                                onMapCreated: (GoogleMapController controller) {
                                  mapController = controller;
                                },
                                initialCameraPosition: CameraPosition(
                                  target: selectedLocation!,
                                  zoom: 14,
                                ),
                                markers: {
                                  Marker(
                                    markerId:
                                        const MarkerId('selected-location'),
                                    position: selectedLocation!,
                                  ),
                                },
                                myLocationEnabled: false,
                                myLocationButtonEnabled: false,
                                mapType: MapType.terrain,
                              ),
                            ),
                          ),
                        Container(
                          margin: const EdgeInsets.only(
                            bottom: 0,
                            top: 0,
                          ),
                          child: SizedBox(
                            height: 90,
                            child: GestureDetector(
                              onPanUpdate: (details) {
                                _scrollController.position.moveTo(
                                  _scrollController.position.pixels -
                                      details.delta.dx,
                                );
                              },
                              child: ListView(
                                controller: _scrollController,
                                scrollDirection: Axis.horizontal,
                                children: projectsArray.map((projectElement) {
                                  dynamic project = projectElement.toJson();
                                  return InkWell(
                                    onTap: () {
                                      final address = userType == 'company'
                                          ? project['address']
                                          : project['expand']['project']
                                              ['address'];
                                      selectedLocation =
                                          getCoordinatesFromAddress(address);
                                      if (mapController != null &&
                                          selectedLocation != null) {
                                        mapController!.animateCamera(
                                          CameraUpdate.newLatLngZoom(
                                              selectedLocation!, 14),
                                        );
                                      }
                                      final index =
                                          projectsArray.indexOf(projectElement);
                                      const itemWidth = 365.0;
                                      final offset = index * itemWidth;
                                      _scrollController.animateTo(
                                        offset,
                                        duration:
                                            const Duration(milliseconds: 300),
                                        curve: Curves.easeInOut,
                                      );
                                      setState(() {});
                                    },
                                    onLongPress: () {
                                      goToProjectById(
                                        context,
                                        userType == 'company'
                                            ? project['id']
                                            : project['expand']['project']
                                                ['id'],
                                        widget.changeLang,
                                        widget.mobileRouter,
                                        userType == 'company'
                                            ? project['company']
                                            : project['expand']['project']
                                                ['company'],
                                      );
                                    },
                                    child: ProjectComponent(
                                      img: project['img'] == ''
                                          ? project['img']
                                          : userType == 'company'
                                              ? 'https://api.timaljob.com/api/files/${project['collectionId']}/${project['id']}/${project['img']}'
                                              : 'https://api.timaljob.com/api/files/${project['expand']['project']['collectionId']}/${project['expand']['project']['id']}/${project['expand']['project']['img']}',
                                      title: userType == 'company'
                                          ? capitalizeFirstLetter(
                                              project['name'])
                                          : capitalizeFirstLetter(
                                              project['expand']['project']
                                                  ['name']),
                                      subtitle: userType == 'company'
                                          ? project['address']
                                          : project['expand']['project']
                                              ['address'],
                                      id: userType == 'company'
                                          ? project['id']
                                          : project['expand']['project']['id'],
                                      changeLang: widget.changeLang,
                                      mobileRouter: widget.mobileRouter,
                                      companyId: userType == 'company'
                                          ? project['company']
                                          : project['expand']['project']
                                              ['company'],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ),
                        const Divider(
                          color: Color.fromARGB(219, 236, 236, 236),
                        ),
                        Container(
                          margin: const EdgeInsets.only(
                            top: 20,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                langdata.getValue(route: ['last_projects']),
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  widget.mobileRouter(1);
                                },
                                child: Text(
                                  langdata.getValue(route: ['view_all']),
                                  style: const TextStyle(
                                    color: Color(0xFF163564),
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.symmetric(
                            vertical: 20,
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  InkWell(
                                    onTap: () => gotoProjects(1),
                                    child: DataBoxComponent(
                                      title: totals,
                                      subtitle: langdata
                                          .getValue(route: ['total_earning']),
                                      icondata: Icons.done_all_outlined,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => gotoProjects(2),
                                    child: DataBoxComponent(
                                      title: pending,
                                      subtitle: langdata
                                          .getValue(route: ['total_services']),
                                      icondata:
                                          Icons.miscellaneous_services_outlined,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 12,
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  InkWell(
                                    onTap: () => gotoProjects(3),
                                    child: DataBoxComponent(
                                      title: completed,
                                      subtitle: langdata
                                          .getValue(route: ['end_services']),
                                      icondata: Icons.last_page_outlined,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => gotoProjects(1),
                                    child: DataBoxComponent(
                                      title: active,
                                      subtitle: langdata
                                          .getValue(route: ['my_services']),
                                      icondata: Icons.person_pin_outlined,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        /*  Container(
                          margin: const EdgeInsets.symmetric(
                            vertical: 10,
                          ),
                          child: Column(
                            children: projectsArray.map((projectElement) {
                              final project = projectElement.toJson();
                              return Container(
                                margin: const EdgeInsets.symmetric(
                                  vertical: 2,
                                ),
                                child: ProjectComponent(
                                  img: project['img'] == ''
                                      ? project['img']
                                      : userType == 'company'
                                          ? 'https://api.timaljob.com/api/files/${project['collectionId']}/${project['id']}/${project['img']}'
                                          : 'https://api.timaljob.com/api/files/${project['expand']['project']['collectionId']}/${project['expand']['project']['id']}/${project['expand']['project']['img']}',
                                  title: userType == 'company'
                                      ? capitalizeFirstLetter(project['name'])
                                      : capitalizeFirstLetter(
                                          project['expand']['project']['name']),
                                  subtitle: userType == 'company'
                                      ? 'Client: ${project['client']}'
                                      : 'Client: ${project['expand']['project']['client']}',
                                  id: userType == 'company'
                                      ? project['id']
                                      : project['expand']['project']['id'],
                                  changeLang: widget.changeLang,
                                  mobileRouter: widget.mobileRouter,
                                  companyId: userType == 'company'
                                      ? project['company']
                                      : project['expand']['project']['company'],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      */
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
