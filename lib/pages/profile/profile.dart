import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:timal/pages/profile/functions/alerts.dart';

class ProfilePage extends StatefulWidget {
  final void Function(String) changeLang;
  const ProfilePage({
    super.key,
    required this.changeLang,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadInit();
  }

  void loadInit() {
    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    return MultiStreamLanguage(
      screenRoute: const ['profile'],
      builder: (c, langdata) => Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: Container(),
          leading: Container(),
        ),
        body: SafeArea(
          child: loading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: Colors.blue,
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            padding: const EdgeInsets.only(
                              bottom: 65,
                            ),
                            child: Container(
                              padding: const EdgeInsets.only(
                                bottom: 70,
                              ),
                              color: Colors.black,
                              width: double.infinity,
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Column(
                                  children: [
                                    Stack(
                                      children: [
                                        ClipOval(
                                          child: FastCachedImage(
                                            url:
                                                'https://letsenhance.io/static/03620c83508fc72c6d2b218c7e304ba5/11499/UpscalerAfter.jpg',
                                            height: 180,
                                            width: 180,
                                            fit: BoxFit.cover,
                                            fadeInDuration:
                                                const Duration(microseconds: 1),
                                            errorBuilder: (context, exception,
                                                stacktrace) {
                                              return Text(
                                                  stacktrace.toString());
                                            },
                                            loadingBuilder:
                                                (context, progress) {
                                              return Center(
                                                child: SizedBox(
                                                  width: 80,
                                                  height: 80,
                                                  child:
                                                      CircularProgressIndicator(
                                                    color: Colors.blue[300],
                                                    value: progress
                                                        .progressPercentage
                                                        .value,
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                        Positioned(
                                          bottom: 10,
                                          right: 10,
                                          child: GestureDetector(
                                            onTap: () {
                                              // Aquí agregas la lógica para cambiar la imagen
                                              print(
                                                  "Icono de lápiz presionado");
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.all(8),
                                              decoration: const BoxDecoration(
                                                color: Colors.white,
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(
                                                Icons.edit,
                                                color: Colors.blue,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    const Text(
                                      'Nombre Apellido',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 24,
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 8,
                                    ),
                                    const Text(
                                      'Correo@electronico',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 40,
                            left: 40,
                            child: Container(
                              height: 120,
                              width: screenWidth / 1.5,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color:
                                      const Color.fromARGB(217, 238, 238, 238),
                                ),
                                color: const Color.fromARGB(255, 251, 201, 139),
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(
                                    4,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    margin: const EdgeInsets.symmetric(
                                      vertical: 10,
                                      horizontal: 20,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          langdata.getValue(route: ['last']),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(
                                          height: 6,
                                        ),
                                        const Text(
                                          '2024-07-18',
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Text(
                                    '|',
                                    style: TextStyle(
                                      color: Color.fromARGB(135, 239, 237, 237),
                                      fontSize: 30,
                                    ),
                                  ),
                                  Container(
                                    margin: const EdgeInsets.symmetric(
                                      vertical: 10,
                                      horizontal: 30,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          langdata.getValue(route: ['created']),
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(
                                          height: 6,
                                        ),
                                        const Text(
                                          '2024-07-18',
                                          style: TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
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
                      Container(
                        margin: const EdgeInsets.only(
                          top: 20,
                        ),
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(
                                Icons.language,
                                size: 28,
                              ),
                              title: Text(
                                langdata.getValue(route: ['languaje']),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onTap: () {
                                langAlert(
                                  context,
                                  widget.changeLang,
                                );
                              },
                            ),
                            ListTile(
                              leading: const Icon(
                                Icons.password,
                                size: 28,
                              ),
                              title: Text(
                                langdata.getValue(route: ['password']),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onTap: () {
                                print('object');
                              },
                            ),
                            ListTile(
                              leading: const Icon(
                                Icons.business_outlined,
                                size: 28,
                              ),
                              title: Text(
                                langdata.getValue(route: ['company']),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onTap: () {
                                print('object');
                              },
                            ),
                            ListTile(
                              leading: const Icon(
                                Icons.exit_to_app_outlined,
                                size: 28,
                              ),
                              title: Text(
                                langdata.getValue(route: ['logout']),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onTap: () {
                                print('object');
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
