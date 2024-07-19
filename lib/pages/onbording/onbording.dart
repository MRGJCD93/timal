import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_onboarding_slider/flutter_onboarding_slider.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:timal/pages/login/login.dart';
import 'package:timal/pages/onbording/functions/set_finish.dart';
import 'package:timal/pages/register/register.dart';

class OnBordingPage extends StatelessWidget {
  final void Function(String) changeLang;

  const OnBordingPage({
    required this.changeLang,
    super.key,
  });
  final Color kDarkBlueColor = const Color(0xFF053149);

  @override
  Widget build(BuildContext context) {
    return MultiStreamLanguage(
      screenRoute: const ['onbording'],
      builder: (c, langdata) => OnBoardingSlider(
        centerBackground: true,
        finishButtonText: langdata.getValue(route: ['register']),
        onFinish: () {
          setLogin();
          Navigator.push(
            context,
            CupertinoPageRoute(
              builder: (context) => RegisterPage(
                changeLang: changeLang,
              ),
            ),
          );
        },
        finishButtonStyle: const FinishButtonStyle(
          backgroundColor: Color.fromARGB(245, 251, 200, 139),
        ),
        skipTextButton: Text(
          langdata.getValue(route: ['skip']),
          style: const TextStyle(
            fontSize: 16,
            color: Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: Text(
          langdata.getValue(route: ['login']),
          style: const TextStyle(
            fontSize: 16,
            color: Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailingFunction: () {
          setLogin();
          Navigator.push(
            context,
            CupertinoPageRoute(
              builder: (context) => LoginPage(
                changeLang: changeLang,
              ),
            ),
          );
        },
        controllerColor: kDarkBlueColor,
        totalPage: 4,
        headerBackgroundColor: Colors.white,
        pageBackgroundColor: Colors.white,
        background: [
          Image.asset(
            'assets/images/translate.png',
            height: 200,
          ),
          Image.asset(
            'assets/images/onbording_1.png',
            height: 400,
          ),
          Image.asset(
            'assets/images/onbording_2.png',
            height: 400,
          ),
          Image.asset(
            'assets/images/onbording_3.png',
            height: 400,
          ),
        ],
        speed: 1.8,
        pageBodies: [
          Container(
            alignment: Alignment.center,
            width: MediaQuery.of(context).size.width,
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const SizedBox(
                  height: 200,
                ),
                Text(
                  'Select your language',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: kDarkBlueColor,
                    fontSize: 24.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Text(
                  'Escoge tu idioma',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.blueGrey,
                    fontSize: 20.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(
                  height: 40,
                ),
                Column(
                  children: [
                    ListTile(
                      leading: Image.asset(
                        'assets/images/usa.png',
                        width: 30,
                      ),
                      title: const Text('English'),
                      onTap: () {
                        changeLang('en_US');
                      },
                    ),
                    ListTile(
                      leading: Image.asset(
                        'assets/images/esp.png',
                        width: 30,
                      ),
                      title: const Text('Español'),
                      onTap: () {
                        changeLang('es_ES');
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            alignment: Alignment.center,
            width: MediaQuery.of(context).size.width,
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const SizedBox(
                  height: 430,
                ),
                Text(
                  langdata.getValue(route: ['text1']),
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    color: Colors.black45,
                    fontSize: 18.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            alignment: Alignment.center,
            width: MediaQuery.of(context).size.width,
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const SizedBox(
                  height: 430,
                ),
                Text(
                  langdata.getValue(route: ['text2']),
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    color: Colors.black45,
                    fontSize: 18.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            alignment: Alignment.center,
            width: MediaQuery.of(context).size.width,
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const SizedBox(
                  height: 430,
                ),
                Text(
                  langdata.getValue(route: ['text3']),
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    color: Colors.black45,
                    fontSize: 18.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
