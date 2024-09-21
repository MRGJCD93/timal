import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:fluid_dialog/fluid_dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:timal/pages/company_profile/functions/pocketbase.dart';
import 'package:timal/pages/company_profile/functions/utils.dart';

void successAlert(
  BuildContext context,
  String title,
  String subtitle,
) {
  QuickAlert.show(
    context: context,
    width: kIsWeb ? 500 : double.infinity,
    type: QuickAlertType.success,
    title: title,
    text: subtitle,
    confirmBtnText: 'OK',
    confirmBtnTextStyle: const TextStyle(
      color: Colors.white,
    ),
    confirmBtnColor: const Color(0xFF163564),
  );
}

Future<void> editCompany(
  BuildContext context,
  String profilePic,
  TextEditingController nameCompanyController,
  TextEditingController emailCompanyController,
  TextEditingController phoneCompanyController,
  String labelCompanyName,
  String labelEmailCompany,
  String labelPhoneCompany,
  void Function(String) changeLang,
  Future<void> Function() initload,
  String saveTitle,
  String saveSubtitle,
  String title,
  String btnSave, {
  bool first = false,
  dynamic image = '',
}) async {
  await showDialog(
    context: context,
    builder: (context) {
      String currentProfilePic = profilePic;
      bool loadnewimg = first;
      bool loading = first;
      dynamic newImage = image;
      dynamic byteImg = image;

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
                        Stack(
                          children: [
                            ClipOval(
                              child: currentProfilePic == ''
                                  ? loadnewimg
                                      ? Image.memory(
                                          byteImg,
                                          height: 180,
                                          width: 180,
                                        )
                                      : Image.asset(
                                          'assets/images/profile_pic.png',
                                          height: 180,
                                          width: 180,
                                        )
                                  : FastCachedImage(
                                      url: currentProfilePic,
                                      height: 180,
                                      width: 180,
                                      fit: BoxFit.cover,
                                      fadeInDuration:
                                          const Duration(microseconds: 1),
                                      errorBuilder:
                                          (context, exception, stacktrace) {
                                        return Text(stacktrace.toString());
                                      },
                                      loadingBuilder: (context, progress) {
                                        return Center(
                                          child: Container(
                                            margin: const EdgeInsets.symmetric(
                                                vertical: 5),
                                            child: SizedBox(
                                              width: 180,
                                              height: 180,
                                              child: CircularProgressIndicator(
                                                color: const Color(0xFF64b5f6),
                                                value: progress
                                                    .progressPercentage.value,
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
                              child: GestureDetector(
                                onTap: () async {
                                  final imagenLoad = await selectImage();
                                  Uint8List imageBytes =
                                      await imagenLoad.readAsBytes();
                                  if (context.mounted) {
                                    setState(() {
                                      currentProfilePic = '';
                                      loadnewimg = true;
                                      newImage = imagenLoad;
                                      byteImg = imageBytes;
                                    });
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: const BoxDecoration(
                                    color: Colors.blueGrey,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.edit,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: nameCompanyController,
                          decoration: InputDecoration(
                            labelText: labelCompanyName,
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
                            suffixIcon: const Icon(Icons.business),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: emailCompanyController,
                          decoration: InputDecoration(
                            labelText: labelEmailCompany,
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
                            suffixIcon: const Icon(Icons.email),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: phoneCompanyController,
                          decoration: InputDecoration(
                            labelText: labelPhoneCompany,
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
                            suffixIcon: const Icon(Icons.phone),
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
                            await saveCompanyProfile(
                              context,
                              changeLang,
                              saveTitle,
                              saveSubtitle,
                              newImage,
                              byteImg,
                              nameCompanyController.value.text,
                              emailCompanyController.value.text,
                              phoneCompanyController.value.text,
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

Future<void> editCompanyAddress(
  BuildContext context,
  TextEditingController addressCompanyController,
  TextEditingController cityCompanyController,
  TextEditingController stateCompanyController,
  TextEditingController countryCompanyController,
  String labelAddressCompany,
  String labelCityCompany,
  String labelStateCompany,
  String labelCountryCompany,
  void Function(String) changeLang,
  Future<void> Function() initload,
  String saveTitle,
  String saveSubtitle,
  String title,
  String companyId,
  String btnSave, {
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
              height: 500,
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
                          controller: addressCompanyController,
                          decoration: InputDecoration(
                            labelText: labelAddressCompany,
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
                              Icons.home,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: cityCompanyController,
                          decoration: InputDecoration(
                            labelText: labelCityCompany,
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
                              Icons.location_city,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: stateCompanyController,
                          decoration: InputDecoration(
                            labelText: labelStateCompany,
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
                              Icons.map,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: countryCompanyController,
                          decoration: InputDecoration(
                            labelText: labelCountryCompany,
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
                              Icons.language,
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
                            await saveCompanyAddress(
                              context,
                              changeLang,
                              saveTitle,
                              saveSubtitle,
                              addressCompanyController.value.text,
                              cityCompanyController.value.text,
                              stateCompanyController.value.text,
                              countryCompanyController.value.text,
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
