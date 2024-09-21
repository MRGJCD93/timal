import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:timal/pages/login/functions/alert.dart';
import 'package:timal/pages/register/register.dart';

class LoginPage extends StatefulWidget {
  final void Function(String) changeLang;
  const LoginPage({
    super.key,
    required this.changeLang,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late TextEditingController userController;
  late TextEditingController passController;
  bool obscureText = true;
  String emailRecovery = '';
  bool loadingbtn = false;

  @override
  void initState() {
    super.initState();
    userController = TextEditingController();
    passController = TextEditingController();
  }

  @override
  void dispose() {
    userController.dispose();
    passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return MultiStreamLanguage(
        screenRoute: const ['login'],
        builder: (c, langdata) => Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: 600,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(
                        height: 40,
                      ),
                      Container(
                        margin: const EdgeInsets.symmetric(
                          vertical: 40,
                          horizontal: 60,
                        ),
                        child: Column(
                          children: [
                            Text(
                              langdata.getValue(route: ['hello']),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 24,
                              ),
                            ),
                            const SizedBox(
                              height: 12,
                            ),
                            Text(
                              langdata.getValue(route: ['wellcome']),
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.symmetric(
                          vertical: 20,
                          horizontal: 16,
                        ),
                        child: Column(
                          children: [
                            TextField(
                              controller: userController,
                              decoration: InputDecoration(
                                labelText: langdata.getValue(route: ['email']),
                                border: const OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(8),
                                  ),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: const OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(8),
                                  ),
                                  borderSide: BorderSide(
                                    color: Color.fromARGB(124, 219, 217, 217),
                                  ),
                                ),
                                filled: true,
                                fillColor:
                                    const Color.fromARGB(124, 219, 217, 217),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 8.0,
                                  horizontal: 12.0,
                                ),
                                labelStyle: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 16.0,
                                ),
                                suffixIcon: const Icon(Icons.email),
                              ),
                            ),
                            const SizedBox(
                              height: 12,
                            ),
                            TextField(
                              obscureText: obscureText,
                              controller: passController,
                              decoration: InputDecoration(
                                labelText:
                                    langdata.getValue(route: ['password']),
                                border: const OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(8),
                                  ),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: const OutlineInputBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(8),
                                  ),
                                  borderSide: BorderSide(
                                    color: Colors.grey,
                                  ),
                                ),
                                filled: true,
                                fillColor:
                                    const Color.fromARGB(124, 219, 217, 217),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 8.0,
                                  horizontal: 12.0,
                                ),
                                labelStyle: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 16.0,
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    obscureText
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                  onPressed: () {
                                    if (context.mounted) {
                                      setState(() {
                                        obscureText = !obscureText;
                                      });
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        child: InkWell(
                          splashColor: Colors.transparent,
                          focusColor: Colors.transparent,
                          hoverColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          onTap: () {
                            forgotFunctionAlert(
                              context,
                              langdata,
                            );
                          },
                          child: Text(
                            langdata.getValue(route: ['forgot']),
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              color: Color(0xFF163564),
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 18,
                      ),
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: ElevatedButton(
                          onPressed: () async {
                            if (context.mounted) {
                              setState(() {
                                loadingbtn = true;
                              });
                            }
                            loginFunctionAlert(
                              userController.text,
                              passController.text,
                              context,
                              langdata,
                              widget.changeLang,
                            );
                            if (context.mounted) {
                              setState(() {
                                loadingbtn = false;
                              });
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF163564),
                            padding: const EdgeInsets.symmetric(
                              vertical: 20,
                            ),
                          ),
                          child: loadingbtn
                              ? const CircularProgressIndicator()
                              : Text(
                                  langdata.getValue(route: ['login']),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            langdata.getValue(route: ['account']),
                          ),
                          const SizedBox(
                            width: 6,
                          ),
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => RegisterPage(
                                    changeLang: widget.changeLang,
                                  ),
                                ),
                              );
                            },
                            child: Text(
                              langdata.getValue(route: ['signup']),
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                color: Color(0xFF163564),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 40,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16.0,
                        ),
                        margin: const EdgeInsets.symmetric(
                          horizontal: 46,
                          vertical: 20,
                        ),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Divider(
                                color: Colors.grey,
                                height: 1.5,
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Text(
                                langdata.getValue(route: ['or']),
                              ),
                            ),
                            const Expanded(
                              child: Divider(
                                color: Colors.grey,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          InkWell(
                            onTap: () {
                              if (kDebugMode) {
                                print('object');
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(
                                12,
                              ),
                              width: 50,
                              height: 50,
                              decoration: const BoxDecoration(
                                color: Color.fromARGB(132, 230, 229, 229),
                                borderRadius: BorderRadius.all(
                                  Radius.circular(
                                    100,
                                  ),
                                ),
                              ),
                              child: Image.asset('assets/images/google.png'),
                            ),
                          ),
                          const SizedBox(
                            width: 20,
                          ),
                          InkWell(
                            onTap: () {
                              if (kDebugMode) {
                                print('object');
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(
                                12,
                              ),
                              width: 50,
                              height: 50,
                              decoration: const BoxDecoration(
                                color: Color.fromARGB(132, 230, 229, 229),
                                borderRadius: BorderRadius.all(
                                  Radius.circular(
                                    100,
                                  ),
                                ),
                              ),
                              child: Image.asset('assets/images/phone.png'),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      return MultiStreamLanguage(
        screenRoute: const ['login'],
        builder: (c, langdata) => Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    height: 40,
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(
                      vertical: 40,
                      horizontal: 60,
                    ),
                    child: Column(
                      children: [
                        Text(
                          langdata.getValue(route: ['hello']),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 24,
                          ),
                        ),
                        const SizedBox(
                          height: 12,
                        ),
                        Text(
                          langdata.getValue(route: ['wellcome']),
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(
                      vertical: 20,
                      horizontal: 16,
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: userController,
                          decoration: InputDecoration(
                            labelText: langdata.getValue(route: ['email']),
                            border: const OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(8),
                              ),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: const OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(8),
                              ),
                              borderSide: BorderSide(
                                color: Color.fromARGB(124, 219, 217, 217),
                              ),
                            ),
                            filled: true,
                            fillColor: const Color.fromARGB(124, 219, 217, 217),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 8.0,
                              horizontal: 12.0,
                            ),
                            labelStyle: const TextStyle(
                              color: Colors.black,
                              fontSize: 16.0,
                            ),
                            suffixIcon: const Icon(Icons.email),
                          ),
                        ),
                        const SizedBox(
                          height: 12,
                        ),
                        TextField(
                          obscureText: obscureText,
                          controller: passController,
                          decoration: InputDecoration(
                            labelText: langdata.getValue(route: ['password']),
                            border: const OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(8),
                              ),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: const OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(8),
                              ),
                              borderSide: BorderSide(
                                color: Colors.grey,
                              ),
                            ),
                            filled: true,
                            fillColor: const Color.fromARGB(124, 219, 217, 217),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 8.0,
                              horizontal: 12.0,
                            ),
                            labelStyle: const TextStyle(
                              color: Colors.black,
                              fontSize: 16.0,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                obscureText
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                              onPressed: () {
                                if (context.mounted) {
                                  setState(() {
                                    obscureText = !obscureText;
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ),
                    child: InkWell(
                      splashColor: Colors.transparent,
                      focusColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      onTap: () {
                        forgotFunctionAlert(
                          context,
                          langdata,
                        );
                      },
                      child: Text(
                        langdata.getValue(route: ['forgot']),
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: Color(0xFF163564),
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 18,
                  ),
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: ElevatedButton(
                      onPressed: () async {
                        if (context.mounted) {
                          setState(() {
                            loadingbtn = true;
                          });
                        }
                        loginFunctionAlert(
                          userController.text,
                          passController.text,
                          context,
                          langdata,
                          widget.changeLang,
                        );
                        if (context.mounted) {
                          setState(() {
                            loadingbtn = false;
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF163564),
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                      ),
                      child: loadingbtn
                          ? const CircularProgressIndicator()
                          : Text(
                              langdata.getValue(route: ['login']),
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        langdata.getValue(route: ['account']),
                      ),
                      const SizedBox(
                        width: 6,
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RegisterPage(
                                changeLang: widget.changeLang,
                              ),
                            ),
                          );
                        },
                        child: Text(
                          langdata.getValue(route: ['signup']),
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: Color(0xFF163564),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 40,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 16.0,
                    ),
                    margin: const EdgeInsets.symmetric(
                      horizontal: 46,
                      vertical: 20,
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Divider(
                            color: Colors.grey,
                            height: 1.5,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            langdata.getValue(route: ['or']),
                          ),
                        ),
                        const Expanded(
                          child: Divider(
                            color: Colors.grey,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap: () {
                          if (kDebugMode) {
                            print('object');
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(
                            12,
                          ),
                          width: 50,
                          height: 50,
                          decoration: const BoxDecoration(
                            color: Color.fromARGB(132, 230, 229, 229),
                            borderRadius: BorderRadius.all(
                              Radius.circular(
                                100,
                              ),
                            ),
                          ),
                          child: Image.asset('assets/images/google.png'),
                        ),
                      ),
                      const SizedBox(
                        width: 20,
                      ),
                      InkWell(
                        onTap: () {
                          if (kDebugMode) {
                            print('object');
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(
                            12,
                          ),
                          width: 50,
                          height: 50,
                          decoration: const BoxDecoration(
                            color: Color.fromARGB(132, 230, 229, 229),
                            borderRadius: BorderRadius.all(
                              Radius.circular(
                                100,
                              ),
                            ),
                          ),
                          child: Image.asset('assets/images/phone.png'),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
  }
}
