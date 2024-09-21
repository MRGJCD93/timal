import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:timal/pages/login/login.dart';
import 'package:timal/pages/register/functions/alerts.dart';

class RegisterPage extends StatefulWidget {
  final void Function(String) changeLang;
  const RegisterPage({
    super.key,
    required this.changeLang,
  });

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  late TextEditingController nameController;
  late TextEditingController lastnameController;
  late TextEditingController userController;
  late TextEditingController numberController;
  late TextEditingController passController;
  late TextEditingController companyIdController;
  bool obscureText = true;
  String _selectedValue = 'company';
  final List<String> _options = ['company', 'employee'];
  bool showCompanyId = false;
  bool loadingbtn = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
    lastnameController = TextEditingController();
    userController = TextEditingController();
    numberController = TextEditingController();
    passController = TextEditingController();
    companyIdController = TextEditingController();
  }

  @override
  void dispose() {
    nameController.dispose();
    lastnameController.dispose();
    userController.dispose();
    numberController.dispose();
    passController.dispose();
    companyIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return MultiStreamLanguage(
        screenRoute: const ['register'],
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
                            controller: nameController,
                            decoration: InputDecoration(
                              labelText: langdata.getValue(route: ['name']),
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
                              suffixIcon: const Icon(Icons.person),
                            ),
                          ),
                          const SizedBox(
                            height: 12,
                          ),
                          TextField(
                            controller: lastnameController,
                            decoration: InputDecoration(
                              labelText: langdata.getValue(route: ['lastname']),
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
                              suffixIcon: const Icon(Icons.person),
                            ),
                          ),
                          const SizedBox(
                            height: 12,
                          ),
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
                            controller: numberController,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              labelText: langdata.getValue(route: ['phone']),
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
                              suffixIcon: const Icon(Icons.phone),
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
                          const SizedBox(
                            height: 12,
                          ),
                          InputDecorator(
                            decoration: InputDecoration(
                              labelText:
                                  langdata.getValue(route: ['user_type']),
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
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                hint: Text(
                                  _selectedValue.toString(),
                                ),
                                value: _selectedValue,
                                items: _options.map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value),
                                  );
                                }).toList(),
                                onChanged: (String? newValue) {
                                  if (newValue == 'company') {
                                    if (context.mounted) {
                                      setState(() {
                                        _selectedValue = newValue.toString();
                                        showCompanyId = false;
                                      });
                                    }
                                  } else {
                                    if (context.mounted) {
                                      setState(() {
                                        _selectedValue = newValue.toString();
                                        showCompanyId = true;
                                      });
                                    }
                                  }
                                },
                              ),
                            ),
                          ),
                          showCompanyId
                              ? const SizedBox(
                                  height: 12,
                                )
                              : Container(),
                          showCompanyId
                              ? TextField(
                                  controller: companyIdController,
                                  decoration: InputDecoration(
                                    labelText:
                                        langdata.getValue(route: ['companyId']),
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
                                    fillColor: const Color.fromARGB(
                                        124, 219, 217, 217),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 8.0,
                                      horizontal: 12.0,
                                    ),
                                    labelStyle: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 16.0,
                                    ),
                                    suffixIcon: const Icon(
                                      Icons.business_outlined,
                                    ),
                                  ),
                                )
                              : Container(),
                        ],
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
                          registerFunctionAlert(
                            context,
                            userController.text,
                            nameController.text,
                            lastnameController.text,
                            numberController.text,
                            passController.text,
                            _selectedValue,
                            companyIdController.text,
                            showCompanyId,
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
                                langdata.getValue(route: ['register']),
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
                                builder: (context) => LoginPage(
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
                  ],
                ),
              ),
            ),
          )),
        ),
      );
    } else {
      return MultiStreamLanguage(
        screenRoute: const ['register'],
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
                          controller: nameController,
                          decoration: InputDecoration(
                            labelText: langdata.getValue(route: ['name']),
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
                            suffixIcon: const Icon(Icons.person),
                          ),
                        ),
                        const SizedBox(
                          height: 12,
                        ),
                        TextField(
                          controller: lastnameController,
                          decoration: InputDecoration(
                            labelText: langdata.getValue(route: ['lastname']),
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
                            suffixIcon: const Icon(Icons.person),
                          ),
                        ),
                        const SizedBox(
                          height: 12,
                        ),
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
                          controller: numberController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: langdata.getValue(route: ['phone']),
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
                            suffixIcon: const Icon(Icons.phone),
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
                        const SizedBox(
                          height: 12,
                        ),
                        InputDecorator(
                          decoration: InputDecoration(
                            labelText: langdata.getValue(route: ['user_type']),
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
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              hint: Text(
                                _selectedValue.toString(),
                              ),
                              value: _selectedValue,
                              items: _options.map((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                              onChanged: (String? newValue) {
                                if (newValue == 'company') {
                                  if (context.mounted) {
                                    setState(() {
                                      _selectedValue = newValue.toString();
                                      showCompanyId = false;
                                    });
                                  }
                                } else {
                                  if (context.mounted) {
                                    setState(() {
                                      _selectedValue = newValue.toString();
                                      showCompanyId = true;
                                    });
                                  }
                                }
                              },
                            ),
                          ),
                        ),
                        showCompanyId
                            ? const SizedBox(
                                height: 12,
                              )
                            : Container(),
                        showCompanyId
                            ? TextField(
                                controller: companyIdController,
                                decoration: InputDecoration(
                                  labelText:
                                      langdata.getValue(route: ['companyId']),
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
                                  suffixIcon: const Icon(
                                    Icons.business_outlined,
                                  ),
                                ),
                              )
                            : Container(),
                      ],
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
                        registerFunctionAlert(
                          context,
                          userController.text,
                          nameController.text,
                          lastnameController.text,
                          numberController.text,
                          passController.text,
                          _selectedValue,
                          companyIdController.text,
                          showCompanyId,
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
                              langdata.getValue(route: ['register']),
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
                              builder: (context) => LoginPage(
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
                ],
              ),
            ),
          ),
        ),
      );
    }
  }
}
