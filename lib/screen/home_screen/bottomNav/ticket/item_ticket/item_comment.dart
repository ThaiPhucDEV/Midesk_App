// ignore_for_file: prefer_is_empty, must_be_immutable, sort_child_properties_last, non_constant_identifier_names

import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_imagemore.dart';
import 'package:midesk/utils/date_common.dart';
import 'package:midesk/utils/funtion_common.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';

import 'package:flutter/cupertino.dart';
import '../../../../../model/home/ticket/ticket/ticket_model.dart';
import '../component/avatar_widget.dart';
import '../screen/screen_Webview.dart';

class ItemComment extends StatefulWidget {
  ItemComment(
      {Key? key,
      required this.name,
      required this.title,
      required this.date,
      required this.audio,
      required this.tag_content,
      this.file,
      required this.private,
      required this.image})
      : super(key: key);
  dynamic name, title, date, image;
  int private;
  String audio;
  List<dynamic> tag_content;
  List<Attaments>? file;
  @override
  State<ItemComment> createState() => _ItemCommentState();
}

class _ItemCommentState extends State<ItemComment> {
  late TicketDetailCubit cubit;
  AudioPlayer player = AudioPlayer();
  double _currentSliderValue = 0.0;
  String _currentTime = '00:00';
  String _totalTime = '00:00';
  bool _isPlaying = false;
  bool isComplete = false;
  bool isPause = false;
  late Duration currDuration;

  double _sliderValue = 0.0;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    cubit = context.read<TicketDetailCubit>();
  }

  Widget buildContextIOS(String audio, String htmlTitle) {
    print("[DEBUG AUDIO]  $audio");
    return audio.contains("null")
        ? HtmlWidget(
            htmlTitle,
            onTapUrl: (p0) {
              Navigator.push(
                  context,
                  CupertinoPageRoute(
                      builder: (context) => ScreenWebView(
                            url: p0,
                            title: p0,
                          )));
              return true;
            },
          )
        : Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: _isPlaying ? Icon(Icons.pause) : Icon(Icons.play_arrow),
                  onPressed: () {
                    setState(() {
                      _isPlaying = !_isPlaying;
                    });
                  },
                ),
                Expanded(
                  child: Slider(
                    value: _sliderValue,
                    onChanged: (value) {
                      setState(() {
                        _sliderValue = value;
                      });
                    },
                    min: 0.0,
                    max: 100.0,
                  ),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_currentTime, style: TextStyle(fontSize: 18)),
                Text(_totalTime, style: TextStyle(fontSize: 18)),
              ],
            ),
          ],
        ),
      );
  }

  // void convertOggToWav(String oggUrl) async {
  //   final Directory tempDir = Directory.systemTemp;
  //   final String oggFilePath = '${tempDir.path}/temp_audio.ogg';
  //   final String wavFilePath = '${tempDir.path}/temp_audio.wav';
  //   await FFmpegKit.execute('-i $oggUrl $oggFilePath');
  //   FFmpegKit.execute('-y -i $oggFilePath -c:a pcm_s16le $wavFilePath')
  //       .then((session) async {
  //     final returnCode = await session.getReturnCode();
  //     await player.play(DeviceFileSource(wavFilePath));
  //     print('played');
  //     if (ReturnCode.isSuccess(returnCode)) {
  //     } else if (ReturnCode.isCancel(returnCode)) {
  //       print('wav path cancel: $wavFilePath');
  //       // CANCEL
  //     } else {
  //       print('wav path error: $wavFilePath');
  //       // ERROR
  //     }
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    print("[DEBUG TICKET DETAIL]  ${widget.title}");
    return InkWell(
      onTap: () {
        cubit.changeVisible(payload: true);
      },
      child: Container(
        decoration: BoxDecoration(
            color: widget.private != 0 ? kColorCommentPublic : Colors.white,
            border: Border.all(
              width: 0.3,
              color: kBorderComment,
            ),
            borderRadius: const BorderRadius.all(Radius.circular(17.0))),
        padding: const EdgeInsets.all(10.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            children: [
              widget.image == ""
                  ? ClipOval(
                      child: CircleAvatar(
                          child: Image.asset('assets/images/userunknow.png')),
                    )
                  : SizedBox(
                      child: itemAvatar(
                        heigth: 40,
                        image: widget.image,
                        width: 40,
                      ),
                      height: 40,
                      width: 40,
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
                      padding: const EdgeInsets.only(bottom: 5.0),
                      child: Text(widget.name.toString(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: textMedium,
                          )),
                    ),
                    Text(DateCommon.formatTime(widget.date),
                        style:
                            const TextStyle(fontSize: 13.0, color: kDateTime)),
                  ],
                ),
              )
            ],
          ),
          Padding(
              padding: const EdgeInsets.only(top: 10.0, bottom: 5.0),
              child: Builder(
                builder: (context) {
                  return Platform.isIOS
                      ? buildContextIOS(widget.audio, widget.title)
                      : HtmlWidget(
                          widget.title,
                          onTapUrl: (p0) {
                            Navigator.push(
                                context,
                                CupertinoPageRoute(
                                    builder: (context) => ScreenWebView(
                                          url: p0,
                                          title: p0,
                                        )));
                            return true;
                          },
                        );
                },
              )),
          widget.file?.length != 0
              ? const Padding(
                  padding: EdgeInsets.only(bottom: 5.0),
                  child: Text(
                    "File đính kèm",
                    style:
                        TextStyle(fontSize: 12.0, fontWeight: FontWeight.w300),
                  ),
                )
              : const SizedBox(),
          widget.file?.length != 0
              ? SizedBox(
                  height: SizeExtension.maxHeight * 0.075,
                  child: GridView.builder(
                      padding: EdgeInsets.zero,
                      physics: const BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 1,
                        mainAxisSpacing: 4.0,
                        mainAxisExtent: 70.0,
                      ),
                      shrinkWrap: true,
                      itemCount: widget.file?.length ?? 0,
                      itemBuilder: (context, index) {
                        return InkWell(
                          onTap: () async {
                            print("[TEST]");
                            await openFile(context,
                                name: widget.file![index].fileName,
                                url: widget.file![index].link.toString(),
                                fileName: widget.file![index].fileName);
                          },
                          child: Column(
                            children: [
                              functionCommon()
                                  .iconFile(widget.file?[index].fileExtension),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4.0),
                                child: Text(
                                    widget.file?[index].fileOriginal
                                            .toString() ??
                                        // widget.file?[index].fileOriginal.toString() ??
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
              : const SizedBox()
        ]),
      ),
    );
  }
}

Future openFile(BuildContext context,
    {required String name, required String url, String? fileName}) async {
  print('[TEST] onTab:  $url');
  if (name.contains('png') || name.contains('jpg')) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ImageMore(
          src: url,
        ),
      ),
    );
  } else {
    final file = await downloadFile(url, fileName!);
    if (file == null) return;
    print('Path:${file.path}');
    OpenFile.open(file.path);
  }
}

Future<File?> downloadFile(String url, String name) async {
  final appStorage = await getApplicationDocumentsDirectory();
  final file = File('${appStorage.path}/$name');
  try {
    final response = await Dio().get(url,
        options: Options(
            responseType: ResponseType.bytes,
            followRedirects: false,
            receiveTimeout: const Duration(milliseconds: 0)));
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
