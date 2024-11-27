import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:refresh_loadmore/refresh_loadmore.dart';
import 'package:timal/pages/notifications/functions/pocketbase.dart';

final pb = PocketBase("https://api.timaljob.com");

class NotificationsPage extends StatefulWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const NotificationsPage(
      {super.key, required this.changeLang, required this.mobileRouter});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool loading = true;
  List<dynamic> notification = [];
  bool isLast = false;
  int page = 1;
  int perPage = 25;

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    if (!mounted) {
      return; // Verifica si el widget está montado antes de hacer cualquier operación
    }
    setState(() {
      loading = true;
    });

    try {
      final List<dynamic> response = await getNotifications(
        context,
        widget.changeLang,
        page,
        perPage,
      );

      if (!mounted) {
        return; // Verifica nuevamente si el widget sigue montado después de la llamada async
      }
      setState(() {
        isLast = response[0].isNotEmpty
            ? perPage >= response[1]
                ? true
                : false
            : true;
        notification = response[0];
        loading = false;
      });
    } catch (e) {
      // Manejo de errores en caso de que ocurra alguna excepción
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  Future<void> onRefresh() async {
    setState(() {
      page = 1;
      isLast = false;
    });
    final List<dynamic> response = await getNotifications(
      context,
      widget.changeLang,
      page,
      perPage,
    );
    if (context.mounted) {
      setState(() {
        notification = response[0];
      });
    }
  }

  Future<void> loadMore() async {
    setState(() {
      page += 1;
    });
    final List<dynamic> response = await getNotifications(
      context,
      widget.changeLang,
      page,
      perPage,
    );
    for (var i = 0; i < response[0].length; i++) {
      if (context.mounted) {
        setState(() {
          notification.add(response[0][i]);
        });
      }
    }
    if (context.mounted) {
      setState(() {
        isLast = response[0].isNotEmpty
            ? notification.length >= response[1]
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
        screenRoute: const ['notifications'],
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
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: notification.isEmpty
                        ? Container(
                            margin: const EdgeInsets.only(
                              top: 20,
                            ),
                            child: Center(
                              child: Image.asset(
                                'assets/images/empty_bell.png',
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
                              children: notification.map((itemElement) {
                                final item = itemElement.toJson();
                                return Column(
                                  children: [
                                    ListTile(
                                      leading: Icon(
                                        Icons.notifications,
                                        color: item['view'] == true
                                            ? Colors.grey
                                            : const Color(0xFF163564),
                                      ),
                                      title: Text(
                                        item['type'] == 'project'
                                            ? langdata.getValue(
                                                route: ['new_project'])
                                            : item['type'] == 'job'
                                                ? langdata.getValue(
                                                    route: ['new_job'])
                                                : item['type'] == 'chat'
                                                    ? langdata.getValue(
                                                        route: ['new_message'])
                                                    : '',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      subtitle: Text(
                                        item['type'] == 'project'
                                            ? langdata.getValue(route: [
                                                'you_have_been_invited_to_a_project'
                                              ])
                                            : item['type'] == 'job'
                                                ? langdata.getValue(route: [
                                                    'you_have_a_new_booking_job'
                                                  ])
                                                : item['type'] == 'chat'
                                                    ? langdata.getValue(route: [
                                                        'your_have_a_new_message'
                                                      ])
                                                    : '',
                                      ),
                                      onTap: () {
                                        goToNotification(
                                          context,
                                          widget.changeLang,
                                          widget.mobileRouter,
                                          item['type'],
                                          item['view'],
                                          item['ref'],
                                          item['user'],
                                          item['id'],
                                          item['project'],
                                          item['company'],
                                          loadNotifications,
                                        );
                                      },
                                    ),
                                    const Divider(),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                  ),
          ),
        ),
      );
    } else {
      return MultiStreamLanguage(
        screenRoute: const ['notifications'],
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
                    child: notification.isEmpty
                        ? Container(
                            margin: const EdgeInsets.only(
                              top: 20,
                            ),
                            child: Center(
                              child: Image.asset(
                                'assets/images/empty_bell.png',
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
                              children: notification.map((itemElement) {
                                final item = itemElement.toJson();
                                return Column(
                                  children: [
                                    ListTile(
                                      leading: Icon(
                                        Icons.notifications,
                                        color: item['view'] == true
                                            ? Colors.grey
                                            : const Color(0xFF163564),
                                      ),
                                      title: Text(
                                        item['type'] == 'project'
                                            ? langdata.getValue(
                                                route: ['new_project'])
                                            : item['type'] == 'job'
                                                ? langdata.getValue(
                                                    route: ['new_job'])
                                                : item['type'] == 'chat'
                                                    ? langdata.getValue(
                                                        route: ['new_message'])
                                                    : '',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      subtitle: Text(
                                        item['type'] == 'project'
                                            ? langdata.getValue(route: [
                                                'you_have_been_invited_to_a_project'
                                              ])
                                            : item['type'] == 'job'
                                                ? langdata.getValue(route: [
                                                    'you_have_a_new_booking_job'
                                                  ])
                                                : item['type'] == 'chat'
                                                    ? langdata.getValue(route: [
                                                        'your_have_a_new_message'
                                                      ])
                                                    : '',
                                      ),
                                      onTap: () {
                                        goToNotification(
                                          context,
                                          widget.changeLang,
                                          widget.mobileRouter,
                                          item['type'],
                                          item['view'],
                                          item['ref'],
                                          item['user'],
                                          item['id'],
                                          item['project'],
                                          item['company'],
                                          loadNotifications,
                                        );
                                      },
                                    ),
                                    const Divider(),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                  ),
          ),
        ),
      );
    }
  }
}
