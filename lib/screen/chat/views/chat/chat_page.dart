import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/network/rest_api.dart';
import 'package:midesk/service/socket/socket_service.dart';
import 'package:midesk/model/chat/Message.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/util/preference_utils.dart';
import 'message_view.dart';
import 'chat_text_input.dart';
import 'user_list_view.dart';

class ChatPage extends StatefulWidget {
  ChatPage({Key? key, required this.chats}) : super(key: key);
  ChatMessage chats;

  @override
  _ChatPageScreen createState() => _ChatPageScreen();
}

class _ChatPageScreen extends State<ChatPage> {
  late ScrollController _scrollController;

  int page = 1;
  final int limit = 20;
  // ignore: unused_field
  final bool _hasNextPage = true;
  // ignore: unused_field
  bool _isFirstLoadRunning = false;
  // ignore: unused_field
  bool _isLoadMoreRunning = false;
  List chats = <Message>[];

  @override
  void initState() {
    super.initState();
    _firstLoad();
    _scrollController = ScrollController()..addListener(_loadMore);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_loadMore);
  }

  // ignore: unused_element
  void _firstLoad() async {
    setState(() {
      _isFirstLoadRunning = true;
    });
    try {
      // var response = await _fetchingMessage(page, limit);
      // setState(() {
      //   chats = response!;
      // });
    } catch (err) {
      print('Something went wrong');
      print(err);
    }

    setState(() {
      _isFirstLoadRunning = false;
    });
  }

  void _loadMore() async {
    if (_hasNextPage == true &&
        _isFirstLoadRunning == false &&
        _isLoadMoreRunning == false &&
        _scrollController.position.extentAfter < 300) {
      setState(() {
        _isLoadMoreRunning = true;
      });
      page += 1;
      try {
        Map<String, dynamic>? userMap =
            jsonDecode(PreferenceUtils.getString("profile")!);
        var user = User.fromJson(userMap!);
        String token = user.access_token!;
        final _apiDioHttpProvider = DioHttpProvider();
        var url =
            'https://api-dev2021.midesk.vn/api/v3/chat/chatdetail/233730453843933/5344788392249307_233730453843933?';
        Map<String, dynamic>? params = {
          "page": '$page',
          "limit": '$limit',
          "search": "",
          "orderby": "id:DESC",
          "field":
              "table_users.id,social_message.id,social_message.groupid,social_message.channel,social_message.datecreate,social_message.type,social_message.chat_id,social_message.message,social_message.reply,social_message.name,social_message.item,social_message.status"
        };
        print(params);
        var response =
            await _apiDioHttpProvider.dioGetRequest(url, token, params: params);
        print("======================= Response ============================");
        print(response['data']['data']);
      } catch (err) {
        print('Something went wrong!');
      }

      setState(() {
        _isLoadMoreRunning = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ///scrolls to the bottom of page
    void _scrollDown() {
      try {
        Future.delayed(
            const Duration(milliseconds: 300),
            () => _scrollController
                .jumpTo(_scrollController.position.maxScrollExtent));
      } on Exception catch (_) {}
    }

    return Scaffold(
      appBar: buildAppBar(context),
      body: _isFirstLoadRunning
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : GestureDetector(
              onTap: () {
                FocusScope.of(context).requestFocus(FocusNode());
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: StreamBuilder(
                        stream: SocketService.getResponse,
                        builder: (BuildContext context,
                            AsyncSnapshot<Message> snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.none) {
                            return const Center(
                                child: CircularProgressIndicator());
                          }
                          if (snapshot.hasData && snapshot.data != null) {
                            chats.add(snapshot.data!);
                          }
                          _scrollDown();
                          return Material(
                            color: const Color.fromARGB(66, 236, 236, 236),
                            child: ListView.builder(
                              controller: _scrollController,
                              itemCount: chats.length,
                              itemBuilder: (BuildContext context, int index) =>
                                  MessageView(chat: chats[index]),
                            ),
                          );
                        },
                      ),
                    ),
                    if (_isLoadMoreRunning == true)
                      const Padding(
                        padding: EdgeInsets.only(top: 10, bottom: 40),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),

                    // When nothing else to load
                    if (_hasNextPage == false)
                      Container(
                        padding: const EdgeInsets.only(top: 30, bottom: 40),
                        color: Colors.amber,
                        child: const Center(
                          child: Text('You have fetched all of the content'),
                        ),
                      ),
                    const SizedBox(height: 6),
                    ChatTextInput(chats: widget.chats),
                  ],
                ),
              ),
            ),
    );
  }

  AppBar buildAppBar(BuildContext context) {
    final f = DateFormat('hh:mm a');
    return AppBar(
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          const BackButton(),
          const CircleAvatar(
            backgroundImage: AssetImage("assets/images/user_2.png"),
          ),
          const SizedBox(width: kDefaultPadding * 0.75),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.chats.name!,
                style: const TextStyle(fontSize: 16),
              ),
            ],
          )
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.local_phone),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.videocam),
          onPressed: () {},
        ),
        const SizedBox(width: kDefaultPadding / 2),
      ],
    );
  }
}

Future<List<Message>>? _fetchingMessage(int? page, int? limit) async {
  Map<String, dynamic>? userMap =
      jsonDecode(PreferenceUtils.getString("profile")!);
  var user = User.fromJson(userMap!);
  String token = user.access_token!;
  final _apiDioHttpProvider = DioHttpProvider();
  var url =
      'https://api-dev2021.midesk.vn/api/v3/chat/chatdetail/233730453843933/5344788392249307_233730453843933?';
  Map<String, dynamic>? params = {
    "page": '$page',
    "limit": '$limit',
    "search": "",
    "orderby": "id:DESC",
    "field":
        "table_users.id,social_message.id,social_message.groupid,social_message.channel,social_message.datecreate,social_message.type,social_message.chat_id,social_message.message,social_message.reply,social_message.name,social_message.item,social_message.status"
  };
  var response =
      await _apiDioHttpProvider.dioGetRequest(url, token, params: params);
  print(response['data']['data']);
  return (response['data']['data'] as List<dynamic>)
      .map((e) => Message.fromRawJson(e))
      .toList();
}
