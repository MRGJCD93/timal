// ignore_for_file: use_build_context_synchronously

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_neat_and_clean_calendar/flutter_neat_and_clean_calendar.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/calendar/functions/pocketbase.dart';
import 'package:timal/pages/info_job/info_job_main.dart';
import 'package:timal/pages/projects/functions/utils.dart';

class CalendarMainMobileView extends StatefulWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const CalendarMainMobileView({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  State<CalendarMainMobileView> createState() => _CalendarMainMobileViewState();
}

class _CalendarMainMobileViewState extends State<CalendarMainMobileView> {
  bool loading = true;
  bool showEvents = true;
  bool _isLoadingCalendar = false;
  Completer<void>? _loadCompleter;

  final List<NeatCleanCalendarEvent> _eventList = [];

  @override
  void initState() {
    super.initState();
    DateTime now = DateTime.now();
    int currentMonth = now.month;
    loadCalendar(currentMonth);
  }

  Future<void> loadCalendar(int currentMonth) async {
    if (_isLoadingCalendar) return;
    _isLoadingCalendar = true;
    _loadCompleter = Completer<void>();

    try {
      if (context.mounted) {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final String? type = prefs.getString('type');

        final res = await getCalendarTaskMain(
          context,
          widget.changeLang,
          currentMonth,
          type.toString() == 'company' ? true : false,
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
      }
    } catch (e) {
      debugPrint("Error al cargar el calendario: $e");
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
      _isLoadingCalendar = false;
      _loadCompleter?.complete();
    }
  }

  Future<void> gotoSelectedDate(NeatCleanCalendarEvent value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('informationId', value.metadata?.values.first);
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      widget.mobileRouter(22);
    } else {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => InfoJobMainPage(
              changeLang: widget.changeLang,
              mobileRouter: widget.mobileRouter,
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _isLoadingCalendar = false;
    if (!_loadCompleter!.isCompleted) {
      _loadCompleter?.complete();
    }
    _loadCompleter = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiStreamLanguage(
      screenRoute: const ['calendar'],
      builder: (c, langdata) => Scaffold(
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
