// ignore_for_file: depend_on_referenced_packages
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/login/login.dart';
import 'package:http/http.dart' as http;
import 'package:timal/pages/profile/functions/utils.dart';
import 'package:image/image.dart' as img;

final pb = PocketBase("https://api.timaljob.com");

Future<void> closeSession(
  BuildContext context,
  void Function(String) changeLang,
) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setBool('loginpage', false);
  await prefs.remove('token');
  await prefs.remove('model');
  await prefs.remove('email');
  pb.authStore.clear();

  if (!kIsWeb) {
    await OneSignal.logout();
  }

  Navigator.pushAndRemoveUntil(
    // ignore: use_build_context_synchronously
    context,
    MaterialPageRoute(
      builder: (context) => LoginPage(
        changeLang: changeLang,
      ),
    ),
    (Route<dynamic> route) => false,
  );
}

Future<void> recoveryPass() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final String? email = prefs.getString('email');
  await pb.collection('users').requestPasswordReset(email.toString());
}

Future<String> getProfilePic(
  BuildContext context,
  void Function(String) changeLang,
) async {
  try {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? model = prefs.getString('model');
    final String? token = prefs.getString('token');

    pb.authStore.save(
      token.toString(),
      model.toString(),
    );

    if (!pb.authStore.isValid) {
      if (!context.mounted) {
        return '';
      }
      closeSession(
        context,
        changeLang,
      );
      return '';
    }

    final resultList = await pb.collection('user_pic').getList(
          page: 1,
          perPage: 1,
          filter: 'user = "$model"',
        );

    if (resultList.totalItems > 0) {
      dynamic picData = resultList.items[0].toJson();
      String pic =
          'https://api.timaljob.com/api/files/${picData['collectionId']}/${picData['id']}/${picData['img']}';

      return pic;
    } else {
      return 'empty';
    }
  } catch (e) {
    QuickAlert.show(
      // ignore: use_build_context_synchronously
      context: context,
      width: kIsWeb ? 500 : double.infinity,
      type: QuickAlertType.error,
      title: "Error",
      text: e.toString(),
      confirmBtnText: 'OK',
      confirmBtnTextStyle: const TextStyle(
        color: Colors.white,
      ),
      confirmBtnColor: const Color(0xFF163564),
    );
    return 'error';
  }
}

Future<void> saveProfilePic(
  BuildContext context,
  void Function(String) changeLang,
  String title,
  String subtitle,
) async {
  final ImagePicker picker = ImagePicker();
  final XFile? image = await picker.pickImage(source: ImageSource.gallery);
  if (image == null) {
    debugPrint('No se seleccionó ningún archivo.');
    return;
  }

  String? mimeType = lookupMimeType(image.name);
  Uint8List originalBytes = await image.readAsBytes();

  // Comprimir imagen
  final originalImage = img.decodeImage(originalBytes);
  late Uint8List imageBytes;

  if (originalImage != null) {
    // Redimensionar si es muy grande (máximo 800px)
    var resizedImage = originalImage;
    if (originalImage.width > 800) {
      resizedImage = img.copyResize(originalImage, width: 800);
    }

    // Comprimir con calidad del 85%
    List<int> compressedBytes = img.encodeJpg(resizedImage, quality: 85);
    imageBytes = Uint8List.fromList(compressedBytes);
  } else {
    imageBytes = originalBytes;
  }

  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final String? model = prefs.getString('model');
  final String? token = prefs.getString('token');

  pb.authStore.save(
    token.toString(),
    model.toString(),
  );

  if (!pb.authStore.isValid) {
    if (context.mounted) {
      closeSession(
        context,
        changeLang,
      );
    }
  }

  try {
    final resultList = await pb.collection('user_pic').getList(
          page: 1,
          perPage: 1,
          filter: 'user = "$model"',
        );
    if (resultList.totalItems > 0) {
      dynamic picData = resultList.items[0].toJson();
      await pb.collection('user_pic').update(
        picData['id'],
        files: [
          http.MultipartFile.fromBytes(
            'img',
            imageBytes,
            filename: image.name,
            contentType: MediaType.parse(mimeType.toString()),
          ),
        ],
      );
    } else {
      await pb.collection('user_pic').create(
        body: {
          "user": model.toString(),
        },
        files: [
          http.MultipartFile.fromBytes(
            'img',
            imageBytes,
            filename: image.name,
            contentType: MediaType.parse(mimeType.toString()),
          ),
        ],
      );
    }
    QuickAlert.show(
      // ignore: use_build_context_synchronously
      context: context,
      width: kIsWeb ? 500 : double.infinity,
      type: QuickAlertType.success,
      title: title,
      text: subtitle,
      confirmBtnText: 'OK',
      confirmBtnTextStyle: const TextStyle(
        color: Colors.white,
      ),
      confirmBtnColor: const Color(0xFF163564),
    );
  } catch (e) {
    QuickAlert.show(
      // ignore: use_build_context_synchronously
      context: context,
      width: kIsWeb ? 500 : double.infinity,
      type: QuickAlertType.error,
      title: "Error",
      text: e.toString(),
      confirmBtnText: 'OK',
      confirmBtnTextStyle: const TextStyle(
        color: Colors.white,
      ),
      confirmBtnColor: const Color(0xFF163564),
    );
  }
}

Future<Map<String, dynamic>> getUserData(
  BuildContext context,
  void Function(String) changeLang,
) async {
  Map<String, String> userArray = {
    'name': '',
    'email': '',
    'type': '',
    'created': '',
    'updated': '',
  };
  try {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? model = prefs.getString('model');
    final String? token = prefs.getString('token');

    pb.authStore.save(
      token.toString(),
      model.toString(),
    );

    if (!pb.authStore.isValid) {
      if (!context.mounted) {
        return userArray;
      }
      closeSession(
        context,
        changeLang,
      );
      return userArray;
    }

    final resultList = await pb.collection('users').getList(
          page: 1,
          perPage: 1,
          filter: 'id >= "$model"',
        );

    if (resultList.totalItems > 0) {
      dynamic userData = resultList.items[0].toJson();
      dynamic created = userData['created'].split(' ');
      dynamic updated = userData['updated'].split(' ');
      userArray['name'] =
          '${capitalizeFirstLetter(userData['name'])} ${capitalizeFirstLetter(userData['lastname'])}';
      userArray['email'] = userData['email'];
      userArray['type'] = userData['type'];
      userArray['created'] = created[0];
      userArray['updated'] = updated[0];
    }

    return userArray;
  } catch (e) {
    QuickAlert.show(
      // ignore: use_build_context_synchronously
      context: context,
      width: kIsWeb ? 500 : double.infinity,
      type: QuickAlertType.error,
      title: "Error",
      text: e.toString(),
      confirmBtnText: 'OK',
      confirmBtnTextStyle: const TextStyle(
        color: Colors.white,
      ),
      confirmBtnColor: const Color(0xFF163564),
    );
    return userArray;
  }
}
