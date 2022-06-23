import 'dart:async';
import 'dart:io';
import 'package:html/parser.dart' as htmlparser;
import 'package:html/dom.dart' as dom;
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:html_unescape/html_unescape.dart'; 
import 'package:webview_flutter/webview_flutter.dart';

class ItemContentDetail extends StatefulWidget {
  ItemContentDetail(
      {Key? key,
      required this.customer,
      required this.username,
      required this.urlContent,
      required this.urlDetail,
      required this.createdate})
      : super(key: key);
  late String customer;
  late String username;
  final String urlContent;
  final String urlDetail;
  late String createdate;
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

  ScrollController _controller = ScrollController();
  //late WebViewController _controllerwebview;
  final Completer<WebViewController> _controllerwebview =
      Completer<WebViewController>();
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: AlwaysScrollableScrollPhysics(),
      controller: _controller,
      itemCount: 1,
      itemBuilder: (context, index) => SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.only(left: 15.0, top: 20.0, bottom: 20.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0, top: 2.0),
                        child: Text(widget.customer),
                      )
                    ],
                  ),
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
                            Text(widget.username),
                            Text(widget.createdate)
                          ],
                        ),
                      )
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.only(left: 15.0, bottom: 10.0),
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Detail Content'),
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0, top: 5.0),
                          child: Text(
                            'This is example of Detail content Midesk 2022',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 5.0),
                          child: Text(
                            'Detail HTML',
                            style: TextStyle(
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                  widget.urlDetail.isEmpty
                      ? Container()
                      : buildDetailHTML(context, widget.urlDetail),
                  // Visibility(
                  //   visible: _isVisible,
                  //   child: SizedBox(
                  //     height: 600.0,
                  //     child: Center(
                  //       child: WebView(
                  //         javascriptMode: JavascriptMode.unrestricted,
                  //         initialUrl:
                  //             'https://fb.com', //webview để show , js để lấy thẻ div để  show webview
                  //       ),
                  //     ),
                  //   ),
                  // )
                ],
              ),
            ),
            Divider(
              thickness: 1,
            ),
            Container(
              padding: const EdgeInsets.all(15.0),
              child: Row(children: [
                CircleAvatar(
                  backgroundColor: Colors.red,
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text(widget.username), Text(widget.createdate)],
                  ),
                )
              ]),
            ),
            Container(
                padding: const EdgeInsets.all(15.0),
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5.0),
                      child: Text('Detail Content'),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0, top: 5.0),
                      child: Text(
                        'This is example of Detail content Midesk 2022',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                    Text(
                      'Detail HTML',
                      style: TextStyle(
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    widget.urlContent.isEmpty
                        ? Container()
                        : buildDetailHTML(context, widget.urlContent)
                  ],
                )),
          ],
        ),
      ),
    );
  }

//  Widget html = Html(
//   document: document ,
// );
  Widget buildDetailHTML(BuildContext context, String value) {
    return Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Html(
          data: convertHtmlToString(value),
        )
        //Text('Detail HTML'),
        );
  }
}
