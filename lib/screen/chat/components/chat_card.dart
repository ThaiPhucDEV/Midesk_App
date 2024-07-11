import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/utils/accessories/size/scale_size.dart' as sizer;
import 'package:midesk/utils/accessories/style/HexColor.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/theme/image.dart';
import '../../../../../utils/datemonth_language.dart';
import '../../../utils/funtion_common.dart';

class ChatCard extends StatelessWidget {
  ChatCard({
    Key? key,
    required this.chats,
    required this.avatar,
    required this.press,
    this.typeChat = '',
  }) : super(key: key);

  final ChatMessage chats;
  final VoidCallback press;
  String? typeChat;
  String avatar;

  @override
  Widget build(BuildContext context) {
    // displayMinHours();
    TranslateTime.displayMinHours(chats.datecreate);
    sizer.SizeExtension().init(context);
    // final f = DateFormat('hh:mm a');
    var url = chats.avatar;
    bool isPageReply = chats.reply == 1;

    return GestureDetector(
        onTap: press,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
              decoration: const BoxDecoration(color: Colors.white),
              padding: const EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 10.0),
              child: Column(children: <Widget>[
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Stack(children: [
                    SizedBox(
                        width: 45.0,
                        height: 45.0,
                        child: PreviewCardImage(url: url, errorImage: const AssetImage('assets/images/userunknow.png'))),
                    Positioned(
                        right: 0,
                        bottom: 0,
                        child: SizedBox(
                            height: 20.0,
                            width: 20.0,
                            child: Container(
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: Padding(padding: const EdgeInsets.all(2.0), child: _icons(chats.channel)))))
                  ]),
                  Expanded(
                      flex: 3,
                      child: Padding(
                          padding: const EdgeInsets.only(left: 20.0),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            chats.seen
                                ? Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(chats.name,
                                          style: const TextStyle(fontWeight: FontWeight.normal), //fontWeight: FontWeight.w400
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis //fontFamily: 'Inter-Light',
                                          ),
                                      if (kDebugMode)
                                        Text(
                                          chats.id_key,
                                          style: TextStyle(color: Colors.blue, fontSize: 10),
                                        )
                                    ],
                                  )
                                : Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(chats.name,
                                          maxLines: 1, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                      if (kDebugMode)
                                        Text(
                                          chats.id_key,
                                          style: TextStyle(color: Colors.blue, fontSize: 10),
                                        )
                                    ],
                                  ),
                            const SizedBox(height: 4.0),
                            Row(children: [
                              Flexible(
                                child: Text(chats.message == "" ? translation(context).sendAMessage : chats.message,
                                    maxLines: 1,
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: chats.seen ? null : FontWeight.w500,
                                        color: chats.seen ? kGreyText : null),
                                    overflow: TextOverflow.ellipsis),
                              ),
                              // isPageReply   ////   if (isPageReply == 1) const SizedBox(width: 15.0, child: Icon(Icons.reply, size: 16.0, color: Colors.green))
                            ])
                          ]))),
                  // Padding(
                  //     padding: const EdgeInsets.only(top: 12.0),
                  //     child: Container(
                  //         width: 20,
                  //         height: 20,
                  //         decoration: const BoxDecoration(
                  //             color: Colors.redAccent,
                  //             borderRadius:
                  //                 BorderRadius.all(Radius.circular(12.0))),
                  //         child: const Align(
                  //             child: Text('New', //chats.countNew.toString()
                  //                 style: TextStyle(
                  //                     color: kWhiteColor, fontSize: 8))))),
                  Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
                    Align(
                        alignment: Alignment.centerRight,
                        // ignore: avoid_unnecessary_containers
                        child: Container(
                            child: Opacity(
                                opacity: 1,
                                child: chats.seen
                                    ? Text(
                                        '${TranslateTime.numberMinHours} ${DateMonthLanguage.getTitle(TranslateTime.displayMinHours(chats.datecreate))}',
                                        style: const TextStyle(fontWeight: FontWeight.w400, fontSize: 11.0, color: Colors.grey),
                                      )
                                    // getDateMonthLanguage.getTitle(data))
                                    : Text(
                                        '${TranslateTime.numberMinHours} ${DateMonthLanguage.getTitle(TranslateTime.displayMinHours(chats.datecreate))}',
                                        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12.0),
                                      )))),
                    // if (chats.countNew != 0)
                    Padding(
                        padding: const EdgeInsets.only(top: 12.0),
                        child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                          if (isPageReply) const SizedBox(width: 15.0, child: Icon(Icons.reply, size: 16.0, color: Colors.green)),
                          if (!chats.seen)
                            Container(
                                width: 20,
                                height: 15,
                                decoration: FunctionCommon.boxDecoration(color: Colors.redAccent),
                                child: const Align(
                                    child: Text('N', // chats.countNew// .toString(), //chats.countNew.toString()
                                        style: TextStyle(color: kWhiteColor, fontSize: 8.0))))
                        ]))
                  ]))
                ]),
                Row(children: [
                  if (chats.tags.isNotEmpty)
                    Expanded(
                        child: Padding(
                      padding: const EdgeInsets.only(left: 66.0),
                      child: SizedBox(
                          // height: MediaQuery.of(context).size.height * 0.016,
                          height: 13.0,
                          child: ListView(
                              padding: EdgeInsets.zero,
                              physics: const BouncingScrollPhysics(),
                              shrinkWrap: true,
                              scrollDirection: Axis.horizontal,
                              children: chats.tags.map((e) {
                                return Container(
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
                                    decoration: BoxDecoration(
                                        color: e.color.HexToColor(), borderRadius: const BorderRadius.all(Radius.circular(4.0))),
                                    margin: const EdgeInsets.only(right: 2.0),
                                    child: FittedBox(
                                        fit: BoxFit.contain,
                                        child: Text(e.name, style: const TextStyle(fontSize: 12.0, color: kWhiteColor))));
                              }).toList())),
                    )),
                ]),
                Row(
                  children: [
                    const SizedBox(width: 65.0),
                    Align(
                        alignment: Alignment.centerRight,
                        // ignore: avoid_unnecessary_containers
                        child: Container(
                            padding: EdgeInsets.only(top: chats.tags.isNotEmpty ? 5.0 : 0.0),
                            child: Opacity(
                                opacity: 0.64,
                                child: RichText(
                                    textAlign: TextAlign.right,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    text: TextSpan(style: DefaultTextStyle.of(context).style, children: <TextSpan>[
                                      if (chats.assign_name != '')
                                        TextSpan(
                                            text: '${translation(context).assignTo}: ', style: const TextStyle(fontSize: 11.0)),
                                      chats.seen
                                          ? TextSpan(
                                              text: chats.assign_name,
                                              style: const TextStyle(
                                                  overflow: TextOverflow.ellipsis, fontWeight: FontWeight.w500, fontSize: 10.0))
                                          : TextSpan(
                                              text: chats.assign_name,
                                              style: const TextStyle(
                                                  overflow: TextOverflow.ellipsis,
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 10.0))
                                    ])))))
                  ],
                )
              ])),
          Row(children: [
            const Expanded(child: SizedBox()),
            Expanded(
                flex: 4,
                child: Divider(
                  color: Colors.grey[250],
                  indent: 8.0,
                  endIndent: 20.0,
                )) //[300]
          ])
        ]));
  }

  Widget _icons(String? channel) {
    if (channel == "facebook") {
      return const Icon(Icons.facebook, color: Color.fromARGB(255, 4, 73, 129), size: 18.0);
    } else if (channel == "zalo") {
      return Image.asset(iconZalo);
    } else if (channel == "chat") {
      return SvgPicture.asset('assets/icon/livechat.svg');
    } else if (channel == "youtube") {
      return SvgPicture.asset('assets/icon/youtube.svg');
    } else {
      return const Icon(Icons.forum, color: Color.fromARGB(255, 9, 128, 39), size: 18.0);
    }
  }
}

// ignore: must_be_immutable
class NetworkImageHandlerViewer extends StatefulWidget {
  final String imageURL;
  bool errorFoundInImageLoad = false;
  NetworkImageHandlerViewer({Key? key, required this.imageURL}) : super(key: key);

  @override
  _NetworkImageHandlerViewerState createState() => _NetworkImageHandlerViewerState();
}

class PreviewCardImage extends StatelessWidget {
  final String url;
  AssetImage? errorImage;
  PreviewCardImage({
    Key? key,
    required this.url,
    this.errorImage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
        imageUrl: url,
        imageBuilder: (context, imageProvider) => Container(
            height: 50.0,
            width: 50.0,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                color: Colors.white,
                image: DecorationImage(
                  image: imageProvider,
                  fit: BoxFit.fill,
                ))),
        placeholder: (context, url) => const CircularProgressIndicator(),
        errorWidget: (context, url, error) => Container(
            height: 50.0,
            width: 50.0,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                color: Colors.white,
                image:
                    DecorationImage(image: errorImage ?? const AssetImage('assets/images/userunknow.png'), fit: BoxFit.fill))));
  }
}

class _NetworkImageHandlerViewerState extends State<NetworkImageHandlerViewer> {
  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;

    return Column(children: [
      Container(
          padding: const EdgeInsets.all(4.0),
          constraints: BoxConstraints(
            maxWidth: size.width * 0.5,
            minWidth: size.width * 0.01,
          ),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
          child: (widget.errorFoundInImageLoad)
              ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Text(
                    "Unable To Fetch Image",
                  ),
                  IconButton(
                    iconSize: 40,
                    onPressed: () {
                      setState(() {
                        if (mounted) {
                          print("reloading image again");
                          setState(() {
                            widget.errorFoundInImageLoad = false;
                          });
                        }
                      });
                    },
                    icon: const Icon(Icons.refresh),
                  ),
                  const Text("Tap Refresh Icon To Reload!!!")
                ])
              : Image.network(widget.imageURL,
                  fit: BoxFit.fill,
                  loadingBuilder: (context, child, loadingProgress) => (loadingProgress == null)
                      ? child
                      : const Center(
                          child: CircularProgressIndicator(),
                        ),
                  errorBuilder: (context, error, stackTrace) {
                    Future.delayed(const Duration(milliseconds: 0), () {
                      if (mounted) {
                        setState(() {
                          widget.errorFoundInImageLoad = true;
                        });
                      }
                    });
                    return const Text('Your error widget...');
                  })),
      const SizedBox(height: 25),
    ]);
  }
}
