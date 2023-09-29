import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/accessories/size/scale_size.dart' as sizer;
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/model/chat/ChatMessage.dart';
import 'package:midesk/theme/image.dart';
import 'package:midesk/utils/date_common.dart';

class ChatCard extends StatelessWidget {
  const ChatCard({Key? key, required this.chats, required this.press})
      : super(key: key);

  final ChatMessage chats;
  final VoidCallback press;
  @override
  Widget build(BuildContext context) {
    sizer.SizeExtension().init(context);
    // final f = DateFormat('hh:mm a');
    var url = chats.avatar;
    // var isSeen = chats.seen ? Colors.white : kF4F4F4;
    return InkWell(
      onTap: press,
      child: Container(
        decoration: const BoxDecoration(color: Colors.white),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
        child: Column(
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      child: PreviewCardImage(
                          url: url,
                          errorImage:
                              const AssetImage('assets/images/userunknow.png')),
                    ),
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
                              child: Padding(
                                  padding: const EdgeInsets.all(2.0),
                                  child: _icons(chats.channel)))),
                    )
                  ],
                ),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        chats.seen
                            ? Text(
                                chats.name,
                                style: TextStyle(
                                    fontSize: SizeExtension.textSize(12.0),
                                    fontWeight: FontWeight.w400),
                              )
                            : Text(
                                chats.name,
                                style: TextStyle(
                                    fontSize: SizeExtension.textSize(12.0),
                                    fontWeight: FontWeight.bold),
                              ),
                        const SizedBox(height: 5),
                        Opacity(
                          opacity: 0.64,
                          child: chats.seen
                              ? Text(
                                  chats.message,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: SizeExtension.textSize(11.0),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                )
                              : Text(chats.message,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: SizeExtension.textSize(11.0),
                                      fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(
                          height: 0,
                        ),
                        // chats.tag.isEmpty
                        //     ? (const SizedBox(
                        //         height: 5,
                        //       ))
                        //     : (SizedBox(
                        //         height: SizeExtension.sizeBox(35.0),
                        //         child: ListView(
                        //             scrollDirection: Axis.horizontal,
                        //             children: chats.tag.map((tag) {
                        //               return Padding(
                        //                 padding: const EdgeInsets.all(5.0),
                        //                 child: Container(
                        //                     color: Colors.orangeAccent,
                        //                     height: SizeExtension.sizeBox(3),
                        //                     alignment: Alignment.center,
                        //                     child: Padding(
                        //                       padding:
                        //                           const EdgeInsets.all(5.0),
                        //                       child: Text(
                        //                         tag,
                        //                         style: TextStyle(
                        //                             color: Colors.white,
                        //                             fontSize:
                        //                                 SizeExtension.textSize(
                        //                                     10.0)),
                        //                       ),
                        //                     )),
                        //               );
                        //             }).toList()),
                        //       ))
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Column(
                    children: <Widget>[
                      Align(
                        alignment: Alignment.centerRight,
                        // ignore: avoid_unnecessary_containers
                        child: Container(
                          child: Opacity(
                            opacity: 1,
                            child: chats.seen
                                ? Text(
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 12.0,
                                        color: Colors.grey),
                                    DateCommon.getVerboseDateTimeRepresentation(
                                        chats.datecreate))
                                : Text(
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12.0,
                                    ),
                                    DateCommon.getVerboseDateTimeRepresentation(
                                        chats.datecreate)),
                          ),
                        ),
                      ),
                      // Align(
                      //   alignment: Alignment.centerRight,
                      //   // ignore: avoid_unnecessary_containers
                      //   child: Container(
                      //     padding: const EdgeInsets.symmetric(vertical: 10.0),
                      //     child: Opacity(
                      //       opacity: 0.64,
                      //       child: _iconsInbox(chats.type),
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ],
            ),
            Row(
              children: [
                const Expanded(
                  child: SizedBox(),
                ),
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height * 0.025,
                    child: chats.tag.isNotEmpty
                        ? ListView(
                            physics: const BouncingScrollPhysics(),
                            shrinkWrap: true,
                            scrollDirection: Axis.horizontal,
                            children: chats.tag.map((e) {
                              return Container(
                                alignment: Alignment.center,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 4.0, vertical: 2.0),
                                decoration: BoxDecoration(
                                    color: e.color.HextoColor(),
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(4.0))),
                                margin: const EdgeInsets.only(right: 2.0),
                                child: FittedBox(
                                  fit: BoxFit.contain,
                                  child: Text(
                                    e.name,
                                    style: const TextStyle(
                                        fontSize: 12.0, color: kWhiteColor),
                                  ),
                                ),
                              );
                            }).toList())
                        : null,
                  ),
                ),
                SizedBox(width: 10.0),
                Expanded(
                  flex: 2,
                  child: Align(
                    alignment: Alignment.centerRight,
                    // ignore: avoid_unnecessary_containers
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 5.0),
                      child: Opacity(
                        opacity: 0.64,
                        child: RichText(
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          text: TextSpan(
                            style: DefaultTextStyle.of(context).style,
                            children: <TextSpan>[
                              const TextSpan(
                                  text: 'Assigee to: ',
                                  style: TextStyle(fontSize: 11.0)),
                              chats.seen
                                  ? TextSpan(
                                      text: chats.assign_name,
                                      style: const TextStyle(
                                          overflow: TextOverflow.ellipsis,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 12.0))
                                  : TextSpan(
                                      text: chats.assign_name,
                                      style: const TextStyle(
                                          overflow: TextOverflow.ellipsis,
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12.0),
                                    ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                const Expanded(flex: 1, child: SizedBox()),
                Expanded(flex: 5, child: Divider(color: Colors.grey[400])),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _icons(String? channel) {
    if (channel == "facebook") {
      return const Icon(
        Icons.facebook,
        color: Color.fromARGB(255, 4, 73, 129),
        size: 18.0,
      );
    } else if (channel == "zalo") {
      return Image.asset(iconZalo);
    } else if (channel == "chat") {
      return SvgPicture.asset('assets/icon/livechat.svg');
    } else if (channel == "youtube") {
      return SvgPicture.asset('assets/icon/youtube.svg');
    } else {
      return const Icon(
        Icons.forum,
        color: Color.fromARGB(255, 9, 128, 39),
        size: 18.0,
      );
    }
  }

  // Widget _iconsInbox(String? type) {
  //   if (type == "inbox") {
  //     return const Icon(
  //       Icons.inbox,
  //       color: Color.fromARGB(255, 196, 196, 196),
  //       size: 18.0,
  //     );
  //   } else if (type == "comment") {
  //     return const Icon(
  //       Icons.comment,
  //       color: Color.fromARGB(255, 196, 196, 196),
  //       size: 18.0,
  //     );
  //   } else {
  //     return const SizedBox();
  //   }
  // }
}

// ignore: must_be_immutable
class NetworkImageHandlerViewer extends StatefulWidget {
  final String imageURL;
  bool errorFoundInImageLoad = false;
  NetworkImageHandlerViewer({Key? key, required this.imageURL})
      : super(key: key);

  @override
  _NetworkImageHandlerViewerState createState() =>
      _NetworkImageHandlerViewerState();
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
          ),
        ),
      ),
      placeholder: (context, url) => const CircularProgressIndicator(),
      errorWidget: (context, url, error) => Container(
        height: 50.0,
        width: 50.0,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          color: Colors.white,
          image: DecorationImage(
            image:
                errorImage ?? const AssetImage('assets/images/userunknow.png'),
            fit: BoxFit.fill,
          ),
        ),
      ),
    );
  }
}

class _NetworkImageHandlerViewerState extends State<NetworkImageHandlerViewer> {
  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4.0),
          constraints: BoxConstraints(
            maxWidth: size.width * 0.5,
            minWidth: size.width * 0.01,
          ),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
          child: (widget.errorFoundInImageLoad)
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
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
                    const Text(
                      "Tap Refresh Icon To Reload!!!",
                    ),
                  ],
                )
              : Image.network(
                  widget.imageURL,
                  fit: BoxFit.fill,
                  loadingBuilder: (context, child, loadingProgress) =>
                      (loadingProgress == null)
                          ? child
                          : const Center(
                              child: CircularProgressIndicator(),
                            ),
                  errorBuilder: (context, error, stackTrace) {
                    Future.delayed(
                      const Duration(milliseconds: 0),
                      () {
                        if (mounted) {
                          setState(() {
                            widget.errorFoundInImageLoad = true;
                          });
                        }
                      },
                    );
                    return const Text('Your error widget...');
                  },
                ),
        ),
        const SizedBox(height: 25),
      ],
    );
  }
}
