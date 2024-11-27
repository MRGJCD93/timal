import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:maps_launcher/maps_launcher.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/login/login.dart';
import 'package:timal/pages/projects/functions/utils.dart';
import 'package:url_launcher/url_launcher.dart';

final pb = PocketBase("https://api.timaljob.com");

class InfoJobMainPage extends StatefulWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const InfoJobMainPage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  State<InfoJobMainPage> createState() => _InfoJobMainPageState();
}

class _InfoJobMainPageState extends State<InfoJobMainPage> {
  bool loading = true;
  String client = '';
  String job = '';
  String description = '';
  String date = '';
  String hour = '';
  String address = '';
  double latitud = 0;
  double longitud = 0;
  String id = '';

  // Latitud y longitud recibidas

  // Crear el marcador inicial
  late final Marker _marcador = Marker(
    markerId: const MarkerId('marcador_inicial'),
    position: LatLng(latitud, longitud),
    infoWindow: InfoWindow(
      title: 'Ubicación marcada',
      snippet: '$latitud, $longitud',
    ),
  );

  @override
  void initState() {
    super.initState();
    loadInfo();
  }

  Future<void> closeSession(
    BuildContext context,
    void Function(String) changeLang,
  ) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('loginpage', false);
    await prefs.remove('token');
    await prefs.remove('model');
    await prefs.remove('email');
    pb.authStore.clear();

    if (!kIsWeb) {
      await OneSignal.logout();
    }

    Navigator.pushAndRemoveUntil(
      // ignore: use_build_context_synchronously
      context,
      MaterialPageRoute(
        builder: (context) => LoginPage(
          changeLang: changeLang,
        ),
      ),
      (Route<dynamic> route) => false,
    );
  }

  Future<void> loadInfo() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? model = prefs.getString('model');
      final String? token = prefs.getString('token');
      final String? infomationId = prefs.getString('informationId');

      setState(() {
        id = infomationId.toString();
      });

      pb.authStore.save(
        token.toString(),
        model.toString(),
      );

      if (!pb.authStore.isValid) {
        closeSession(
          // ignore: use_build_context_synchronously
          context,
          widget.changeLang,
        );
      }

      final record = await pb.collection('booking_job').getOne(
            id,
            expand: 'project',
          );

      if (record.id == id) {
        dynamic dataInfo = record.toJson();
        final RegExp regExp = RegExp(r"\[(-?\d+\.\d+),\s*(-?\d+\.\d+)\]");
        final match =
            regExp.firstMatch(dataInfo['expand']['project']['address']);
        double lat = double.parse(match!.group(1)!);
        double lon = double.parse(match.group(2)!);
        //print(record);
        setState(() {
          latitud = lat;
          longitud = lon;
          client =
              capitalizeFirstLetter(dataInfo['expand']['project']['client']);
          job = capitalizeFirstLetter(dataInfo['job']);
          description = capitalizeFirstLetter(dataInfo['description']);
          date = dataInfo['date'];
          hour = dataInfo['hour'];
          address =
              capitalizeFirstLetter(dataInfo['expand']['project']['address']);
          loading = false;
        });
      }
    } catch (e) {
      QuickAlert.show(
        // ignore: use_build_context_synchronously
        context: context,
        width: kIsWeb ? 500 : double.infinity,
        type: QuickAlertType.error,
        title: "Error",
        text: e.toString(),
        confirmBtnText: 'OK',
        confirmBtnTextStyle: const TextStyle(
          color: Colors.white,
        ),
        confirmBtnColor: const Color(0xFF163564),
      );
    }
  }

  void _openInMaps(double lat, double lon) async {
    final googleMapsScheme = 'googlemaps://?q=$lat,$lon';
    final wazeScheme = 'waze://?ll=$lat,$lon&navigate=yes';

    // Verifica si Waze está instalado; si no, abre Google Maps
    if (await canLaunchUrl(Uri.parse(wazeScheme))) {
      await launchUrl(Uri.parse(wazeScheme),
          mode: LaunchMode.externalApplication);
    } else if (await canLaunchUrl(Uri.parse(googleMapsScheme))) {
      await launchUrl(Uri.parse(googleMapsScheme),
          mode: LaunchMode.externalApplication);
    } else {
      MapsLauncher.launchCoordinates(lat, lon);
    }
  }

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return MultiStreamLanguage(
        screenRoute: const ['info_job'],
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
                widget.mobileRouter(2);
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
                : Center(
                    child: Container(
                      margin: const EdgeInsets.only(
                        top: 30,
                        bottom: 30,
                      ),
                      width: 1000,
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(
                              Icons.person,
                              size: 28,
                            ),
                            title: Text(
                              langdata.getValue(route: ['client']),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(client),
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.work,
                              size: 28,
                            ),
                            title: Text(
                              langdata.getValue(route: ['job']),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(job),
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.text_fields,
                              size: 28,
                            ),
                            title: Text(
                              langdata.getValue(route: ['description']),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(description),
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.date_range,
                              size: 28,
                            ),
                            title: Text(
                              langdata.getValue(route: ['date']),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(date),
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.hourglass_empty,
                              size: 28,
                            ),
                            title: Text(
                              langdata.getValue(route: ['hour']),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(hour),
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.map,
                              size: 28,
                            ),
                            title: Text(
                              langdata.getValue(route: ['address']),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(address),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Expanded(
                            child: GoogleMap(
                              initialCameraPosition: CameraPosition(
                                target: LatLng(latitud,
                                    longitud), // Posición inicial del mapa
                                zoom: 15.0, // Nivel de zoom
                              ),
                              markers: {
                                _marcador
                              }, // Mostrar el marcador en la ubicación
                              onMapCreated: (GoogleMapController controller) {},
                              myLocationButtonEnabled: false,
                              onTap: (argument) {
                                _openInMaps(latitud, longitud);
                              },
                            ),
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
        screenRoute: const ['info_job'],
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
                : Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.person,
                          size: 28,
                        ),
                        title: Text(
                          langdata.getValue(route: ['client']),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(client),
                      ),
                      ListTile(
                        leading: const Icon(
                          Icons.work,
                          size: 28,
                        ),
                        title: Text(
                          langdata.getValue(route: ['job']),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(job),
                      ),
                      ListTile(
                        leading: const Icon(
                          Icons.text_fields,
                          size: 28,
                        ),
                        title: Text(
                          langdata.getValue(route: ['description']),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(description),
                      ),
                      ListTile(
                        leading: const Icon(
                          Icons.date_range,
                          size: 28,
                        ),
                        title: Text(
                          langdata.getValue(route: ['date']),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(date),
                      ),
                      ListTile(
                        leading: const Icon(
                          Icons.hourglass_empty,
                          size: 28,
                        ),
                        title: Text(
                          langdata.getValue(route: ['hour']),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(hour),
                      ),
                      ListTile(
                        leading: const Icon(
                          Icons.map,
                          size: 28,
                        ),
                        title: Text(
                          langdata.getValue(route: ['address']),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(address),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Expanded(
                        child: GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: LatLng(
                                latitud, longitud), // Posición inicial del mapa
                            zoom: 15.0, // Nivel de zoom
                          ),
                          markers: {
                            _marcador
                          }, // Mostrar el marcador en la ubicación
                          onMapCreated: (GoogleMapController controller) {},
                          myLocationButtonEnabled: false,
                          onTap: (argument) {
                            _openInMaps(latitud, longitud);
                          },
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      );
    }
  }
}
