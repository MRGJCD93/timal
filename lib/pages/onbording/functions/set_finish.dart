import 'package:shared_preferences/shared_preferences.dart';

void setLogin() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setBool('onbordingpage', true);
}
