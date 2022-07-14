import 'dart:async';
import 'dart:io';
import 'package:html/parser.dart' as htmlparser;
import 'package:html/dom.dart' as dom;
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:intl/intl.dart';
import 'package:midesk/appdata/HexColor.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:webview_flutter/webview_flutter.dart';

class ItemContentDetail extends StatefulWidget {
  ItemContentDetail({Key? key, required this.ticket
      // required this.customer,
      // required this.username,
      // required this.urlContent,
      // required this.urlDetail,
      // required this.createdate
      })
      : super(key: key);
  // late String customer;
  // late String username;
  // final String urlContent;
  // final String urlDetail;
  // late String createdate;
  Ticket ticket;
  @override
  State<ItemContentDetail> createState() => _ItemContentDetailState();
}

/// sanitize or query document here

class _ItemContentDetailState extends State<ItemContentDetail> {
  @override
  void initState() {
    super.initState();

    if (Platform.isAndroid) WebView.platform = AndroidWebView();
  }

  convertHtmlToString(String value) {
    var unescape = HtmlUnescape();
    var text = unescape.convert(value);
    return text;
  }

  var txt = '''<h2  >
                    Cộng tác liền mạch dù ở bất cứ đâu
                  </h2>''';

  String formatTime(DateTime? time) {
    if (time != null) {
      String dateString = DateFormat('d/M/y').format(time);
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
      itemCount: 2,
      itemBuilder: (context, index) => SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              buildMessageAssignee(context),
              SizedBox(
                height: 10.0,
              ),
              buildMessageContact(context)
            ],
          ),
        ),
      ),
    );
  }

  buildMessageAssignee(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15.0),
      decoration: BoxDecoration(
          border: Border.all(
            width: 0.2,
            color: ColorHex.borderMessage.ConvertHextoColor(),
          ),
          color: ColorHex.backgroundNote.ConvertHextoColor(),
          borderRadius: BorderRadius.all(Radius.circular(17.0))),
      child: Column(
        children: [
          Container(
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.amber,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 10.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 5.0),
                            child: Text('${widget.ticket.createby} ',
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
          ),
        ],
      ),
    );
  }

  buildMessageContact(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15.0),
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
                backgroundColor: Colors.red,
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5.0),
                      child: Text('Trương Chấn Danh',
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
                      : buildDetailHTML(context, txt)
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
        child: Html(
          data: convertHtmlToString(value!),
        )
        //Text('Detail HTML'),
        );
  }
}
