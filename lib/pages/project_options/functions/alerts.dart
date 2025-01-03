import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:fluid_dialog/fluid_dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:map_location_picker/map_location_picker.dart';
import 'package:mime/mime.dart';
import 'package:timal/pages/project_options/functions/pocketbase.dart';

Future<void> updateProject(
  BuildContext context,
  TextEditingController nameController,
  TextEditingController descriptionController,
  TextEditingController addressController,
  TextEditingController clientController,
  String labelName,
  String labelDescription,
  String labelAddress,
  String labelClient,
  void Function(String) changeLang,
  Future<void> Function() initload,
  String saveTitle,
  String saveSubtitle,
  String title,
  String proyectId,
  String btnSave,
  String textSelect,
  String userType,
  String searchText, {
  bool first = false,
  dynamic profiePic = 'empty',
  String? typePic = '',
  String? namePic = '',
  String? selectedValue = 'Pending',
  int? indexSelectedValue = 2,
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
              height: 680,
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
                              child: profiePic == 'empty'
                                  ? Image.asset(
                                      'assets/images/newproject.png',
                                      height: 100,
                                      width: 100,
                                    )
                                  : typePic == ''
                                      ? FastCachedImage(
                                          url: profiePic,
                                          height: 100,
                                          width: 100,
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
                                                margin:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 5,
                                                ),
                                                child: SizedBox(
                                                  width: 100,
                                                  height: 100,
                                                  child:
                                                      CircularProgressIndicator(
                                                    color:
                                                        const Color(0xFF64b5f6),
                                                    value: progress
                                                        .progressPercentage
                                                        .value,
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        )
                                      : Image.memory(
                                          profiePic,
                                          height: 100,
                                          width: 100,
                                        ),
                            ),
                            Positioned(
                              bottom: 3,
                              right: 5,
                              child: GestureDetector(
                                onTap: () async {
                                  if (userType == 'company' ||
                                      userType == 'manager') {
                                    Uint8List imageBytes;
                                    String? mimeType;
                                    String? imgName;
                                    final ImagePicker picker = ImagePicker();
                                    final XFile? image = await picker.pickImage(
                                      source: ImageSource.gallery,
                                    );
                                    if (image == null) {
                                      debugPrint(
                                          'No se seleccionó ningún archivo.');
                                      return;
                                    } else {
                                      mimeType = lookupMimeType(image.name);
                                      imageBytes = await image.readAsBytes();
                                      imgName = image.name;
                                    }
                                    if (context.mounted) {
                                      setState(() {
                                        namePic = imgName;
                                        typePic = mimeType;
                                        profiePic = imageBytes;
                                      });
                                    }
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.edit,
                                    color: Color(0xFF163564),
                                    size: 22,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          readOnly:
                              userType == 'company' || userType == 'manager'
                                  ? false
                                  : true,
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
                              Icons.text_fields,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          readOnly:
                              userType == 'company' || userType == 'manager'
                                  ? false
                                  : true,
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
                              Icons.text_fields,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: addressController,
                          decoration: InputDecoration(
                            labelText: labelAddress,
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
                              Icons.home_filled,
                            ),
                          ),
                          readOnly: true,
                          onTap: () async {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) {
                                  return MapLocationPicker(
                                    //searchController: addressController,
                                    hideBackButton: true,
                                    hideMapTypeButton: true,
                                    hideLocationButton: true,
                                    searchHintText: searchText,
                                    apiKey:
                                        "AIzaSyBcUtTLnW291EFWPCEbGVpqLDr7PaEZ5_k",
                                    popOnNextButtonTaped: true,
                                    currentLatLng:
                                        const LatLng(39.7877156, -86.1630189),
                                    debounceDuration:
                                        const Duration(milliseconds: 500),
                                    onNext: (GeocodingResult? result) {
                                      if (result != null) {
                                        String address =
                                            result.formattedAddress ?? "Null";
                                        String location =
                                            result.geometry.location.toString();
                                        String combined =
                                            "$address [$location]";
                                        addressController.value =
                                            TextEditingValue(text: combined);
                                      }
                                    },
                                    /* onSuggestionSelected:
                                        (PlacesDetailsResponse? result) {
                                      if (result != null) {
                                        print(result.htmlAttributions);
                                        print(result.result);
                                        print(result.errorMessage);
                                        print(result.status);
                                      }
                                    }, */
                                  );
                                },
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          readOnly:
                              userType == 'company' || userType == 'manager'
                                  ? false
                                  : true,
                          controller: clientController,
                          decoration: InputDecoration(
                            labelText: labelClient,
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
                              Icons.person,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        userType == 'company' || userType == 'manager'
                            ? DropdownButtonFormField<String>(
                                value: selectedValue,
                                items: [
                                  'Pending',
                                  'Active',
                                  'Complete',
                                  'Cancelled',
                                  'Delete'
                                ].map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value),
                                  );
                                }).toList(),
                                onChanged: (newValue) {
                                  if (userType == 'company' ||
                                      userType == 'manager') {
                                    if (newValue == 'Pending') {
                                      if (context.mounted) {
                                        setState(() {
                                          selectedValue = newValue;
                                          indexSelectedValue = 2;
                                        });
                                      }
                                    } else if (newValue == 'Active') {
                                      if (context.mounted) {
                                        setState(() {
                                          selectedValue = newValue;
                                          indexSelectedValue = 1;
                                        });
                                      }
                                    } else if (newValue == 'Complete') {
                                      if (context.mounted) {
                                        setState(() {
                                          selectedValue = newValue;
                                          indexSelectedValue = 3;
                                        });
                                      }
                                    } else if (newValue == 'Cancelled') {
                                      if (context.mounted) {
                                        setState(() {
                                          selectedValue = newValue;
                                          indexSelectedValue = 4;
                                        });
                                      }
                                    } else if (newValue == 'Delete') {
                                      if (context.mounted) {
                                        setState(() {
                                          selectedValue = newValue;
                                          indexSelectedValue = 0;
                                        });
                                      }
                                    }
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
                                  fillColor:
                                      const Color.fromARGB(124, 219, 217, 217),
                                  contentPadding: const EdgeInsets.symmetric(
                                      vertical: 8.0, horizontal: 12.0),
                                  labelStyle: const TextStyle(
                                      color: Colors.black, fontSize: 16.0),
                                ),
                                style: const TextStyle(
                                    color: Colors.black, fontSize: 16.0),
                                dropdownColor: Colors.white,
                              )
                            : Container(),
                        const SizedBox(height: 16),
                        userType == 'company' || userType == 'manager'
                            ? const SizedBox(height: 20)
                            : Container(),
                        userType == 'company' || userType == 'manager'
                            ? MaterialButton(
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
                                  await updateProjectDB(
                                    context,
                                    changeLang,
                                    saveTitle,
                                    saveSubtitle,
                                    typePic,
                                    namePic,
                                    profiePic,
                                    nameController.value.text,
                                    descriptionController.value.text,
                                    addressController.value.text,
                                    clientController.value.text,
                                    indexSelectedValue!,
                                    proyectId,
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
                              )
                            : Container(),
                        userType == 'company' || userType == 'manager'
                            ? const SizedBox(height: 16)
                            : Container(),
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

Future<void> savePayProject(
  BuildContext context,
  TextEditingController nameController,
  TextEditingController accountController,
  TextEditingController amountController,
  String labelName,
  String labelAccount,
  String labelAmount,
  void Function(String) changeLang,
  Future<void> Function() initload,
  String saveTitle,
  String saveSubtitle,
  String title,
  String proyectId,
  String btnSave,
  String userType, {
  bool first = false,
  dynamic profiePic = 'empty',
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
              height: 440,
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
                              Icons.person,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: accountController,
                          decoration: InputDecoration(
                            labelText: labelAccount,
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
                              Icons.account_balance,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: amountController,
                          decoration: InputDecoration(
                            labelText: labelAmount,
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
                              Icons.looks_one,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        userType == 'company' || userType == 'manager'
                            ? const SizedBox(height: 20)
                            : Container(),
                        userType == 'company' || userType == 'manager'
                            ? MaterialButton(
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
                                  await savePaymentInformationProject(
                                    context,
                                    changeLang,
                                    initload,
                                    proyectId,
                                    nameController.value.text,
                                    accountController.value.text,
                                    amountController.value.text,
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
                              )
                            : Container(),
                        userType == 'company' || userType == 'manager'
                            ? const SizedBox(height: 16)
                            : Container(),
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
