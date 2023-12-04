import 'dart:async';

import 'package:flutter/material.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../../lang/l10n/language_constant.dart';

class ScreenWebView extends StatefulWidget {
  ScreenWebView({Key? key, required this.url, required this.title})
      : super(key: key);
  final String url;
  final String title;
  @override
  State<ScreenWebView> createState() => _ScreenWebViewState();
}

class _ScreenWebViewState extends State<ScreenWebView> {
  final Completer<WebViewController> _controllerWebView =
      Completer<WebViewController>();

  String getTitle(String data) {
    switch (data) {
      case "Privacy Policy":
        return translation(context).privacy;
      case "Terms of Use":
        return translation(context).terms;
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    print("[WEB_VIEW]");
    return Scaffold(
      appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.keyboard_backspace_rounded),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          centerTitle: true,
          title: Text(getTitle(widget.title))),
      body: WebView(
        initialUrl: widget.url,
        javascriptMode: JavascriptMode.unrestricted,
        onWebViewCreated: (WebViewController webViewController) {
          _controllerWebView.complete(webViewController);
        },
        onPageStarted: (String url) {
          print('Page started loading: $url');
        },
        onPageFinished: (String url) {
          print('Page finished loading: $url');

          // Removes header and footer from page
        },
      ),
    );
  }
}
