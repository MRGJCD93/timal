// ignore_for_file: depend_on_referenced_packages

import 'dart:convert';
import 'dart:io';

import 'package:chatview/chatview.dart';
import 'package:fetch_client/fetch_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http_parser/http_parser.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/login/login.dart';
import 'package:timal/pages/projects/functions/utils.dart';
import 'package:http/http.dart' as http;
import 'package:mime/mime.dart';
import 'package:path/path.dart';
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

Future<Map<String, dynamic>> getProjectDataById(
  BuildContext context,
  void Function(String) changeLang,
  String projectId,
) async {
  Map<String, dynamic> projectRes = {};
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
        return projectRes;
      }
      closeSession(
        context,
        changeLang,
      );
      return projectRes;
    }

    final record = await pb.collection('projects').getOne(
          projectId,
        );

    projectRes = record.toJson();

    return projectRes;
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
    return projectRes;
  }
}

Future<String> getProfilePic(
  BuildContext context,
  void Function(String) changeLang,
  String userId,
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
          filter: 'user = "$userId"',
        );

    if (resultList.totalItems > 0) {
      dynamic picData = resultList.items[0].toJson();
      String pic =
          'https://api.timaljob.com/api/files/${picData['collectionId']}/${picData['id']}/${picData['img']}';

      return pic;
    } else {
      return 'https://app.timaljob.com/assets/assets/images/profile_pic.png';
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

Future<List<dynamic>> getChatUserData(
  BuildContext context,
  void Function(String) changeLang,
  String companyId,
) async {
  List<dynamic> response = [];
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
        return response;
      }
      closeSession(
        context,
        changeLang,
      );
      return response;
    }

    final resultList = await pb.collection('users').getList(
          page: 1,
          perPage: 500,
          filter: 'id != "$model" && company_id = "$companyId"',
        );

    if (resultList.totalItems > 0) {
      for (var i = 0; i < resultList.items.length; i++) {
        var dataItem = resultList.items[i].toJson();
        final resulPic = await pb.collection('user_pic').getList(
              page: 1,
              perPage: 1,
              filter: 'user = "${dataItem['id']}"',
            );
        String pic = '';
        if (resulPic.totalItems > 0) {
          dynamic picData = resulPic.items[0].toJson();
          pic =
              'https://api.timaljob.com/api/files/${picData['collectionId']}/${picData['id']}/${picData['img']}';
        } else {
          pic = 'https://app.timaljob.com/assets/assets/images/profile_pic.png';
        }
        Map<String, String> userArray = {
          'name':
              '${capitalizeFirstLetter(dataItem['name'])} ${capitalizeFirstLetter(dataItem['lastname'])}',
          'id': dataItem['id'],
          'pic': pic,
          'email': dataItem['email'],
        };
        response.add(userArray);
      }
    }

    return response;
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
    return response;
  }
}

Future<List<dynamic>> getChatCompanyData(
  BuildContext context,
  void Function(String) changeLang,
  String companyId,
) async {
  List<dynamic> response = [];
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
        return response;
      }
      closeSession(
        context,
        changeLang,
      );
      return response;
    }

    final resultList = await pb.collection('company').getList(
          page: 1,
          perPage: 1,
          filter: 'user != "$model" && id = "$companyId"',
          expand: 'user',
        );

    if (resultList.totalItems > 0) {
      for (var i = 0; i < resultList.items.length; i++) {
        var dataItem = resultList.items[i].toJson();
        final resulPic = await pb.collection('user_pic').getList(
              page: 1,
              perPage: 1,
              filter: 'user = "${dataItem['expand']['user']['id']}"',
            );
        String pic = '';
        if (resulPic.totalItems > 0) {
          dynamic picData = resulPic.items[0].toJson();
          pic =
              'https://api.timaljob.com/api/files/${picData['collectionId']}/${picData['id']}/${picData['img']}';
        } else {
          pic = 'https://app.timaljob.com/assets/assets/images/profile_pic.png';
        }
        Map<String, String> userArray = {
          'name':
              '${capitalizeFirstLetter(dataItem['expand']['user']['name'])} ${capitalizeFirstLetter(dataItem['expand']['user']['lastname'])}',
          'id': dataItem['expand']['user']['id'],
          'pic': pic,
          'email': dataItem['expand']['user']['email'],
        };
        response.add(userArray);
      }
    }

    return response;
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
    return response;
  }
}

Future<void> saveMessage(
  BuildContext context,
  void Function(String) changeLang,
  String projectId,
  String menssage,
  String createdAt,
  String replymessageMessageid,
  String replymessageMessage,
  String replymessageReplyto,
  String replymessageReplyby,
  String replymessageMessagetype,
  String replymessageVoicemessageduration,
  List<dynamic> reactionReactions,
  List<dynamic> reactionReacteduserids,
  String messageType,
  String voiceMessageDuration,
  String status,
  String companyId,
  List<ChatUser> otherUsers,
  List<String> usersEmail,
  String projectName,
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
      if (context.mounted) {
        closeSession(
          context,
          changeLang,
        );
      }
    }

    final body = <String, dynamic>{
      "project": projectId,
      "message": menssage,
      "createdAt": createdAt,
      "replyMessage_messageId": replymessageMessageid,
      "replyMessage_message": replymessageMessage,
      "replyMessage_replyTo": replymessageReplyto,
      "replyMessage_replyBy": replymessageReplyby,
      "replyMessage_messageType": replymessageMessagetype,
      "replyMessage_voiceMessageDuration": replymessageVoicemessageduration,
      "reaction_reactions": reactionReactions,
      "reaction_reactedUserIds": reactionReacteduserids,
      "messageType": messageType,
      "voiceMessageDuration": voiceMessageDuration,
      "status": status,
      "sentBy": model
    };
    if (messageType == 'MessageType.image') {
      final file = File(body['message']);
      Uint8List originalBytes = await file.readAsBytes();
      String fileNameFinal = basename(body['message']);
      String? mimeType = lookupMimeType(body['message']);

      // Comprimir imagen
      final originalImage = img.decodeImage(originalBytes);
      late Uint8List imageBytes;

      if (originalImage != null) {
        // Redimensionar si es muy grande (máximo 1200px para fotos de chat)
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

      body['message'] = 'image';
      await pb.collection('chats').create(
        body: body,
        files: [
          http.MultipartFile.fromBytes(
            'file',
            imageBytes, // Usando la imagen comprimida
            filename: fileNameFinal,
            contentType:
                MediaType.parse(mimeType ?? 'application/octet-stream'),
          ),
        ],
      );
    } else if (messageType == 'MessageType.voice') {
      final file = File(body['message']);
      Uint8List fileBytes = await file.readAsBytes();
      String fileNameFinal = basename(body['message']);
      String? mimeType = lookupMimeType(body['message']);
      body['message'] = 'voice';
      await pb.collection('chats').create(
        body: body,
        files: [
          http.MultipartFile.fromBytes(
            'file',
            fileBytes,
            filename: fileNameFinal,
            contentType:
                MediaType.parse(mimeType ?? 'application/octet-stream'),
          ),
        ],
      );
    } else if (messageType == 'MessageType.file') {
      List<String> parts = body['message'].split('--');
      String fileName = parts[0];
      String base64File = parts[1];
      Uint8List fileBytes = base64Decode(base64File);
      String? mimeType = lookupMimeType(fileName) ?? 'application/octet-stream';
      body['message'] = 'file';
      await pb.collection('chats').create(
        body: body,
        files: [
          http.MultipartFile.fromBytes(
            'file',
            fileBytes,
            filename: fileName,
            contentType: MediaType.parse(mimeType),
          ),
        ],
      );
    } else {
      await pb.collection('chats').create(body: body);
    }

    for (var i = 0; i < otherUsers.length; i++) {
      if (otherUsers[i].id != 'startmsg') {
        await pb.collection('notifications').create(body: {
          "user": otherUsers[i].id,
          "type": 'chat',
          "view": false,
          "ref": projectId,
          "project": projectId,
          "company": companyId,
        });
      }
    }
    await sendNotificationPush(usersEmail, projectName);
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

Future<List<dynamic>> getLastChats(
  BuildContext context,
  void Function(String) changeLang,
  String projectId,
) async {
  List<dynamic> response = [];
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
        return response;
      }
      closeSession(
        context,
        changeLang,
      );
      return response;
    }

    final resultList = await pb.collection('chats').getList(
          page: 1,
          perPage: 50,
          filter: 'project = "$projectId" && sentBy != ""',
          sort: '-created',
        );

    if (resultList.totalItems > 0) {
      response = resultList.items.reversed.toList();
    }

    return response;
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
    return response;
  }
}

Future<dynamic> getMoreChats(
  BuildContext context,
  void Function(String) changeLang,
  String projectId,
  int pageGlobal,
) async {
  dynamic response = [];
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
        return response;
      }
      closeSession(
        context,
        changeLang,
      );
      return response;
    }

    final resultList = await pb.collection('chats').getList(
          page: pageGlobal,
          perPage: 50,
          filter: 'project = "$projectId" && sentBy != ""',
          sort: '-created',
        );

    if (resultList.totalItems > 0) {
      response = resultList;
    }

    return response;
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
    return response;
  }
}

Future<void> sendNotificationPush(
  List<String> usersId,
  String projectName,
) async {
  try {
    final client = kIsWeb ? FetchClient(mode: RequestMode.cors) : http.Client();

    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Basic YjFhYWIxZDYtNjRmMy00M2EzLTllNDgtOWY3ZjgyN2U2NmU2',
    };

    var body = json.encode({
      "app_id": "04ef23fb-cbf2-48c9-b5f2-19a9512a59e1",
      "include_external_user_ids": usersId,
      "contents": {
        "en": "New message - $projectName",
        "es": "Nuevo mensaje - $projectName",
      },
      "channel_for_external_user_ids": "push"
    });

    var response = await client.post(
      Uri.parse('https://onesignal.com/api/v1/notifications'),
      headers: headers,
      body: body,
    );

    if (response.statusCode == 200) {
      if (kDebugMode) {
        print('Notificación enviada exitosamente');
      }
    } else {
      if (kDebugMode) {
        print('Error al enviar notificación: ${response.reasonPhrase}');
      }
    }

    client.close();
  } catch (e) {
    if (kDebugMode) {
      print('Error en sendNotificationPush: $e');
    }
  }
}
