import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:timal/pages/profile/functions/alerts.dart';
import 'package:timal/pages/profile/functions/pocketbase.dart';
import 'package:timal/pages/profile/functions/utils.dart';

class ProfilePage extends StatefulWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const ProfilePage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool loading = true;
  bool loadingPic = false;
  String profiePic = 'empty';
  Map<String, dynamic> userData = {};

  @override
  void initState() {
    super.initState();
    loadInit();
  }

  Future<void> loadInit() async {
    if (context.mounted) {
      setState(() {
        loading = true;
      });
    }
    String pic = await getProfilePic(context, widget.changeLang);
    // ignore: use_build_context_synchronously
    Map<String, dynamic> user = await getUserData(context, widget.changeLang);
    if (context.mounted) {
      setState(() {
        profiePic = pic;
        userData = user;
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return MultiStreamLanguage(
        screenRoute: const ['profile'],
        builder: (c, langdata) => Scaffold(
          appBar: AppBar(
            backgroundColor: loading ? Colors.transparent : Colors.black,
            title: Container(),
            leading: Container(),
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
                                    vertical: 5,
                                    horizontal: 16,
                                  ),
                                  child: Column(
                                    children: [
                                      Stack(
                                        children: [
                                          loadingPic
                                              ? const Center(
                                                  child: SizedBox(
                                                    height: 180,
                                                    width: 180,
                                                    child:
                                                        CircularProgressIndicator(
                                                      color: Color(0xFF163564),
                                                    ),
                                                  ),
                                                )
                                              : ClipOval(
                                                  child: profiePic == 'empty'
                                                      ? Image.asset(
                                                          'assets/images/profile_pic.png',
                                                          height: 180,
                                                          width: 180,
                                                        )
                                                      : FastCachedImage(
                                                          url: profiePic,
                                                          height: 180,
                                                          width: 180,
                                                          fit: BoxFit.cover,
                                                          fadeInDuration:
                                                              const Duration(
                                                                  microseconds:
                                                                      1),
                                                          errorBuilder:
                                                              (context,
                                                                  exception,
                                                                  stacktrace) {
                                                            return Text(
                                                                stacktrace
                                                                    .toString());
                                                          },
                                                          loadingBuilder:
                                                              (context,
                                                                  progress) {
                                                            return Center(
                                                              child: Container(
                                                                margin:
                                                                    const EdgeInsets
                                                                        .symmetric(
                                                                  vertical: 5,
                                                                ),
                                                                child: SizedBox(
                                                                  width: 180,
                                                                  height: 180,
                                                                  child:
                                                                      CircularProgressIndicator(
                                                                    color: Colors
                                                                            .blue[
                                                                        300],
                                                                    value: progress
                                                                        .progressPercentage
                                                                        .value,
                                                                  ),
                                                                ),
                                                              ),
                                                            );
                                                          },
                                                        ),
                                                ),
                                          Positioned(
                                            bottom: 10,
                                            right: 10,
                                            child: loadingPic
                                                ? Container()
                                                : GestureDetector(
                                                    onTap: () async {
                                                      if (context.mounted) {
                                                        setState(() {
                                                          loadingPic = true;
                                                        });
                                                      }
                                                      await saveProfilePic(
                                                        context,
                                                        widget.changeLang,
                                                        langdata.getValue(
                                                            route: [
                                                              'pic_title'
                                                            ]),
                                                        langdata.getValue(
                                                            route: [
                                                              'pic_subtitle'
                                                            ]),
                                                      );
                                                      loadInit();
                                                      if (context.mounted) {
                                                        setState(() {
                                                          loadingPic = false;
                                                        });
                                                      }
                                                    },
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              8),
                                                      decoration:
                                                          const BoxDecoration(
                                                        color: Colors.white,
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: const Icon(
                                                        Icons.edit,
                                                        color:
                                                            Color(0xFF163564),
                                                      ),
                                                    ),
                                                  ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      Text(
                                        userData['name'],
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 24,
                                        ),
                                      ),
                                      const SizedBox(
                                        height: 8,
                                      ),
                                      Text(
                                        userData['email'],
                                        style: const TextStyle(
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
                                        const Color.fromARGB(21, 238, 238, 238),
                                  ),
                                  color: const Color(0xFF163564),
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
                                              color: Colors.white70,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(
                                            height: 6,
                                          ),
                                          Text(
                                            userData['updated'],
                                            style: const TextStyle(
                                              color: Colors.white,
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
                                        color:
                                            Color.fromARGB(135, 239, 237, 237),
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
                                            langdata
                                                .getValue(route: ['created']),
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(
                                            height: 6,
                                          ),
                                          Text(
                                            userData['created'],
                                            style: const TextStyle(
                                              color: Colors.white,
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
                                  Icons.folder_open,
                                  size: 28,
                                ),
                                title: Text(
                                  langdata.getValue(route: ['legal']),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                onTap: () {
                                  gotoLegal(
                                    context,
                                    widget.mobileRouter,
                                  );
                                },
                              ),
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
                                onTap: () async {
                                  await recoveryPass();
                                  if (!context.mounted) return;
                                  emailRecoveryAlert(
                                    context,
                                    langdata.getValue(
                                        route: ['email_recovery_title']),
                                    langdata.getValue(
                                        route: ['email_recovery_subtitle']),
                                  );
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
    } else {
      return MultiStreamLanguage(
        screenRoute: const ['profile'],
        builder: (c, langdata) => Scaffold(
          appBar: AppBar(
            backgroundColor: loading ? Colors.transparent : Colors.black,
            title: Container(),
            leading: Container(),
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
                                    vertical: 5,
                                    horizontal: 16,
                                  ),
                                  child: Column(
                                    children: [
                                      Stack(
                                        children: [
                                          loadingPic
                                              ? const Center(
                                                  child: SizedBox(
                                                    height: 180,
                                                    width: 180,
                                                    child:
                                                        CircularProgressIndicator(
                                                      color: Color(0xFF163564),
                                                    ),
                                                  ),
                                                )
                                              : ClipOval(
                                                  child: profiePic == 'empty'
                                                      ? Image.asset(
                                                          'assets/images/profile_pic.png',
                                                          height: 180,
                                                          width: 180,
                                                        )
                                                      : FastCachedImage(
                                                          url: profiePic,
                                                          height: 180,
                                                          width: 180,
                                                          fit: BoxFit.cover,
                                                          fadeInDuration:
                                                              const Duration(
                                                                  microseconds:
                                                                      1),
                                                          errorBuilder:
                                                              (context,
                                                                  exception,
                                                                  stacktrace) {
                                                            return Text(
                                                                stacktrace
                                                                    .toString());
                                                          },
                                                          loadingBuilder:
                                                              (context,
                                                                  progress) {
                                                            return Center(
                                                              child: Container(
                                                                margin:
                                                                    const EdgeInsets
                                                                        .symmetric(
                                                                  vertical: 5,
                                                                ),
                                                                child: SizedBox(
                                                                  width: 180,
                                                                  height: 180,
                                                                  child:
                                                                      CircularProgressIndicator(
                                                                    color: Colors
                                                                            .blue[
                                                                        300],
                                                                    value: progress
                                                                        .progressPercentage
                                                                        .value,
                                                                  ),
                                                                ),
                                                              ),
                                                            );
                                                          },
                                                        ),
                                                ),
                                          Positioned(
                                            bottom: 10,
                                            right: 10,
                                            child: loadingPic
                                                ? Container()
                                                : GestureDetector(
                                                    onTap: () async {
                                                      if (context.mounted) {
                                                        setState(() {
                                                          loadingPic = true;
                                                        });
                                                      }
                                                      await saveProfilePic(
                                                        context,
                                                        widget.changeLang,
                                                        langdata.getValue(
                                                            route: [
                                                              'pic_title'
                                                            ]),
                                                        langdata.getValue(
                                                            route: [
                                                              'pic_subtitle'
                                                            ]),
                                                      );
                                                      loadInit();
                                                      if (context.mounted) {
                                                        setState(() {
                                                          loadingPic = false;
                                                        });
                                                      }
                                                    },
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              8),
                                                      decoration:
                                                          const BoxDecoration(
                                                        color: Colors.white,
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: const Icon(
                                                        Icons.edit,
                                                        color:
                                                            Color(0xFF163564),
                                                      ),
                                                    ),
                                                  ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      Text(
                                        userData['name'],
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 24,
                                        ),
                                      ),
                                      const SizedBox(
                                        height: 8,
                                      ),
                                      Text(
                                        userData['email'],
                                        style: const TextStyle(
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
                                        const Color.fromARGB(68, 238, 238, 238),
                                  ),
                                  color: const Color(0xFF163564),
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
                                              color: Colors.white54,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(
                                            height: 6,
                                          ),
                                          Text(
                                            userData['updated'],
                                            style: const TextStyle(
                                              color: Colors.white,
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
                                        color:
                                            Color.fromARGB(135, 239, 237, 237),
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
                                            langdata
                                                .getValue(route: ['created']),
                                            style: const TextStyle(
                                              color: Colors.white54,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(
                                            height: 6,
                                          ),
                                          Text(
                                            userData['created'],
                                            style: const TextStyle(
                                              color: Colors.white,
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
                                  Icons.folder_open,
                                  size: 28,
                                ),
                                title: Text(
                                  langdata.getValue(route: ['legal']),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                onTap: () {
                                  gotoLegal(
                                    context,
                                    widget.mobileRouter,
                                  );
                                },
                              ),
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
                                onTap: () async {
                                  await recoveryPass();
                                  if (!context.mounted) return;
                                  emailRecoveryAlert(
                                    context,
                                    langdata.getValue(
                                        route: ['email_recovery_title']),
                                    langdata.getValue(
                                        route: ['email_recovery_subtitle']),
                                  );
                                },
                              ),
                              userData['type'] == 'company'
                                  ? ListTile(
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
                                        goToCompany(
                                          context,
                                          langdata.getValue(route: ['company']),
                                          widget.changeLang,
                                          widget.mobileRouter,
                                        );
                                      },
                                    )
                                  : Container(),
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
                                  closeSession(
                                    context,
                                    widget.changeLang,
                                  );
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
}
