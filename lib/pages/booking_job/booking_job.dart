// ignore_for_file: use_build_context_synchronously

import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:refresh_loadmore/refresh_loadmore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/booking_job/functions/alerts.dart';
import 'package:timal/pages/booking_job/functions/pocketbase.dart';
import 'package:timal/pages/projects/functions/pocketbase.dart';
import 'package:timal/pages/projects/functions/utils.dart';

class BookingJobPage extends StatefulWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const BookingJobPage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  State<BookingJobPage> createState() => _BookingJobPageState();
}

class _BookingJobPageState extends State<BookingJobPage> {
  bool loading = true;
  List<dynamic> booking = [];
  final TextEditingController newDescriptionController =
      TextEditingController();
  final TextEditingController newJobController = TextEditingController();
  final TextEditingController newDateController = TextEditingController();
  final TextEditingController newHourController = TextEditingController();
  String project = '';
  List<String> workers = [''];
  List<String> workersId = [''];
  String userType = '';
  String companyId = '';
  bool isLast = false;
  int page = 1;
  int perPage = 25;
  String emailUser = '';

  @override
  void initState() {
    super.initState();
    loadBookingJob();
  }

  Future<void> loadBookingJob() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? projectId = prefs.getString('projectId');
    final String? companyIdget = prefs.getString('companyId');
    Map<String, dynamic> user = await getUserData(context, widget.changeLang);
    final List<dynamic> workersAvalible = await getWorkersAvailable(
      context,
      widget.changeLang,
      projectId.toString(),
    );
    workers = [''];
    workersId = [''];
    for (var i = 0; i < workersAvalible.length; i++) {
      final dynamic item = workersAvalible[i].toJson();
      workersId.add(item['expand']['user']['id']);
      workers.add(
          "${capitalizeFirstLetter(item['expand']['user']['name'])} ${capitalizeFirstLetter(item['expand']['user']['lastname'])}");
    }
    final List<dynamic> bookingJobs = await getBookingJob(
      context,
      widget.changeLang,
      projectId.toString(),
      user['type'],
      page,
      perPage,
    );
    if (context.mounted) {
      setState(() {
        isLast = bookingJobs[0].isNotEmpty
            ? perPage >= bookingJobs[1]
                ? true
                : false
            : true;
        userType = user['type'];
        emailUser = user['email'];
        project = projectId.toString();
        booking = bookingJobs[0];
        companyId = companyIdget.toString();
        loading = false;
      });
    }
  }

  Future<void> onRefresh() async {
    setState(() {
      page = 1;
      isLast = false;
    });
    final List<dynamic> bookingJobs = await getBookingJob(
      context,
      widget.changeLang,
      project,
      userType,
      page,
      perPage,
    );
    if (context.mounted) {
      setState(() {
        booking = bookingJobs[0];
      });
    }
  }

  Future<void> loadMore() async {
    setState(() {
      page += 1;
    });
    final List<dynamic> bookingJobs = await getBookingJob(
      context,
      widget.changeLang,
      project,
      userType,
      page,
      perPage,
    );
    for (var i = 0; i < bookingJobs[0].length; i++) {
      if (context.mounted) {
        setState(() {
          booking.add(bookingJobs[0][i]);
        });
      }
    }
    if (context.mounted) {
      setState(() {
        isLast = bookingJobs[0].isNotEmpty
            ? booking.length >= bookingJobs[1]
                ? true
                : false
            : true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return MultiStreamLanguage(
        screenRoute: const ['booking_job'],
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
                : SingleChildScrollView(
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: booking.isEmpty
                          ? Container(
                              margin: const EdgeInsets.only(
                                top: 20,
                              ),
                              child: Center(
                                child: Image.asset(
                                  'assets/images/empty_folder.png',
                                  height: 300,
                                  width: 300,
                                  opacity: const AlwaysStoppedAnimation(
                                    0.1,
                                  ),
                                ),
                              ),
                            )
                          : Column(
                              children: booking.map((itemElement) {
                                final item = itemElement.toJson();
                                return Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(
                                      color: const Color.fromARGB(
                                          255, 238, 238, 238),
                                    ),
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(8),
                                    ),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                    horizontal: 12,
                                  ),
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 2,
                                  ),
                                  child: InkWell(
                                    child: Column(
                                      children: [
                                        Row(
                                          children: [
                                            ClipOval(
                                              child: item['img'] == ''
                                                  ? Image.asset(
                                                      'assets/images/profile_pic.png',
                                                      height: 80,
                                                      width: 80,
                                                    )
                                                  : FastCachedImage(
                                                      url:
                                                          'https://api.timaljob.com/api/files/${item['collectionId']}/${item['id']}/${item['img']}',
                                                      height: 80,
                                                      width: 80,
                                                      fit: BoxFit.cover,
                                                      fadeInDuration:
                                                          const Duration(
                                                              seconds: 1),
                                                      errorBuilder: (context,
                                                          exception,
                                                          stacktrace) {
                                                        return Text(stacktrace
                                                            .toString());
                                                      },
                                                      loadingBuilder:
                                                          (context, progress) {
                                                        return Center(
                                                          child: SizedBox(
                                                            width: 80,
                                                            height: 80,
                                                            child:
                                                                CircularProgressIndicator(
                                                              color: Colors
                                                                  .blue[300],
                                                              value: progress
                                                                  .progressPercentage
                                                                  .value,
                                                            ),
                                                          ),
                                                        );
                                                      },
                                                    ),
                                            ),
                                            const SizedBox(
                                              width: 12,
                                            ),
                                            Expanded(
                                              child: Container(
                                                margin:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      capitalizeFirstLetter(
                                                          item['job']),
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: 16,
                                                      ),
                                                    ),
                                                    Text(
                                                      '${langdata.getValue(route: [
                                                            'worker'
                                                          ])}: ${capitalizeFirstLetter(item['expand']['user']['name'])} ${capitalizeFirstLetter(item['expand']['user']['lastname'])}',
                                                      style: const TextStyle(
                                                        color: Colors.black54,
                                                      ),
                                                    ),
                                                    Text(
                                                      '${langdata.getValue(route: [
                                                            'description'
                                                          ])}: ${capitalizeFirstLetter(item['description'])}',
                                                      style: const TextStyle(
                                                        color: Colors.black54,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(
                                          height: 10,
                                        ),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.date_range,
                                              color: Color(0xFF163564),
                                            ),
                                            const SizedBox(
                                              width: 10,
                                            ),
                                            Text(item['date'])
                                          ],
                                        ),
                                        const SizedBox(
                                          height: 6,
                                        ),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.lock_clock,
                                              color: Color(0xFF163564),
                                            ),
                                            const SizedBox(
                                              width: 10,
                                            ),
                                            Text(item['hour'])
                                          ],
                                        ),
                                      ],
                                    ),
                                    onTap: () {
                                      newJobController.text = item['job'];
                                      newDescriptionController.text =
                                          item['description'];
                                      newDateController.text = item['date'];
                                      newHourController.text = item['hour'];
                                      editBookingJob(
                                        context,
                                        newJobController,
                                        newDescriptionController,
                                        newDateController,
                                        newHourController,
                                        langdata.getValue(route: ['job_name']),
                                        langdata.getValue(
                                            route: ['job_description']),
                                        langdata.getValue(
                                            route: ['job_range_date']),
                                        langdata.getValue(
                                            route: ['job_range_hour']),
                                        widget.changeLang,
                                        loadBookingJob,
                                        langdata.getValue(route: ['updated']),
                                        langdata.getValue(
                                            route: ['booking_job_updated']),
                                        langdata
                                            .getValue(route: ['booking_job']),
                                        item['project'],
                                        langdata.getValue(route: ['save']),
                                        langdata.getValue(
                                            route: ['select_a_worker']),
                                        item['id'],
                                        userType,
                                        langdata.getValue(
                                            route: ['delete_booking']),
                                        selectedOption: workers,
                                        selectedOptionId: workersId,
                                        selectedValue:
                                            '${capitalizeFirstLetter(item['expand']['user']['name'])} ${capitalizeFirstLetter(item['expand']['user']['lastname'])}',
                                        selectedValueId: item['expand']['user']
                                            ['id'],
                                      );
                                    },
                                  ),
                                );
                              }).toList(),
                            ),
                    ),
                  ),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              addNewBookingJob(
                context,
                newJobController,
                newDescriptionController,
                newDateController,
                newHourController,
                langdata.getValue(route: ['job_name']),
                langdata.getValue(route: ['job_description']),
                langdata.getValue(route: ['job_range_date']),
                langdata.getValue(route: ['job_range_hour']),
                widget.changeLang,
                loadBookingJob,
                langdata.getValue(route: ['saved']),
                langdata.getValue(route: ['booking_job_saved']),
                langdata.getValue(route: ['booking_job']),
                project,
                langdata.getValue(route: ['save']),
                langdata.getValue(route: ['select_a_worker']),
                companyId,
                emailUser,
                selectedOption: workers,
                selectedOptionId: workersId,
              );
            },
            backgroundColor: const Color(0xFF163564),
            child: const Icon(
              Icons.add,
              color: Colors.white,
            ),
          ),
        ),
      );
    } else {
      return MultiStreamLanguage(
        screenRoute: const ['booking_job'],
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
                : Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: booking.isEmpty
                        ? Container(
                            margin: const EdgeInsets.only(
                              top: 20,
                            ),
                            child: Center(
                              child: Image.asset(
                                'assets/images/empty_folder.png',
                                height: 300,
                                width: 300,
                                opacity: const AlwaysStoppedAnimation(
                                  0.1,
                                ),
                              ),
                            ),
                          )
                        : RefreshLoadmore(
                            onLoadmore: loadMore,
                            onRefresh: onRefresh,
                            isLastPage: isLast,
                            loadingWidget: const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFF163564),
                              ),
                            ),
                            noMoreWidget: Text(
                              '...................................',
                              style: TextStyle(
                                fontSize: 18,
                                color: Theme.of(context).disabledColor,
                              ),
                            ),
                            child: Column(
                              children: booking.map((itemElement) {
                                final item = itemElement.toJson();
                                return Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(
                                      color: const Color.fromARGB(
                                          255, 238, 238, 238),
                                    ),
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(8),
                                    ),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                    horizontal: 12,
                                  ),
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 2,
                                  ),
                                  child: InkWell(
                                    child: Column(
                                      children: [
                                        Row(
                                          children: [
                                            ClipOval(
                                              child: item['img'] == ''
                                                  ? Image.asset(
                                                      'assets/images/profile_pic.png',
                                                      height: 80,
                                                      width: 80,
                                                    )
                                                  : FastCachedImage(
                                                      url:
                                                          'https://api.timaljob.com/api/files/${item['collectionId']}/${item['id']}/${item['img']}',
                                                      height: 80,
                                                      width: 80,
                                                      fit: BoxFit.cover,
                                                      fadeInDuration:
                                                          const Duration(
                                                              seconds: 1),
                                                      errorBuilder: (context,
                                                          exception,
                                                          stacktrace) {
                                                        return Text(stacktrace
                                                            .toString());
                                                      },
                                                      loadingBuilder:
                                                          (context, progress) {
                                                        return Center(
                                                          child: SizedBox(
                                                            width: 80,
                                                            height: 80,
                                                            child:
                                                                CircularProgressIndicator(
                                                              color: Colors
                                                                  .blue[300],
                                                              value: progress
                                                                  .progressPercentage
                                                                  .value,
                                                            ),
                                                          ),
                                                        );
                                                      },
                                                    ),
                                            ),
                                            const SizedBox(
                                              width: 12,
                                            ),
                                            Expanded(
                                              child: Container(
                                                margin:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      capitalizeFirstLetter(
                                                          item['job']),
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: 16,
                                                      ),
                                                    ),
                                                    Text(
                                                      '${langdata.getValue(route: [
                                                            'worker'
                                                          ])}: ${capitalizeFirstLetter(item['expand']['user']['name'])} ${capitalizeFirstLetter(item['expand']['user']['lastname'])}',
                                                      style: const TextStyle(
                                                        color: Colors.black54,
                                                      ),
                                                    ),
                                                    Text(
                                                      '${langdata.getValue(route: [
                                                            'description'
                                                          ])}: ${capitalizeFirstLetter(item['description'])}',
                                                      style: const TextStyle(
                                                        color: Colors.black54,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(
                                          height: 10,
                                        ),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.date_range,
                                              color: Color(0xFF163564),
                                            ),
                                            const SizedBox(
                                              width: 10,
                                            ),
                                            Text(item['date'])
                                          ],
                                        ),
                                        const SizedBox(
                                          height: 6,
                                        ),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.lock_clock,
                                              color: Color(0xFF163564),
                                            ),
                                            const SizedBox(
                                              width: 10,
                                            ),
                                            Text(item['hour'])
                                          ],
                                        ),
                                      ],
                                    ),
                                    onTap: () {
                                      newJobController.text = item['job'];
                                      newDescriptionController.text =
                                          item['description'];
                                      newDateController.text = item['date'];
                                      newHourController.text = item['hour'];
                                      editBookingJob(
                                        context,
                                        newJobController,
                                        newDescriptionController,
                                        newDateController,
                                        newHourController,
                                        langdata.getValue(route: ['job_name']),
                                        langdata.getValue(
                                            route: ['job_description']),
                                        langdata.getValue(
                                            route: ['job_range_date']),
                                        langdata.getValue(
                                            route: ['job_range_hour']),
                                        widget.changeLang,
                                        loadBookingJob,
                                        langdata.getValue(route: ['updated']),
                                        langdata.getValue(
                                            route: ['booking_job_updated']),
                                        langdata
                                            .getValue(route: ['booking_job']),
                                        item['project'],
                                        langdata.getValue(route: ['save']),
                                        langdata.getValue(
                                            route: ['select_a_worker']),
                                        item['id'],
                                        userType,
                                        langdata.getValue(
                                            route: ['delete_booking']),
                                        selectedOption: workers,
                                        selectedOptionId: workersId,
                                        selectedValue:
                                            '${capitalizeFirstLetter(item['expand']['user']['name'])} ${capitalizeFirstLetter(item['expand']['user']['lastname'])}',
                                        selectedValueId: item['expand']['user']
                                            ['id'],
                                      );
                                    },
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                  ),
          ),
          floatingActionButtonLocation: userType == 'company'
              ? FloatingActionButtonLocation.endFloat
              : null,
          floatingActionButton: userType == 'company'
              ? FloatingActionButton(
                  onPressed: () {
                    addNewBookingJob(
                      context,
                      newJobController,
                      newDescriptionController,
                      newDateController,
                      newHourController,
                      langdata.getValue(route: ['job_name']),
                      langdata.getValue(route: ['job_description']),
                      langdata.getValue(route: ['job_range_date']),
                      langdata.getValue(route: ['job_range_hour']),
                      widget.changeLang,
                      loadBookingJob,
                      langdata.getValue(route: ['saved']),
                      langdata.getValue(route: ['booking_job_saved']),
                      langdata.getValue(route: ['booking_job']),
                      project,
                      langdata.getValue(route: ['save']),
                      langdata.getValue(route: ['select_a_worker']),
                      companyId,
                      emailUser,
                      selectedOption: workers,
                      selectedOptionId: workersId,
                    );
                  },
                  backgroundColor: const Color(0xFF163564),
                  child: const Icon(
                    Icons.add,
                    color: Colors.white,
                  ),
                )
              : null,
        ),
      );
    }
  }
}
