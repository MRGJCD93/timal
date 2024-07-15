import 'package:shared_preferences/shared_preferences.dart';

Future<bool> loadInitFunction() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final bool? onBordingPage = prefs.getBool('onbordingpage');
  return onBordingPage.toString() == 'true' ? true : false;
}

Future<bool> loadLogintFunction() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final bool? loginPage = prefs.getBool('loginpage');
  return loginPage.toString() == 'true' ? true : false;
}
