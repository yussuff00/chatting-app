import 'package:audioplayers/audioplayers.dart';
import 'package:chatting/components/customized_field.dart';
import 'package:chatting/components/customized_loading.dart';
import 'package:chatting/components/my_snackbar.dart';
import 'package:chatting/components/question_dialog.dart';
import 'package:chatting/core/services/chat_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';
import 'package:lottie/lottie.dart';

class ChatPage extends StatefulWidget {
  final String username;
  final String id;
  const ChatPage({super.key, required this.username, required this.id});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _chatController = TextEditingController();
  final ChatServices _chatServices = ChatServices();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ScrollController _scrollController = ScrollController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool showDate = false;
  bool isLoading = false;

  String? _lastPlayedMessageId;
  bool _initialLoadDone = false;

  void _handleNewMessage(DocumentSnapshot lastDoc) {
    if (!_initialLoadDone) return;

    if (_lastPlayedMessageId != lastDoc.id) {
      _lastPlayedMessageId = lastDoc.id;
      bool isMe = lastDoc['senderID'] == _auth.currentUser!.uid;
      _playSound(isMe);
    }
  }

  Future<void> _playSound(bool isMe) async {
    await _audioPlayer.play(
      AssetSource('sounds/${isMe ? 'sent' : 'receive'}.mp3'),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _chatController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.username),
          actions: [
            PopupMenuButton<String>(
              color: Theme.of(context).colorScheme.primary,
              onSelected: (value) async {
                if (value == 'clear') {
                  QuestionDialog.show(
                    context: context,
                    title: 'Are you sure?',
                    message:
                        'are you sure you want to clear ${widget.username} Chat',
                    onYes: () async {
                      setState(() => isLoading = true);
                      await _chatServices.clearChat(
                        _auth.currentUser!.uid,
                        widget.id,
                      );
                      setState(() => isLoading = false);
                      MySnackBar.show(context, 'Chat cleared successfully');
                    },
                  );
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  value: 'clear',
                  child: Text(
                    'Clear chat',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.tertiary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        body: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 10,
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: _chatServices.getMessages(
                          _auth.currentUser!.uid,
                          widget.id,
                        ),
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return const Center(
                              child: Text('Error loading messages'),
                            );
                          }
                          if (!_initialLoadDone &&
                              snapshot.connectionState ==
                                  ConnectionState.waiting) {
                            return Center(
                              child: LiquidGlassLayer(
                                child: LiquidGlass(
                                  shape: LiquidRoundedSuperellipse(
                                    borderRadius: 10,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Lottie.asset(
                                      "assets/animations/loader.json",
                                      width: 50,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }

                          if (!_initialLoadDone) {
                            _initialLoadDone = true;
                          }

                          final docs = snapshot.data?.docs ?? [];

                          if (docs.isEmpty) {
                            return Center(
                              child: Text(
                                'Say Hi! 👋',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.tertiary,
                                ),
                              ),
                            );
                          }

                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (!_initialLoadDone) {
                              if (docs.isNotEmpty) {
                                _lastPlayedMessageId = docs.first.id;
                              }
                              _initialLoadDone = true;
                            } else {
                              _handleNewMessage(docs.first);
                            }
                          });

                          return ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.only(bottom: 10),
                            reverse: true,
                            itemCount: docs.length,
                            itemBuilder: (context, index) {
                              final doc = docs[index];
                              final data = doc.data() as Map<String, dynamic>;
                              final messageID = doc.id;
                              bool isMe =
                                  data['senderID'] == _auth.currentUser!.uid;
                              return Column(
                                children: [
                                  _buildMessageBubble(data, isMe, messageID),
                                ],
                              );
                            },
                          );
                        },
                      ),
                    ),
                    _buildMessageInput(),
                  ],
                ),
              ),
              isLoading ? CustomizedLoading() : SizedBox(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(
    Map<String, dynamic> data,
    bool isMe,
    String messageID,
  ) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: () {
          showMessageOptionsDialog(
            context,
            messageID,
            data['message'],
            _auth.currentUser!.uid,
            widget.id,
          );
        },
        onTap: () async {
          showDate = !showDate;
          await _chatServices.updateShowDate(
            _auth.currentUser!.uid,
            widget.id,
            messageID,
            showDate,
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          margin: const EdgeInsets.symmetric(vertical: 4),
          constraints: BoxConstraints(maxWidth: 250),
          decoration: BoxDecoration(
            color: isMe
                ? const Color(0xff3E9341)
                : Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${data['message']}        ',
                style: TextStyle(
                  color: isMe
                      ? Colors.white
                      : Theme.of(context).colorScheme.tertiary,
                ),
              ),
              Text(
                textAlign: TextAlign.end,
                DateFormat(
                  'HH:mm',
                ).format((data['timestamp'] as Timestamp).toDate()).toString(),
                style: TextStyle(
                  fontSize: 9,
                  color: Theme.of(context).colorScheme.tertiary.withAlpha(200),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Row(
        children: [
          Expanded(
            child: CustomizedField(
              hint: "Enter a message..",
              controller: _chatController,
              textInputType: TextInputType.text,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 60,
            child: MaterialButton(
              elevation: 0,
              padding: EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
              color: Theme.of(context).colorScheme.primary,
              onPressed: _sendMessage,
              child: Icon(
                Icons.send,
                color: Theme.of(context).colorScheme.tertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _sendMessage() async {
    if (_chatController.text.trim().isNotEmpty) {
      final msg = _chatController.text;
      _chatController.clear();
      await _chatServices.sendMessage(widget.id, msg);
    }
  }

  void showMessageOptionsDialog(
    BuildContext context,
    String messageID,
    String messageText,
    String senderID,
    String receiverID,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: messageText));
                Navigator.of(ctx).pop();
                MySnackBar.show(context, 'Copied to clipboard');
              },
              child: Text(
                'Copy',
                style: TextStyle(color: Theme.of(context).colorScheme.tertiary),
              ),
            ),
            Divider(height: 1, color: Theme.of(context).colorScheme.primary),
            TextButton(
              onPressed: () async {
                QuestionDialog.show(
                  context: context,
                  title: 'Are you sure?',
                  message: 'Are you sure you want to delete this message?',
                  onYes: () {
                    _chatServices.deleteMessage(
                      senderID,
                      receiverID,
                      messageID,
                    );
                    Navigator.of(ctx).pop();
                    MySnackBar.show(context, 'Message Deleted');
                  },
                );
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }
}
