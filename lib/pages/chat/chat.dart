// ignore_for_file: use_build_context_synchronously

import 'dart:io';

import 'package:chatview/chatview.dart';
import 'package:fetch_client/fetch_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/chat/functions/pocketbase.dart';
import 'package:timal/pages/chat/functions/theme.dart';
import 'package:timal/pages/projects/functions/pocketbase.dart';
import 'package:timal/pages/projects/functions/utils.dart';

final pb = PocketBase(
  "https://api.timaljob.com",
  // load the fetch_client only for web, otherwise - fallback to the default http.Client()
  httpClientFactory: kIsWeb ? () => FetchClient(mode: RequestMode.cors) : null,
);

class ChatPage extends StatefulWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const ChatPage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  bool loading = true;
  Map<String, dynamic> project = {};
  AppTheme theme = LightTheme();
  bool isDarkTheme = false;
  late ChatController _chatController;
  String projectIdFinal = '';
  String companyIdFInal = '';
  bool isSending = false;
  int page = 1;
  bool lastPage = false;
  List<String> usersEmail = [];

  @override
  void initState() {
    super.initState();
    loadChat();
  }

  @override
  void dispose() {
    pb.collection('chats').unsubscribe();
    super.dispose();
  }

  Future<void> loadChat() async {
    try {
      if (context.mounted) {
        setState(() {
          loading = true;
        });
      }
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? projectId = prefs.getString('projectId');
      final String? companyId = prefs.getString('companyId');
      final Map<String, dynamic> projectData = await getProjectDataById(
        context,
        widget.changeLang,
        projectId.toString(),
      );
      Map<String, dynamic> userData = await getUserData(
        context,
        widget.changeLang,
      );
      final String userPicData = await getProfilePic(
        context,
        widget.changeLang,
        userData['id'],
      );
      List<ChatUser> entryUser = [
        ChatUser(
          id: 'startmsg',
          name: 'App system',
          profilePhoto:
              'https://app.timaljob.com/assets/assets/images/newproject.png',
        ),
      ];
      final List<dynamic> chatUsers = await getChatUserData(
        context,
        widget.changeLang,
        companyId.toString(),
      );
      for (var i = 0; i < chatUsers.length; i++) {
        ChatUser chatEntry = ChatUser(
          id: chatUsers[i]['id'],
          name: chatUsers[i]['name'],
          profilePhoto: chatUsers[i]['pic'],
        );
        entryUser.add(chatEntry);
        usersEmail.add(chatUsers[i]['email']);
      }
      if (userData['type'] != 'company') {
        final List<dynamic> chatCompany = await getChatCompanyData(
          context,
          widget.changeLang,
          companyId.toString(),
        );
        for (var i = 0; i < chatCompany.length; i++) {
          ChatUser chatEntry = ChatUser(
            id: chatCompany[i]['id'],
            name: chatCompany[i]['name'],
            profilePhoto: chatCompany[i]['pic'],
          );
          entryUser.add(chatEntry);
          usersEmail.add(chatCompany[i]['email']);
        }
      }
      List<Message> oldMessages = [];
      final List<dynamic> lastMsg = await getLastChats(
        context,
        widget.changeLang,
        projectId.toString(),
      );
      if (lastMsg.isNotEmpty) {
        for (var i = 0; i < lastMsg.length; i++) {
          final item = lastMsg[i].toJson();
          if (item['messageType'] == 'MessageType.voice') {
            if (!kIsWeb) {
              File cachedAudio = await DefaultCacheManager().getSingleFile(
                'https://api.timaljob.com/api/files/${item['collectionId']}/${item['id']}/${item['file']}',
                key: item['file'],
              );
              oldMessages.add(
                Message(
                  id: item['id'],
                  message: cachedAudio.path,
                  createdAt: DateTime.parse(item['createdAt']),
                  sentBy: item['sentBy'],
                  replyMessage: ReplyMessage(
                    messageId: item['replyMessage_messageId'],
                    message: item['replyMessage_message'],
                    replyTo: item['replyMessage_replyTo'],
                    replyBy: item['replyMessage_replyBy'],
                    messageType:
                        item['replyMessage_messageType'] == 'MessageType.text'
                            ? MessageType.text
                            : item['replyMessage_messageType'] ==
                                    'MessageType.image'
                                ? MessageType.image
                                : item['replyMessage_messageType'] ==
                                        'MessageType.voice'
                                    ? MessageType.voice
                                    : item['replyMessage_messageType'] ==
                                            'MessageType.file'
                                        ? MessageType.file
                                        : MessageType.custom,
                    voiceMessageDuration: null,
                  ),
                  /* reaction: Reaction(
            reactions: e.record?.data['reaction_reactions'],
            reactedUserIds: e.record?.data['reaction_reactedUserIds'],
          ), */
                  messageType: item['messageType'] == 'MessageType.text'
                      ? MessageType.text
                      : item['messageType'] == 'MessageType.image'
                          ? MessageType.image
                          : item['messageType'] == 'MessageType.voice'
                              ? MessageType.voice
                              : item['messageType'] == 'MessageType.file'
                                  ? MessageType.file
                                  : MessageType.custom,
                  voiceMessageDuration: null,
                  status: item['status'] == 'MessageStatus.read'
                      ? MessageStatus.read
                      : MessageStatus.pending,
                ),
              );
            }
          } else {
            oldMessages.add(
              Message(
                id: item['id'],
                message: item['messageType'] == 'MessageType.text'
                    ? item['message']
                    : 'https://api.timaljob.com/api/files/${item['collectionId']}/${item['id']}/${item['file']}',
                createdAt: DateTime.parse(item['createdAt']),
                sentBy: item['sentBy'],
                replyMessage: ReplyMessage(
                  messageId: item['replyMessage_messageId'],
                  message: item['replyMessage_message'],
                  replyTo: item['replyMessage_replyTo'],
                  replyBy: item['replyMessage_replyBy'],
                  messageType: item['replyMessage_messageType'] ==
                          'MessageType.text'
                      ? MessageType.text
                      : item['replyMessage_messageType'] == 'MessageType.image'
                          ? MessageType.image
                          : item['replyMessage_messageType'] ==
                                  'MessageType.voice'
                              ? MessageType.voice
                              : item['replyMessage_messageType'] ==
                                      'MessageType.file'
                                  ? MessageType.file
                                  : MessageType.custom,
                  voiceMessageDuration: null,
                ),
                /* reaction: Reaction(
            reactions: e.record?.data['reaction_reactions'],
            reactedUserIds: e.record?.data['reaction_reactedUserIds'],
          ), */
                messageType: item['messageType'] == 'MessageType.text'
                    ? MessageType.text
                    : item['messageType'] == 'MessageType.image'
                        ? MessageType.image
                        : item['messageType'] == 'MessageType.voice'
                            ? MessageType.voice
                            : item['messageType'] == 'MessageType.file'
                                ? MessageType.file
                                : MessageType.custom,
                voiceMessageDuration: null,
                status: item['status'] == 'MessageStatus.read'
                    ? MessageStatus.read
                    : MessageStatus.pending,
              ),
            );
          }
        }
      } else {
        oldMessages.add(
          Message(
            id: '1',
            message: "Chat started",
            createdAt: DateTime.now(),
            sentBy: 'startmsg',
            messageType: MessageType.text,
            status: MessageStatus.read,
          ),
        );
      }
      suscribirCambiosGlobales(
        projectId.toString(),
      );
      if (context.mounted) {
        setState(() {
          project = projectData;
          projectIdFinal = projectId.toString();
          companyIdFInal = companyId.toString();
          _chatController = ChatController(
            initialMessageList: oldMessages,
            scrollController: ScrollController(),
            currentUser: ChatUser(
              id: userData['id'],
              name: userData['name'],
              profilePhoto: userPicData,
            ),
            otherUsers: entryUser,
          );
          loading = false;
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
    }
  }

  Future<void> suscribirCambiosGlobales(String projectId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? model = prefs.getString('model');
    final String? token = prefs.getString('token');

    pb.authStore.save(
      token.toString(),
      model.toString(),
    );

    pb.collection('chats').subscribe('*', (e) async {
      File cachedAudio;
      // Verifica si el tipo de mensaje es de voz
      if (e.record?.data['messageType'] == 'MessageType.voice') {
        //print('Conectado al WebSocket');
        if (!kIsWeb) {
          try {
            cachedAudio = await DefaultCacheManager().getSingleFile(
              'https://api.timaljob.com/api/files/${e.record?.collectionId}/${e.record?.id}/${e.record?.data['file']}',
            ); // Guarda la ruta del archivo de audio
            _chatController.addMessage(
              Message(
                id: e.record!.id,
                message: cachedAudio.path,
                createdAt: DateTime.parse(e.record?.data['createdAt']),
                sentBy: e.record?.data['sentBy'],
                replyMessage: ReplyMessage(
                  messageId: e.record?.data['replyMessage_messageId'],
                  message: e.record?.data['replyMessage_message'],
                  replyTo: e.record?.data['replyMessage_replyTo'],
                  replyBy: e.record?.data['replyMessage_replyBy'],
                  messageType: e.record?.data['replyMessage_messageType'] ==
                          'MessageType.text'
                      ? MessageType.text
                      : e.record?.data['replyMessage_messageType'] ==
                              'MessageType.image'
                          ? MessageType.image
                          : e.record?.data['replyMessage_messageType'] ==
                                  'MessageType.voice'
                              ? MessageType.voice
                              : e.record?.data['replyMessage_messageType'] ==
                                      'MessageType.file'
                                  ? MessageType.file
                                  : MessageType.custom,
                  voiceMessageDuration: null,
                ),
                messageType: e.record?.data['messageType'] == 'MessageType.text'
                    ? MessageType.text
                    : e.record?.data['messageType'] == 'MessageType.image'
                        ? MessageType.image
                        : e.record?.data['messageType'] == 'MessageType.voice'
                            ? MessageType.voice
                            : e.record?.data['messageType'] ==
                                    'MessageType.file'
                                ? MessageType.file
                                : MessageType.custom,
                voiceMessageDuration: null,
                status: e.record?.data['status'] == 'MessageStatus.read'
                    ? MessageStatus.read
                    : MessageStatus.pending,
              ),
            );
          } catch (error) {
            if (kDebugMode) {
              print('Error descargando archivo de voz: $error');
            }
          }
        }
      } else {
        _chatController.addMessage(
          Message(
            id: e.record!.id,
            message: e.record?.data['messageType'] == 'MessageType.text'
                ? e.record?.data['message']
                : 'https://api.timaljob.com/api/files/${e.record?.collectionId}/${e.record?.id}/${e.record?.data['file']}',
            createdAt: DateTime.parse(e.record?.data['createdAt']),
            sentBy: e.record?.data['sentBy'],
            replyMessage: ReplyMessage(
              messageId: e.record?.data['replyMessage_messageId'],
              message: e.record?.data['replyMessage_message'],
              replyTo: e.record?.data['replyMessage_replyTo'],
              replyBy: e.record?.data['replyMessage_replyBy'],
              messageType: e.record?.data['replyMessage_messageType'] ==
                      'MessageType.text'
                  ? MessageType.text
                  : e.record?.data['replyMessage_messageType'] ==
                          'MessageType.image'
                      ? MessageType.image
                      : e.record?.data['replyMessage_messageType'] ==
                              'MessageType.voice'
                          ? MessageType.voice
                          : e.record?.data['replyMessage_messageType'] ==
                                  'MessageType.file'
                              ? MessageType.file
                              : MessageType.custom,
              voiceMessageDuration: null,
            ),
            messageType: e.record?.data['messageType'] == 'MessageType.text'
                ? MessageType.text
                : e.record?.data['messageType'] == 'MessageType.image'
                    ? MessageType.image
                    : e.record?.data['messageType'] == 'MessageType.voice'
                        ? MessageType.voice
                        : e.record?.data['messageType'] == 'MessageType.file'
                            ? MessageType.file
                            : MessageType.custom,
            voiceMessageDuration: null,
            status: e.record?.data['status'] == 'MessageStatus.read'
                ? MessageStatus.read
                : MessageStatus.pending,
          ),
        );
      }
    }, filter: 'project = "$projectId"');
  }

  /* [
          Message(
            id: '1',
            message: "Hi!",
            createdAt: DateTime.now(),
            sentBy: userData['id'],
            replyMessage: ReplyMessage(
              messageId: '',
              message: '',
              replyTo: '',
              replyBy: '',
              messageType: MessageType.text,
              voiceMessageDuration: null,
            ),
            reaction: Reaction(
              reactions: [],
              reactedUserIds: [],
            ),
            messageType: MessageType.text,
            voiceMessageDuration: null,
            status: MessageStatus.read,
          ),
          Message(
            id: '2',
            message: "Hi!",
            createdAt: DateTime.now(),
            sentBy: '2',
            status: MessageStatus.read,
          ),
          Message(
            id: '3',
            message: "We can meet?I am free",
            createdAt: DateTime.now(),
            sentBy: userData['id'],
            status: MessageStatus.read,
          ),
          Message(
            id: '4',
            message: "Can you write the time and place of the meeting?",
            createdAt: DateTime.now(),
            sentBy: userData['id'],
            status: MessageStatus.read,
          ),
          Message(
            id: '5',
            message: "That's fine",
            createdAt: DateTime.now(),
            sentBy: '2',
            reaction: Reaction(reactions: [
              '\u{2764}'
            ], reactedUserIds: [
              userData['id'],
            ]),
            status: MessageStatus.read,
          ),
          Message(
            id: '6',
            message: "When to go ?",
            createdAt: DateTime.now(),
            sentBy: '3',
            status: MessageStatus.read,
          ),
          Message(
            id: '7',
            message: "I guess Simform will reply",
            createdAt: DateTime.now(),
            sentBy: '4',
            status: MessageStatus.read,
          ),
          Message(
            id: '8',
            message: "https://bit.ly/3JHS2Wl",
            createdAt: DateTime.now(),
            sentBy: '2',
            reaction: Reaction(
              reactions: ['\u{2764}', '\u{1F44D}', '\u{1F44D}'],
              reactedUserIds: ['2', '3', '4'],
            ),
            status: MessageStatus.read,
            replyMessage: const ReplyMessage(
              message: "Can you write the time and place of the meeting?",
              replyTo: '1cbuaf41pxmrq23',
              replyBy: '2',
              messageId: '4',
            ),
          ),
          Message(
            id: '9dt',
            message: "Done",
            createdAt: DateTime.now(),
            sentBy: userData['id'],
            status: MessageStatus.read,
            reaction: Reaction(
              reactions: [
                '\u{2764}',
                '\u{2764}',
                '\u{2764}',
              ],
              reactedUserIds: ['2', '3', '4'],
            ),
          ),
          Message(
            id: '10',
            message: "Thank you!!",
            status: MessageStatus.read,
            createdAt: DateTime.now(),
            sentBy: userData['id'],
            reaction: Reaction(
              reactions: ['\u{2764}', '\u{2764}', '\u{2764}', '\u{2764}'],
              reactedUserIds: [
                '2',
                '4',
                '3',
                userData['id'],
              ],
            ),
          ),
          Message(
            id: '11',
            message: "https://miro.medium.com/max/1000/0*s7of7kWnf9fDg4XM.jpeg",
            createdAt: DateTime.now(),
            messageType: MessageType.image,
            sentBy: userData['id'],
            reaction: Reaction(reactions: ['\u{2764}'], reactedUserIds: ['2']),
            status: MessageStatus.read,
          ),
          Message(
            id: '12',
            message: "🤩🤩",
            createdAt: DateTime.now(),
            sentBy: '2',
            status: MessageStatus.read,
          ),
        ]
 */
  /* void _showHideTypingIndicator() {
    _chatController.setTypingIndicator = !_chatController.showTypingIndicator;
  } */

  /* void receiveMessage() async {
    _chatController.addMessage(
      Message(
        id: DateTime.now().toString(),
        message: 'I will schedule the meeting.',
        createdAt: DateTime.now(),
        sentBy: '2',
      ),
    );
    await Future.delayed(const Duration(milliseconds: 500));
    _chatController.addReplySuggestions([
      const SuggestionItemData(text: 'Thanks.'),
      const SuggestionItemData(text: 'Thank you very much.'),
      const SuggestionItemData(text: 'Great.')
    ]);
  } */

  Future<void> _onSendTap(
    String message,
    ReplyMessage replyMessage,
    MessageType messageType,
  ) async {
    if (isSending) return;
    isSending = true;
    try {
      await saveMessage(
        context,
        widget.changeLang,
        projectIdFinal,
        message,
        DateTime.now().toString(),
        replyMessage.messageId,
        replyMessage.message,
        replyMessage.replyTo,
        replyMessage.replyBy,
        replyMessage.messageType.toString(),
        replyMessage.voiceMessageDuration.toString(),
        [],
        [],
        messageType.toString(),
        '',
        MessageStatus.read.toString(),
        companyIdFInal,
        _chatController.otherUsers,
        usersEmail,
        project['name'],
      );
    } finally {
      isSending = false;
    }
  }

  /* void _onThemeIconTap() {
    setState(() {
      if (isDarkTheme) {
        theme = LightTheme();
        isDarkTheme = false;
      } else {
        theme = DarkTheme();
        isDarkTheme = true;
      }
    });
  } */

  Future<void> loadMoreChats() async {
    if (context.mounted) {
      setState(() {
        page += 1;
      });
    }
    List<Message> oldMessages = [];
    final dynamic msg = await getMoreChats(
      context,
      widget.changeLang,
      projectIdFinal,
      page,
    );
    if (msg.totalPages <= page) {
      if (context.mounted) {
        lastPage = true;
      }
    }
    final List<dynamic> lastMsg = msg.items.reversed.toList();
    if (lastMsg.isNotEmpty) {
      for (var i = 0; i < lastMsg.length; i++) {
        final item = lastMsg[i].toJson();
        if (item['messageType'] == 'MessageType.voice') {
          if (!kIsWeb) {
            File cachedAudio = await DefaultCacheManager().getSingleFile(
              'https://api.timaljob.com/api/files/${item['collectionId']}/${item['id']}/${item['file']}',
              key: item['file'],
            );
            oldMessages.add(
              Message(
                id: item['id'],
                message: cachedAudio.path,
                createdAt: DateTime.parse(item['createdAt']),
                sentBy: item['sentBy'],
                replyMessage: ReplyMessage(
                  messageId: item['replyMessage_messageId'],
                  message: item['replyMessage_message'],
                  replyTo: item['replyMessage_replyTo'],
                  replyBy: item['replyMessage_replyBy'],
                  messageType: item['replyMessage_messageType'] ==
                          'MessageType.text'
                      ? MessageType.text
                      : item['replyMessage_messageType'] == 'MessageType.image'
                          ? MessageType.image
                          : item['replyMessage_messageType'] ==
                                  'MessageType.voice'
                              ? MessageType.voice
                              : item['replyMessage_messageType'] ==
                                      'MessageType.file'
                                  ? MessageType.file
                                  : MessageType.custom,
                  voiceMessageDuration: null,
                ),
                /* reaction: Reaction(
            reactions: e.record?.data['reaction_reactions'],
            reactedUserIds: e.record?.data['reaction_reactedUserIds'],
          ), */
                messageType: item['messageType'] == 'MessageType.text'
                    ? MessageType.text
                    : item['messageType'] == 'MessageType.image'
                        ? MessageType.image
                        : item['messageType'] == 'MessageType.voice'
                            ? MessageType.voice
                            : item['messageType'] == 'MessageType.file'
                                ? MessageType.file
                                : MessageType.custom,
                voiceMessageDuration: null,
                status: item['status'] == 'MessageStatus.read'
                    ? MessageStatus.read
                    : MessageStatus.pending,
              ),
            );
          }
        } else {
          oldMessages.add(
            Message(
              id: item['id'],
              message: item['messageType'] == 'MessageType.text'
                  ? item['message']
                  : 'https://api.timaljob.com/api/files/${item['collectionId']}/${item['id']}/${item['file']}',
              createdAt: DateTime.parse(item['createdAt']),
              sentBy: item['sentBy'],
              replyMessage: ReplyMessage(
                messageId: item['replyMessage_messageId'],
                message: item['replyMessage_message'],
                replyTo: item['replyMessage_replyTo'],
                replyBy: item['replyMessage_replyBy'],
                messageType: item['replyMessage_messageType'] ==
                        'MessageType.text'
                    ? MessageType.text
                    : item['replyMessage_messageType'] == 'MessageType.image'
                        ? MessageType.image
                        : item['replyMessage_messageType'] ==
                                'MessageType.voice'
                            ? MessageType.voice
                            : item['replyMessage_messageType'] ==
                                    'MessageType.file'
                                ? MessageType.file
                                : MessageType.custom,
                voiceMessageDuration: null,
              ),
              /* reaction: Reaction(
            reactions: e.record?.data['reaction_reactions'],
            reactedUserIds: e.record?.data['reaction_reactedUserIds'],
          ), */
              messageType: item['messageType'] == 'MessageType.text'
                  ? MessageType.text
                  : item['messageType'] == 'MessageType.image'
                      ? MessageType.image
                      : item['messageType'] == 'MessageType.voice'
                          ? MessageType.voice
                          : item['messageType'] == 'MessageType.file'
                              ? MessageType.file
                              : MessageType.custom,
              voiceMessageDuration: null,
              status: item['status'] == 'MessageStatus.read'
                  ? MessageStatus.read
                  : MessageStatus.pending,
            ),
          );
        }
      }
    }
    _chatController.loadMoreData(oldMessages);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: loading
          ? const SafeArea(
              child: Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF163564),
                ),
              ),
            )
          : ChatView(
              chatController: _chatController,
              onSendTap: _onSendTap,
              featureActiveConfig: const FeatureActiveConfig(
                lastSeenAgoBuilderVisibility: true,
                receiptsBuilderVisibility: true,
                enableScrollToBottomButton: true,
                enablePagination: true,
                enableReactionPopup: false,
                enableDoubleTapToLike: false,
                enableReplySnackBar: false,
                enableSwipeToReply: true,
                enableSwipeToSeeTime: true,
              ),
              scrollToBottomButtonConfig: ScrollToBottomButtonConfig(
                backgroundColor: theme.textFieldBackgroundColor,
                border: Border.all(
                  color: isDarkTheme ? Colors.transparent : Colors.grey,
                ),
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: theme.themeIconColor,
                  weight: 10,
                  size: 30,
                ),
              ),
              chatViewState: ChatViewState.hasMessages,
              chatViewStateConfig: ChatViewStateConfiguration(
                loadingWidgetConfig: ChatViewStateWidgetConfiguration(
                  loadingIndicatorColor: theme.outgoingChatBubbleColor,
                ),
                onReloadButtonTap: () {},
              ),
              typeIndicatorConfig: TypeIndicatorConfiguration(
                flashingCircleBrightColor: theme.flashingCircleBrightColor,
                flashingCircleDarkColor: theme.flashingCircleDarkColor,
              ),
              appBar: ChatViewAppBar(
                elevation: theme.elevation,
                backGroundColor: theme.appBarColor,
                profilePicture: project['img'] == ''
                    ? "assets/images/newproject.png"
                    : 'https://api.timaljob.com/api/files/${project['collectionId']}/${project['id']}/${project['img']}',
                imageType:
                    project['img'] == '' ? ImageType.asset : ImageType.network,
                backArrowColor: theme.backArrowColor,
                chatTitle: capitalizeFirstLetter(project['name']),
                chatTitleTextStyle: TextStyle(
                  color: theme.appBarTitleTextStyle,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  letterSpacing: 0.25,
                ),
                leading: Container(
                  margin: const EdgeInsets.only(
                    right: 12,
                  ),
                  padding: const EdgeInsets.only(
                    left: 10,
                    right: 10,
                  ),
                  child: InkWell(
                    borderRadius: const BorderRadius.all(
                      Radius.circular(
                        4,
                      ),
                    ),
                    onTap: () {
                      var screenWidth = MediaQuery.of(context).size.width;
                      if (screenWidth > 600 && kIsWeb) {
                        widget.mobileRouter(12);
                      } else {
                        Navigator.pop(context);
                      }
                    },
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.black,
                    ),
                  ),
                ),
                userStatus: capitalizeFirstLetter(project['description']),
                userStatusTextStyle: const TextStyle(
                  color: Colors.grey,
                ),
                onBackPress: () {
                  var screenWidth = MediaQuery.of(context).size.width;
                  if (screenWidth > 600 && kIsWeb) {
                    widget.mobileRouter(12);
                  } else {
                    Navigator.pop(context);
                  }
                },
                /* actions: [
            IconButton(
              onPressed: _onThemeIconTap,
              icon: Icon(
                isDarkTheme
                    ? Icons.brightness_4_outlined
                    : Icons.dark_mode_outlined,
                color: theme.themeIconColor,
              ),
            ),
            IconButton(
              tooltip: 'Toggle TypingIndicator',
              onPressed: _showHideTypingIndicator,
              icon: Icon(
                Icons.keyboard,
                color: theme.themeIconColor,
              ),
            ),
            IconButton(
              tooltip: 'Simulate Message receive',
              onPressed: receiveMessage,
              icon: Icon(
                Icons.supervised_user_circle,
                color: theme.themeIconColor,
              ),
            ),
          ], */
              ),
              chatBackgroundConfig: ChatBackgroundConfiguration(
                messageTimeIconColor: theme.messageTimeIconColor,
                messageTimeTextStyle:
                    TextStyle(color: theme.messageTimeTextColor),
                defaultGroupSeparatorConfig: DefaultGroupSeparatorConfiguration(
                  textStyle: TextStyle(
                    color: theme.chatHeaderColor,
                    fontSize: 17,
                  ),
                ),
                backgroundColor: theme.backgroundColor,
              ),
              sendMessageConfig: SendMessageConfiguration(
                enableCameraImagePicker: kIsWeb ? false : true,
                enableGalleryImagePicker: kIsWeb ? false : true,
                imagePickerIconsConfig: ImagePickerIconsConfiguration(
                  cameraIconColor: theme.cameraIconColor,
                  galleryIconColor: theme.galleryIconColor,
                ),
                replyMessageColor: theme.replyMessageColor,
                defaultSendButtonColor: theme.sendButtonColor,
                replyDialogColor: theme.replyDialogColor,
                replyTitleColor: theme.replyTitleColor,
                textFieldBackgroundColor: theme.textFieldBackgroundColor,
                closeIconColor: theme.closeIconColor,
                textFieldConfig: TextFieldConfiguration(
                  onMessageTyping: (status) {
                    /// Do with status
                    debugPrint(status.toString());
                  },
                  compositionThresholdTime: const Duration(seconds: 1),
                  textStyle: TextStyle(color: theme.textFieldTextColor),
                ),
                micIconColor: theme.replyMicIconColor,
                voiceRecordingConfiguration: VoiceRecordingConfiguration(
                  backgroundColor: theme.waveformBackgroundColor,
                  recorderIconColor: theme.recordIconColor,
                  waveStyle: WaveStyle(
                    showMiddleLine: false,
                    waveColor: theme.waveColor ?? Colors.white,
                    extendWaveform: true,
                  ),
                ),
              ),
              chatBubbleConfig: ChatBubbleConfiguration(
                outgoingChatBubbleConfig: ChatBubble(
                  linkPreviewConfig: LinkPreviewConfiguration(
                    backgroundColor: theme.linkPreviewOutgoingChatColor,
                    bodyStyle: theme.outgoingChatLinkBodyStyle,
                    titleStyle: theme.outgoingChatLinkTitleStyle,
                  ),
                  receiptsWidgetConfig: const ReceiptsWidgetConfig(
                      showReceiptsIn: ShowReceiptsIn.all),
                  color: theme.outgoingChatBubbleColor,
                ),
                inComingChatBubbleConfig: ChatBubble(
                  linkPreviewConfig: LinkPreviewConfiguration(
                    linkStyle: TextStyle(
                      color: theme.inComingChatBubbleTextColor,
                      decoration: TextDecoration.underline,
                    ),
                    backgroundColor: theme.linkPreviewIncomingChatColor,
                    bodyStyle: theme.incomingChatLinkBodyStyle,
                    titleStyle: theme.incomingChatLinkTitleStyle,
                  ),
                  textStyle:
                      TextStyle(color: theme.inComingChatBubbleTextColor),
                  onMessageRead: (message) {
                    /// send your message reciepts to the other client
                    debugPrint('Message Read');
                  },
                  senderNameTextStyle: const TextStyle(
                    color: Colors.black,
                  ),
                  color: theme.inComingChatBubbleColor,
                ),
              ),
              replyPopupConfig: ReplyPopupConfiguration(
                backgroundColor: Colors.transparent,
                buttonTextStyle: const TextStyle(color: Colors.transparent),
                topBorderColor: Colors.transparent,
                replyPopupBuilder: (message, sentByCurrentUser) {
                  return const SizedBox(
                    height: 0,
                    width: 0,
                  );
                },
              ),
              reactionPopupConfig: ReactionPopupConfiguration(
                shadow: BoxShadow(
                  color: isDarkTheme ? Colors.black54 : Colors.grey.shade400,
                  blurRadius: 20,
                ),
                backgroundColor: theme.reactionPopupColor,
              ),
              messageConfig: MessageConfiguration(
                messageReactionConfig: MessageReactionConfiguration(
                  backgroundColor: theme.messageReactionBackGroundColor,
                  borderColor: theme.messageReactionBackGroundColor,
                  reactedUserCountTextStyle:
                      TextStyle(color: theme.inComingChatBubbleTextColor),
                  reactionCountTextStyle:
                      TextStyle(color: theme.inComingChatBubbleTextColor),
                  reactionsBottomSheetConfig: ReactionsBottomSheetConfiguration(
                    backgroundColor: theme.backgroundColor,
                    reactedUserTextStyle: TextStyle(
                      color: theme.inComingChatBubbleTextColor,
                    ),
                    reactionWidgetDecoration: BoxDecoration(
                      color: theme.inComingChatBubbleColor,
                      boxShadow: [
                        BoxShadow(
                          color: isDarkTheme
                              ? Colors.black12
                              : Colors.grey.shade200,
                          offset: const Offset(0, 20),
                          blurRadius: 40,
                        )
                      ],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                imageMessageConfig: ImageMessageConfiguration(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                  shareIconConfig: ShareIconConfiguration(
                    defaultIconBackgroundColor: theme.shareIconBackgroundColor,
                    defaultIconColor: theme.shareIconColor,
                  ),
                ),
              ),
              /* profileCircleConfig: const ProfileCircleConfiguration(
                profileImageUrl:
                    "https://raw.githubusercontent.com/SimformSolutionsPvtLtd/flutter_showcaseview/master/example/assets/simform.png",
              ), */
              repliedMessageConfig: RepliedMessageConfiguration(
                backgroundColor: theme.repliedMessageColor,
                verticalBarColor: theme.verticalBarColor,
                repliedMsgAutoScrollConfig: RepliedMsgAutoScrollConfig(
                  enableHighlightRepliedMsg: true,
                  highlightColor: Colors.blueGrey.shade500,
                  highlightScale: 1.1,
                ),
                textStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.25,
                ),
                replyTitleTextStyle: TextStyle(
                  color: theme.repliedTitleTextColor,
                ),
              ),
              swipeToReplyConfig: SwipeToReplyConfiguration(
                replyIconColor: theme.swipeToReplyIconColor,
              ),
              /* replySuggestionsConfig: ReplySuggestionsConfig(
                itemConfig: SuggestionItemConfig(
                  decoration: BoxDecoration(
                    color: theme.textFieldBackgroundColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: theme.outgoingChatBubbleColor ?? Colors.white,
                    ),
                  ),
                  textStyle: TextStyle(
                    color: isDarkTheme ? Colors.white : Colors.black,
                  ),
                ),
                onTap: (item) => _onSendTap(
                    item.text, const ReplyMessage(), MessageType.text),
              ), */
              isLastPage: lastPage,
              loadMoreData: () => loadMoreChats(),
            ),
    );
  }
}
