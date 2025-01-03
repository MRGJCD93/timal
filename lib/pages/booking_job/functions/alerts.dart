import 'package:custom_date_range_picker/custom_date_range_picker.dart';
import 'package:fluid_dialog/fluid_dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/booking_job/functions/pocketbase.dart';
import 'package:time_range_picker/time_range_picker.dart';

Future<void> addNewBookingJob(
  BuildContext context,
  TextEditingController jobCodeController,
  TextEditingController descriptionController,
  TextEditingController dateController,
  TextEditingController hourController,
  String labelJob,
  String labelDescription,
  String labelDate,
  String labelHour,
  void Function(String) changeLang,
  Future<void> Function() initload,
  String saveTitle,
  String saveSubtitle,
  String title,
  String projectId,
  String btnSave,
  String textSelect,
  String companyId,
  String emailUser, {
  bool first = false,
  DateTime? startDate,
  DateTime? endDate,
  String? selectedValue = '',
  String? selectedValueId = '',
  List<String> selectedOption = const [''],
  List<String> selectedOptionId = const [''],
}) async {
  jobCodeController.clear();
  descriptionController.clear();
  dateController.clear();
  hourController.clear();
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
              height: 600,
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
                          controller: jobCodeController,
                          decoration: InputDecoration(
                            labelText: labelJob,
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
                          controller: dateController,
                          readOnly: true,
                          decoration: InputDecoration(
                            labelText: labelDate,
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
                              Icons.date_range,
                            ),
                          ),
                          onTap: () {
                            showCustomDateRangePicker(
                              context,
                              dismissible: true,
                              minimumDate: DateTime.now().subtract(
                                const Duration(days: 1),
                              ),
                              maximumDate: DateTime.now().add(
                                const Duration(days: 100),
                              ),
                              endDate: endDate,
                              startDate: startDate,
                              backgroundColor: Colors.white,
                              primaryColor: const Color(0xFF163564),
                              onApplyClick: (start, end) {
                                String dateOnly1 =
                                    start.toString().split(' ')[0];
                                String dateOnly2 = end.toString().split(' ')[0];
                                setState(() {
                                  endDate = end;
                                  startDate = start;
                                  dateController.text =
                                      "$dateOnly1 - $dateOnly2";
                                });
                              },
                              onCancelClick: () {
                                if (context.mounted) {
                                  setState(() {
                                    endDate = null;
                                    startDate = null;
                                  });
                                }
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: hourController,
                          readOnly: true,
                          decoration: InputDecoration(
                            labelText: labelHour,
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
                              Icons.lock_clock,
                            ),
                          ),
                          onTap: () async {
                            TimeRange? result = await showTimeRangePicker(
                              context: context,
                              strokeColor: const Color(0xFF163564),
                              handlerColor: const Color(0xFF163564),
                              paintingStyle: PaintingStyle.stroke,
                              start: const TimeOfDay(hour: 9, minute: 0),
                              end: const TimeOfDay(hour: 12, minute: 0),
                              strokeWidth: 4,
                              ticks: 24,
                              ticksOffset: -7,
                              ticksLength: 15,
                              ticksColor: Colors.grey,
                              labels: [
                                "12 am",
                                "3 am",
                                "6 am",
                                "9 am",
                                "12 pm",
                                "3 pm",
                                "6 pm",
                                "9 pm"
                              ].asMap().entries.map((e) {
                                return ClockLabel.fromIndex(
                                  idx: e.key,
                                  length: 8,
                                  text: e.value,
                                );
                              }).toList(),
                              labelOffset: 35,
                              rotateLabels: false,
                              padding: 60,
                            );

                            if (result != null) {
                              String formatTime(TimeOfDay time) {
                                String hour =
                                    time.hour.toString().padLeft(2, '0');
                                String minute =
                                    time.minute.toString().padLeft(2, '0');
                                return '$hour:$minute';
                              }

                              if (kIsWeb) {
                                final startTime = formatTime(result.startTime);
                                final endTime = formatTime(result.endTime);
                                hourController.text = '$startTime - $endTime';
                              } else {
                                final RegExp timeRegExp =
                                    RegExp(r'TimeOfDay\((\d{2}:\d{2})\)');
                                final matches = timeRegExp
                                    .allMatches(result.toString())
                                    .toList();

                                if (matches.length >= 2) {
                                  final startTime = matches[0].group(1);
                                  final endTime = matches[1].group(1);
                                  hourController.text = '$startTime - $endTime';
                                }
                              }
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: selectedValue,
                          items: selectedOption.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            int index =
                                selectedOption.indexOf(newValue.toString());
                            if (context.mounted) {
                              setState(() {
                                selectedValue = newValue;
                                selectedValueId = selectedOptionId[index];
                              });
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
                            fillColor: const Color.fromARGB(124, 219, 217, 217),
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 8.0, horizontal: 12.0),
                            labelStyle: const TextStyle(
                                color: Colors.black, fontSize: 16.0),
                          ),
                          style: const TextStyle(
                              color: Colors.black, fontSize: 16.0),
                          dropdownColor: Colors.white,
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
                            await saveNewBookingJob(
                              context,
                              changeLang,
                              projectId,
                              jobCodeController.value.text,
                              descriptionController.value.text,
                              dateController.value.text,
                              hourController.value.text,
                              selectedValueId.toString(),
                              saveTitle,
                              saveSubtitle,
                              companyId,
                              emailUser,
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

Future<void> editBookingJob(
  BuildContext context,
  TextEditingController jobCodeController,
  TextEditingController descriptionController,
  TextEditingController dateController,
  TextEditingController hourController,
  String labelJob,
  String labelDescription,
  String labelDate,
  String labelHour,
  void Function(String) changeLang,
  Future<void> Function() initload,
  String saveTitle,
  String saveSubtitle,
  String title,
  String projectId,
  String btnSave,
  String textSelect,
  String bookingId,
  String userType,
  String btnSaveDelete, {
  bool first = false,
  DateTime? startDate,
  DateTime? endDate,
  String? selectedValue = '',
  String? selectedValueId = '',
  List<String> selectedOption = const [''],
  List<String> selectedOptionId = const [''],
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
              height: 640,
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
                          controller: jobCodeController,
                          decoration: InputDecoration(
                            labelText: labelJob,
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
                          controller: dateController,
                          readOnly: true,
                          decoration: InputDecoration(
                            labelText: labelDate,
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
                              Icons.date_range,
                            ),
                          ),
                          onTap: () {
                            showCustomDateRangePicker(
                              context,
                              dismissible: true,
                              minimumDate: DateTime.now().subtract(
                                const Duration(days: 1),
                              ),
                              maximumDate: DateTime.now().add(
                                const Duration(days: 100),
                              ),
                              endDate: endDate,
                              startDate: startDate,
                              backgroundColor: Colors.white,
                              primaryColor: const Color(0xFF163564),
                              onApplyClick: (start, end) {
                                String dateOnly1 =
                                    start.toString().split(' ')[0];
                                String dateOnly2 = end.toString().split(' ')[0];
                                if (context.mounted) {
                                  setState(() {
                                    endDate = end;
                                    startDate = start;
                                    dateController.text =
                                        "$dateOnly1 - $dateOnly2";
                                  });
                                }
                              },
                              onCancelClick: () {
                                if (context.mounted) {
                                  setState(() {
                                    endDate = null;
                                    startDate = null;
                                  });
                                }
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: hourController,
                          readOnly: true,
                          decoration: InputDecoration(
                            labelText: labelHour,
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
                              Icons.lock_clock,
                            ),
                          ),
                          onTap: () async {
                            TimeRange? result = await showTimeRangePicker(
                              context: context,
                              strokeColor: const Color(0xFF163564),
                              handlerColor: const Color(0xFF163564),
                              paintingStyle: PaintingStyle.stroke,
                              start: const TimeOfDay(hour: 9, minute: 0),
                              end: const TimeOfDay(hour: 12, minute: 0),
                              strokeWidth: 4,
                              ticks: 24,
                              ticksOffset: -7,
                              ticksLength: 15,
                              ticksColor: Colors.grey,
                              labels: [
                                "12 am",
                                "3 am",
                                "6 am",
                                "9 am",
                                "12 pm",
                                "3 pm",
                                "6 pm",
                                "9 pm"
                              ].asMap().entries.map((e) {
                                return ClockLabel.fromIndex(
                                  idx: e.key,
                                  length: 8,
                                  text: e.value,
                                );
                              }).toList(),
                              labelOffset: 35,
                              rotateLabels: false,
                              padding: 60,
                            );

                            if (result != null) {
                              String formatTime(TimeOfDay time) {
                                String hour =
                                    time.hour.toString().padLeft(2, '0');
                                String minute =
                                    time.minute.toString().padLeft(2, '0');
                                return '$hour:$minute';
                              }

                              if (kIsWeb) {
                                final startTime = formatTime(result.startTime);
                                final endTime = formatTime(result.endTime);
                                hourController.text = '$startTime - $endTime';
                              } else {
                                final RegExp timeRegExp =
                                    RegExp(r'TimeOfDay\((\d{2}:\d{2})\)');
                                final matches = timeRegExp
                                    .allMatches(result.toString())
                                    .toList();

                                if (matches.length >= 2) {
                                  final startTime = matches[0].group(1);
                                  final endTime = matches[1].group(1);
                                  hourController.text = '$startTime - $endTime';
                                }
                              }
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: selectedValue,
                          items: selectedOption.map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            int index =
                                selectedOption.indexOf(newValue.toString());
                            if (context.mounted) {
                              setState(() {
                                selectedValue = newValue;
                                selectedValueId = selectedOptionId[index];
                              });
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
                            fillColor: const Color.fromARGB(124, 219, 217, 217),
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 8.0, horizontal: 12.0),
                            labelStyle: const TextStyle(
                                color: Colors.black, fontSize: 16.0),
                          ),
                          style: const TextStyle(
                              color: Colors.black, fontSize: 16.0),
                          dropdownColor: Colors.white,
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
                                  await updateBookingJob(
                                    context,
                                    changeLang,
                                    projectId,
                                    jobCodeController.value.text,
                                    descriptionController.value.text,
                                    dateController.value.text,
                                    hourController.value.text,
                                    selectedValueId.toString(),
                                    saveTitle,
                                    saveSubtitle,
                                    bookingId,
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
                        userType == 'company' || userType == 'manager'
                            ? MaterialButton(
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
                                  await deleteBookingJob(
                                    context,
                                    changeLang,
                                    initload,
                                    'Are you sure?',
                                    'Deleted',
                                    'Booking deleted',
                                    'Yes',
                                    'No',
                                    bookingId,
                                  );
                                  //await initload();
                                  if (context.mounted) {
                                    setState(() {
                                      loading = false;
                                    });
                                  }
                                  // ignore: use_build_context_synchronously
                                  //Navigator.of(context).pop();
                                  // ignore: use_build_context_synchronously
                                  //Navigator.of(context).pop();
                                },
                                child: Text(
                                  btnSaveDelete,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              )
                            : Container(),
                        userType == 'company' || userType == 'manager'
                            ? const SizedBox(height: 30)
                            : Container(),
                      ],
                    ),
            ),
          ),
        ),
      );
    },
  );
}
