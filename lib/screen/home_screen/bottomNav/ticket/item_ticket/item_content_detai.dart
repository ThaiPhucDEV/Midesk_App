import 'dart:async';
import 'dart:io';
import 'package:html/parser.dart' as htmlparser;
import 'package:html/dom.dart' as dom;
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:midesk/appdata/HexColor.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:webview_flutter/webview_flutter.dart';

class ItemContentDetail extends StatefulWidget {
  ItemContentDetail({Key? key, required this.ticket}) : super(key: key);
  Ticket ticket;
  @override
  State<ItemContentDetail> createState() => _ItemContentDetailState();
}

/// sanitize or query document here

class _ItemContentDetailState extends State<ItemContentDetail> {
  late List<XFile> _image = [];
  List<XFile>? imageFileList = [];

  final ImagePicker imagePicker = ImagePicker();

  getImageFromGallery(BuildContext context) async {
    final List<XFile>? selectedImages = await imagePicker.pickMultiImage();
    if (selectedImages!.isNotEmpty) {
      imageFileList!.addAll(selectedImages);
    }
    print("Image List Length:" + imageFileList!.length.toString());
    setState(() {
      _image = imageFileList!;
    });
  }

  @override
  void initState() {
    super.initState();

    if (Platform.isAndroid) WebView.platform = AndroidWebView();

    // _image = widget.ticket.list!;
    // // _files = widget.itemTicket.files!;
    // imageFileList = widget.ticket.list!;
  }

  convertHtmlToString(dynamic value) {
    var unescape = HtmlUnescape();
    var text = unescape.convert(value);
    return text;
  }

  dynamic link;

  String link2 =
      '/data/user/0/com.example.midesk/cache/image_picker65738497834519593.jpg';
  var txt =
      '''<span style="font-size:16px"><span style="color:#27ae60"><strong>SliverGridDelegateWithMaxCrossAxisExtent:</strong></span><br>
&nbsp;<br>
&nbsp;This will allow the grid item to set the max dimension.<br>
&nbsp;EX:<br>
&nbsp; </span>''';

  String formatTime(DateTime? time) {
    if (time != null) {
      String dateString = DateFormat('dd/MM/yyyy').format(time);
      return dateString;
    }
    return 'n/a';
  }

  String formatTimeShort(DateTime? time) {
    if (time != null) {
      String dateString = DateFormat.Hm().format(time);
      return dateString;
    }
    return 'n/a';
  }

  ScrollController _controller = ScrollController();
  //late WebViewController _controllerwebview;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      controller: _controller,
      itemCount: 1,
      itemBuilder: (context, index) => SingleChildScrollView(
        child: Container(
          //  padding: const EdgeInsets.only(top: 15.0),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(10.0, 0.0, 10.0, 10.0),
                child: _buildMessageAssignee(context),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(10.0, 20.0, 10.0, 10.0),
                child: _buildMessageContact(context),
              )
            ],
          ),
        ),
      ),
    );
  }

  _buildMessageAssignee(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
          border: Border.all(
            width: 0.2,
            color: ColorHex.borderMessage.ConvertHextoColor(),
          ),
          color: ColorHex.backgroundNote.ConvertHextoColor(),
          borderRadius: BorderRadius.all(Radius.circular(17.0))),
      child: Column(
        children: [
          Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundImage:
                        AssetImage('${widget.ticket.requester_type}'),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 13.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: MediaQuery.of(context).size.width * 0.5,
                          padding: const EdgeInsets.only(bottom: 5.0),
                          child: Text('${widget.ticket.createby} ',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: ColorHex.name.ConvertHextoColor(),
                                fontSize: 16.0,
                              )),
                        ),
                        Text(
                            '${formatTime(DateTime.now()) + '-' + formatTimeShort(DateTime.now())}',
                            style: TextStyle(
                              fontSize: 13.0,
                              color: '#9E9E9E'.ConvertHextoColor(),
                            ))
                      ],
                    ),
                  )
                ],
              ),
              Container(
                padding: const EdgeInsets.only(top: 10.0),
                child: widget.ticket.channel == null
                    ? Container()
                    : buildDetailHTML(context, widget.ticket.channel),
              ),
            ],
          ),
        ],
      ),
    );
  }

  _buildMessageContact(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
          border: Border.all(
            width: 0.3,
            color: ColorHex.borderMessage.ConvertHextoColor(),
          ),
          borderRadius: BorderRadius.all(Radius.circular(17.0))),
      child: Column(
        children: [
          Container(
            child: Row(children: [
              CircleAvatar(
                backgroundImage: AssetImage(widget.ticket.status.toString()),
              ),
              Container(
                width: MediaQuery.of(context).size.width * 0.5,
                padding: const EdgeInsets.only(left: 13.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5.0),
                      child: Text('Trương Chấn Danh',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: '#69BC86'.ConvertHextoColor(),
                            fontSize: 16.0,
                          )),
                    ),
                    Text(
                        '${formatTime(DateTime.now()) + '-' + formatTimeShort(DateTime.now())}',
                        style: TextStyle(
                          fontSize: 13.0,
                          color: '#9E9E9E'.ConvertHextoColor(),
                        ))
                  ],
                ),
              )
            ]),
          ),
          Container(
              padding: const EdgeInsets.only(top: 10.0),
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  widget.ticket.channel == null
                      ? Container()
                      : Column(
                          children: [
                            buildDetailHTML(context, txt),
                            Row(
                              children: [
                                buildItemImage(
                                    context, link2, 'assets/images/a.png'),
                                buildItemImage(
                                    context, link2, 'assets/images/kh1.png'),
                                // Image.file(
                                //   File(_image[0].path.toString()),
                                //   width:
                                //       MediaQuery.of(context).size.width * 0.2,
                                //   height:
                                //       MediaQuery.of(context).size.height * 0.15,
                                // ),
                              ],
                            )
                          ],
                        )
                ],
              )),
        ],
      ),
    );
  }

//  Widget html = Html(
//   document: document ,
// );
  Widget buildDetailHTML(BuildContext context, String? value) {
    return Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Column(
          children: [
            Html(
              data: convertHtmlToString(value!),
            ),
          ],
        )
        //Text('Detail HTML'),
        );
  }

  buildItemImage(BuildContext context, dynamic url, dynamic image) {
    return Container(
      padding: EdgeInsets.all(5.0),
      alignment: Alignment.centerLeft,
      child: Column(
        children: [
          SizedBox(
              child:
                  //  Image.file(
                  //     File(_image[0].path.toString()),
                  //     width: MediaQuery.of(context).size.width * 0.2,
                  //     height: MediaQuery.of(context).size.height * 0.15,
                  //   ),
                  Image.asset(
            image,
            width: MediaQuery.of(context).size.width * 0.2,
            height: MediaQuery.of(context).size.height * 0.15,
          )),
          Container(
            width: MediaQuery.of(context).size.height * 0.1,
            child: Text(
              '${url.substring(38)}',
              style: TextStyle(fontSize: 8.0),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          )
        ],
      ),
    );
  }
}
