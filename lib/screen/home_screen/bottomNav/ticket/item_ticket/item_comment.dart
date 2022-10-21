import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:intl/intl.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/utils/funtion_common.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../../model/home/ticket/ticket2/ticket_model.dart';
import '../screen/screen_Webview.dart';

class ItemComment extends StatefulWidget {
  ItemComment(
      {Key? key,
      required this.name,
      required this.title,
      required this.states,
      this.file,
      required this.private,
      required this.image})
      : super(key: key);
  dynamic name, title, date, image;
  int private;
  List<Attaments>? file;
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
            color: widget.private == 0
                ? ColorHex.colorCommentPublic.ConvertHextoColor()
                : Colors.white,
            border: Border.all(
              width: 0.3,
              color: ColorHex.borderComment.ConvertHextoColor(),
            ),
            borderRadius: const BorderRadius.all(Radius.circular(17.0))),
        padding: const EdgeInsets.all(20.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
              padding: const EdgeInsets.only(top: 10.0, bottom: 5.0),
              // child: buildDetailHTML(context, widget.title)),
              child: Builder(
                builder: (context) {
                  return HtmlWidget(
                    widget.title,
                    // onTapImage: (p0) {
                    //   Navigator.push(
                    //       context,
                    //       MaterialPageRoute(
                    //           builder: (context) => ImageMore(src: '$p0')));y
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
          widget.file?.length != 0
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 5.0),
                  child: Text(
                    "File đính kèm",
                    style:
                        TextStyle(fontSize: 12.0, fontWeight: FontWeight.w300),
                  ),
                )
              : SizedBox(),
          widget.file?.length != 0
              ? Container(
                  height: SizeExtension.maxHeight * 0.075,
                  child: GridView.builder(
                      padding: EdgeInsets.zero,
                      physics: BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 1,
                        mainAxisSpacing: 4.0,
                        mainAxisExtent: 70.0,
                      ),
                      shrinkWrap: true,
                      itemCount: widget.file?.length ?? 0,
                      itemBuilder: (context, index) {
                        return InkWell(
                          onTap: () async {
                            await openFile(
                                url: widget.file![index].link.toString(),
                                fileName: widget.file![index].fileName);
                          },
                          child: Column(
                            children: [
                              functionCommon()
                                  .iconFile(widget.file?[index].fileExtension),
                              SizedBox(
                                height: 5.0,
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 0.0),
                                child: Text(
                                    widget.file?[index].fileName.toString() ??
                                        "",
                                    maxLines: 2,
                                    style: TextStyle(fontSize: textMiniSmall),
                                    overflow: TextOverflow.ellipsis),
                              )
                            ],
                          ),
                        );
                      }),
                )
              : SizedBox()
        ]),
      ),
    );
  }
}

Future openFile({required String url, String? fileName}) async {
  final file = await downloadFile(url, fileName!);
  if (file == null) return;
  print('Path:${file.path}');
  OpenFile.open(file.path);
}

Future<File?> downloadFile(String url, String name) async {
  final appStorage = await getApplicationDocumentsDirectory();
  final file = File('${appStorage.path}/$name');
  try {
    final response = await Dio().get(url,
        options: Options(
            responseType: ResponseType.bytes,
            followRedirects: false,
            receiveTimeout: 0));
    final raf = file.openSync(mode: FileMode.write);
    raf.writeFromSync(response.data);
    print('raf');
    print(raf.toString());
    await raf.close();
    return file;
  } catch (e) {
    return null;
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
