import 'package:flutter/material.dart';
import 'package:flutter/src/foundation/key.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_imagemore.dart';

import '../../../../../model/home/ticket/ticket2/ticket_model.dart';
import '../screen/screen_Webview.dart';

class ItemComment extends StatefulWidget {
  ItemComment(
      {Key? key,
      required this.name,
      required this.title,
      required this.states,
      required this.image})
      : super(key: key);
  dynamic name, title, date, image;
  Data states;
  @override
  State<ItemComment> createState() => _ItemCommentState();
}

late bool isVisible = false;

class _ItemCommentState extends State<ItemComment> {
  @override
  Widget build(BuildContext context) {
    return _buildBody(context);
  }

  _buildBody(BuildContext context) {
    return InkWell(
      onTap: () {
        setState(() {
          isVisible = !isVisible;
        });
      },
      child: Container(
        decoration: BoxDecoration(
            border: Border.all(
              width: 0.3,
              color: ColorHex.borderMessage.ConvertHextoColor(),
            ),
            borderRadius: const BorderRadius.all(Radius.circular(17.0))),
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                widget.image == ""
                    ? CircleAvatar(
                        child: Image.asset('assets/images/userunknow.png'),
                      )
                    : CircleAvatar(
                        radius: 20,
                        backgroundImage: NetworkImage(widget.image.toString()),
                      ),
                Container(
                  padding: const EdgeInsets.only(
                    left: 13.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width * 0.5,
                        padding: EdgeInsets.only(bottom: 5.0),
                        child: Text(widget.name.toString(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: '#69BC86'.ConvertHextoColor(),
                              fontSize: textMedium,
                            )),
                      ),
                      Text(formatTime(DateTime.now()),
                          style: TextStyle(
                            fontSize: 13.0,
                            color: '#9E9E9E'.ConvertHextoColor(),
                          )),
                    ],
                  ),
                )
              ],
            ),
            Padding(
                padding: const EdgeInsets.only(top: 10.0),
                // child: buildDetailHTML(context, widget.title)),
                child: Builder(
                  builder: (context) {
                    return HtmlWidget(
                      widget.title,
                      // onTapImage: (p0) {
                      //   Navigator.push(
                      //       context,
                      //       MaterialPageRoute(
                      //           builder: (context) => ImageMore(src: '$p0')));
                      // },
                      onTapUrl: (p0) {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => ScreenWebView(
                                      url: p0,
                                    )));
                        return true;
                      },
                    );
                  },
                )),
          ],
        ),
      ),
    );
  }
}

String formatTime(DateTime? time) {
  if (time != null) {
    String dateString = DateFormat('dd/MM/yyyy').format(time);
    return dateString;
  }
  return 'n/a';
}

convertHtmlToString(dynamic value) {
  var unescape = HtmlUnescape();
  var text = unescape.convert(value);
  return text;
}

Widget buildDetailHTML(BuildContext context, String? value) {
  return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        children: [
          Html(
            data: convertHtmlToString(value!),
            onLinkTap: (url, _, __, ___) {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => ScreenWebView(
                            url: url!,
                          )));
            },
          ),
        ],
      )
      //Text('Detail HTML'),
      );
}
