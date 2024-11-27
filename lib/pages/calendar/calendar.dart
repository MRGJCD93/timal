// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_neat_and_clean_calendar/flutter_neat_and_clean_calendar.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/calendar/functions/pocketbase.dart';
import 'package:timal/pages/info_job/info_job.dart';
import 'package:timal/pages/projects/functions/pocketbase.dart';
import 'package:timal/pages/projects/functions/utils.dart';

class CalendarPage extends StatefulWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const CalendarPage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  bool loading = true;
  bool showEvents = true;

  final List<NeatCleanCalendarEvent> _eventList = [];

  @override
  void initState() {
    super.initState();
    DateTime now = DateTime.now();
    int currentMonth = now.month;
    loadCalendar(currentMonth);
  }

  Future<void> loadCalendar(int currentMonth) async {
    if (context.mounted) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? projectId = prefs.getString('projectId');
      //final String? companyIdget = prefs.getString('companyId');
      Map<String, dynamic> userData = await getUserData(
        context,
        widget.changeLang,
      );

      final res = await getCalendarTask(
        context,
        widget.changeLang,
        currentMonth,
        projectId.toString(),
        userData['type'] == 'company' ? true : false,
      );
      _eventList.clear();
      for (var i = 0; i < res.length; i++) {
        final dynamic item = res[i].toJson();
        DateTime date1 = DateTime.parse(item['start_date']);
        List<String> timeParts1 = item['start_hour'].split(":");
        int hour1 = int.parse(timeParts1[0]);
        int minute1 = int.parse(timeParts1[1]);
        DateTime date2 = DateTime.parse(item['end_date']);
        List<String> timeParts2 = item['end_hour'].split(":");
        int hour2 = int.parse(timeParts2[0]);
        int minute2 = int.parse(timeParts2[1]);
        // Crear un DateTime combinando la fecha y la hora
        DateTime startTime =
            DateTime(date1.year, date1.month, date1.day, hour1, minute1);
        DateTime endTime =
            DateTime(date2.year, date2.month, date2.day, hour2, minute2);
        _eventList.add(
          NeatCleanCalendarEvent(
            capitalizeFirstLetter(item['job']),
            description: capitalizeFirstLetter(item['description']),
            startTime: startTime,
            endTime: endTime,
            color: Colors.blue,
            wide: false,
            location: item['expand']['project']['address'],
            id: item['id'],
            metadata: {
              'id': item['id'],
            },
          ),
        );
      }
      setState(() {
        loading = false;
      });
    }
  }

  Future<void> gotoSelectedDate(NeatCleanCalendarEvent value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('informationId', value.metadata?.values.first);
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      widget.mobileRouter(21);
    } else {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => InfoJobPage(
              changeLang: widget.changeLang,
              mobileRouter: widget.mobileRouter,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return MultiStreamLanguage(
        screenRoute: const ['calendar'],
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
                widget.mobileRouter(12);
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
                      ),
                      width: 1000,
                      child: Calendar(
                        startOnMonday: false,
                        weekDays: [
                          langdata.getValue(route: ['sunday']),
                          langdata.getValue(route: ['monday']),
                          langdata.getValue(route: ['tuesday']),
                          langdata.getValue(route: ['wednesday']),
                          langdata.getValue(route: ['thurday']),
                          langdata.getValue(route: ['friday']),
                          langdata.getValue(route: ['saturday']),
                        ],
                        eventsList: _eventList,
                        isExpandable: true,
                        // You can set your own event cell builder function to customize the event cells
                        // Try it by uncommenting the line below
                        // eventCellBuilder: eventCell,
                        eventDoneColor: Colors.deepPurple,
                        selectedColor: Colors.blue,
                        selectedTodayColor: Colors.blueAccent,
                        todayColor: Colors.blueAccent,
                        defaultDayColor: Colors.black,
                        defaultOutOfMonthDayColor: Colors.grey,
                        datePickerDarkTheme: ThemeData.dark().copyWith(
                          colorScheme: const ColorScheme.dark(
                            primary: Colors.blue,
                            onPrimary: Colors.blueAccent,
                            surface: Colors.grey,
                            onSurface: Colors.blue,
                          ),
                          textButtonTheme: TextButtonThemeData(
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.blue,
                            ),
                          ),
                        ),
                        datePickerLightTheme: ThemeData.dark().copyWith(
                          colorScheme: const ColorScheme.dark(
                            primary: Colors.blue,
                            onPrimary: Colors.white,
                            surface: Colors.white,
                            onSurface: Colors.blue,
                          ),
                          textButtonTheme: TextButtonThemeData(
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.blueAccent,
                            ),
                          ),
                        ),
                        eventColor: null,
                        locale: langdata.getValue(route: ['locale']),
                        todayButtonText: langdata.getValue(route: ['today']),
                        allDayEventText: langdata.getValue(route: ['all_day']),
                        multiDayEndText: langdata.getValue(route: ['end']),
                        isExpanded: true,
                        expandableDateFormat:
                            langdata.getValue(route: ['dateformat']),
                        onEventSelected: (value) {
                          //print('Event selected ${value.summary}');
                          gotoSelectedDate(value);
                        },
                        onEventLongPressed: (value) {
                          //print('Event long pressed ${value.summary}');
                        },
                        onMonthChanged: (value) async {
                          await showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) {
                              loadCalendar(value.month).then((_) {
                                Navigator.of(context).pop();
                              });
                              return const Center(
                                child: CircularProgressIndicator(
                                  color: Color(0xFF163564),
                                ),
                              );
                            },
                          );
                        },
                        onDateSelected: (value) {
                          //print('Date selected $value');
                        },
                        onRangeSelected: (value) {
                          //print('Range selected ${value.from} - ${value.to}');
                        },
                        datePickerType: DatePickerType.date,
                        dayOfWeekStyle: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                        showEventListViewIcon: true,
                        showEvents: showEvents,
                      ),
                    ),
                  ),
          ),
        ),
      );
    } else {
      return MultiStreamLanguage(
        screenRoute: const ['calendar'],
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
                : Calendar(
                    startOnMonday: false,
                    weekDays: [
                      langdata.getValue(route: ['sunday']),
                      langdata.getValue(route: ['monday']),
                      langdata.getValue(route: ['tuesday']),
                      langdata.getValue(route: ['wednesday']),
                      langdata.getValue(route: ['thurday']),
                      langdata.getValue(route: ['friday']),
                      langdata.getValue(route: ['saturday']),
                    ],
                    eventsList: _eventList,
                    isExpandable: true,
                    // You can set your own event cell builder function to customize the event cells
                    // Try it by uncommenting the line below
                    // eventCellBuilder: eventCell,
                    eventDoneColor: Colors.deepPurple,
                    selectedColor: Colors.blue,
                    selectedTodayColor: Colors.blueAccent,
                    todayColor: Colors.blueAccent,
                    defaultDayColor: Colors.black,
                    defaultOutOfMonthDayColor: Colors.grey,
                    datePickerDarkTheme: ThemeData.dark().copyWith(
                      colorScheme: const ColorScheme.dark(
                        primary: Colors.blue,
                        onPrimary: Colors.blueAccent,
                        surface: Colors.grey,
                        onSurface: Colors.blue,
                      ),
                      textButtonTheme: TextButtonThemeData(
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.blue,
                        ),
                      ),
                    ),
                    datePickerLightTheme: ThemeData.dark().copyWith(
                      colorScheme: const ColorScheme.dark(
                        primary: Colors.blue,
                        onPrimary: Colors.white,
                        surface: Colors.white,
                        onSurface: Colors.blue,
                      ),
                      textButtonTheme: TextButtonThemeData(
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.blueAccent,
                        ),
                      ),
                    ),
                    eventColor: null,
                    locale: langdata.getValue(route: ['locale']),
                    todayButtonText: langdata.getValue(route: ['today']),
                    allDayEventText: langdata.getValue(route: ['all_day']),
                    multiDayEndText: langdata.getValue(route: ['end']),
                    isExpanded: true,
                    expandableDateFormat:
                        langdata.getValue(route: ['dateformat']),
                    onEventSelected: (value) {
                      //print('Event selected ${value.summary}');
                      gotoSelectedDate(value);
                    },
                    onEventLongPressed: (value) {
                      //print('Event long pressed ${value.summary}');
                    },
                    onMonthChanged: (value) async {
                      await showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) {
                          loadCalendar(value.month).then((_) {
                            Navigator.of(context).pop();
                          });
                          return const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF163564),
                            ),
                          );
                        },
                      );
                    },
                    onDateSelected: (value) {
                      //print('Date selected $value');
                    },
                    onRangeSelected: (value) {
                      //print('Range selected ${value.from} - ${value.to}');
                    },
                    datePickerType: DatePickerType.date,
                    dayOfWeekStyle: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                    showEventListViewIcon: true,
                    showEvents: showEvents,
                  ),
          ),
        ),
      );
    }
  }
}
