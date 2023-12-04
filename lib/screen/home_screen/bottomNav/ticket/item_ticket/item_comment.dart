// ignore_for_file: prefer_is_empty, must_be_immutable, sort_child_properties_last, non_constant_identifier_names, unnecessary_string_interpolations, unnecessary_null_comparison

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:dio/dio.dart';
import 'package:ffmpeg_kit_flutter/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter/return_code.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_imagemore.dart';
import 'package:midesk/utils/date_common.dart';
import 'package:midesk/utils/funtion_common.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/cupertino.dart';
import '../../../../../model/home/ticket/ticket/ticket_model.dart';
import '../../../../../utils/datemonth_language.dart';
import '../component/avatar_widget.dart';
import '../screen/screen_Webview.dart';
import 'package:http/http.dart' as http;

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
  final player = AudioPlayer();
  bool isComplete = false;
  bool isPause = false;
  late Duration _duration;
  bool isLoading = false;
  bool isPlaying = false;
  double value = 00;
  Duration? duration = const Duration(seconds: 0);

  //loading check
  bool _isLoading = false;
  bool _isPlaying = false;
  bool _isValidUrl = false;
  //

  // tag_content
  String? content1 = "";
  String? content2 = "";
  String? content3 = "";
  String? content4 = "";
  String? content5 = "";
  String? content6 = "";
  String wavFilePath = "";

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    cubit = context.read<TicketDetailCubit>();
    initPlayer();
  }

  @override
  void dispose() {
    player.dispose();
    player.stop();
    super.dispose();
  }

  initPlayer() async {
    if (widget.audio != null) {
      checkUrlIsValid(widget.audio).then((isValid) async {
        wavFilePath = await convertOggToWav(widget.audio);
        print("======================> $wavFilePath");
      });
    }
  }

  void togglePlay() async {
    setState(() {
      _isPlaying = !_isPlaying;
      _isLoading = !_isLoading;
    });

    if (_isPlaying) {
      Timer(Duration(seconds: 2), () async {
        if (wavFilePath != null) {
          _isLoading = false;
          await player.play((DeviceFileSource(wavFilePath)));
          await player.setVolume(200.0);
          duration = await player.getDuration();
          //await player.resume();
          player.onPositionChanged.listen((Duration d) {
            setState(() {
              value = d.inSeconds.toDouble();
            });
          });

          player.onPlayerComplete.listen((state) {
            print("[onPlayerComplete]");
            setState(() {
              _isPlaying = false;
              _isLoading = false;
            });
          });
        } else {
          Fluttertoast.showToast(
            msg: "The recording is inaudible!",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            timeInSecForIosWeb: 1,
            backgroundColor: Color.fromARGB(255, 199, 199, 199),
            textColor: Colors.white,
            fontSize: 16.0,
          );
          setState(() {
            _isPlaying = false;
            _isLoading = false;
          });
        }
      });
    } else {
      player.pause();
    }
  }

  String parseTextSymbols(String text) {
    String valueParse = const Utf8Decoder().convert(text.codeUnits);
    return valueParse ?? text.toString();
  }

  Widget buildContextIOS(String audio, List<dynamic> tag_content) {
    if (tag_content.isNotEmpty) {
      List<String> variables = [];
      for (String element in tag_content) {
        String s1 = element;
        variables.add(s1);
      }
      content1 = variables[0].toString() ?? "";
      content2 = variables[1].toString() ?? "";
      content3 = variables[2].toString() ?? "";
      content4 = variables[3].toString() ?? "";
      content5 = variables[4].toString() ?? "";
      content6 = variables[5].toString() ?? "";
    } else {
      content1 = "";
      content2 = "";
      content3 = "";
      content4 = "";
      content5 = "";
      content6 = "";
    }

    return audio.contains('null')
        ? SizedBox()
        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
                padding: const EdgeInsets.only(left: 5, bottom: 10),
                child: Text(
                  content1 != null ? "${parseTextSymbols(content1!)}" : '',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600),
                )),
            Padding(
                padding: const EdgeInsets.only(left: 5, bottom: 10),
                child: Text(
                  content1 != null
                      ? "${translation(context).from}: ${parseTextSymbols(content2!)}"
                      : '',
                  style: const TextStyle(fontSize: 13),
                )),
            Padding(
                padding: const EdgeInsets.only(left: 5, bottom: 10),
                child: Text(
                  content1 != null
                      ? "${translation(context).to}: ${parseTextSymbols(content4!)}"
                      : '',
                  style: const TextStyle(fontSize: 13),
                )),
            Padding(
                padding: const EdgeInsets.only(left: 5, bottom: 10),
                child: Text(
                  content1 != null
                      ? "${translation(context).timeCall}: ${parseTextSymbols(content5!)}"
                      : '',
                  style: const TextStyle(fontSize: 13),
                )),
            Padding(
                padding: const EdgeInsets.only(left: 5, bottom: 10),
                child: Text(
                  content1 != null
                      ? "${translation(context).status}: ${parseTextSymbols(content6!)}"
                      : '',
                  style: const TextStyle(fontSize: 13),
                )),
            const SizedBox(
              height: 10.0,
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(
                      value == null ? "00:00" : "${formatWithInt(value)}",
                      style: const TextStyle(color: Colors.black),
                    ),
                    SizedBox(
                        width: 260.0,
                        child: Slider.adaptive(
                            onChangeEnd: (new_value) async {
                              setState(() {
                                value = new_value;
                              });
                              await player
                                  .seek(Duration(seconds: new_value.toInt()));
                            },
                            min: 0.0,
                            value: value,
                            max: getMaxValue(duration),
                            onChanged: (value) {},
                            activeColor: Colors.green)),
                    Text(
                        duration == null
                            ? "00:00"
                            : "${formatDuration(duration)}",
                        style: const TextStyle(color: Colors.black))
                  ]),
                  //setting the player controller
                  const SizedBox(
                    height: 10.0,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Container(
                      //   decoration: BoxDecoration(
                      //     borderRadius: BorderRadius.circular(30.0),
                      //     color: const Color.fromARGB(221, 203, 203, 203),
                      //     border: Border.all(color: Colors.white38),
                      //   ),
                      //   width: 30.0,
                      //   height: 30.0,
                      //   child: InkWell(
                      //     onTapDown: (details) {
                      //       player.setPlaybackRate(0.5);
                      //     },
                      //     onTapUp: (details) {
                      //       player.setPlaybackRate(1);
                      //     },
                      //     child: const Center(
                      //       child: Icon(
                      //         Icons.fast_rewind_rounded,
                      //         color: Color.fromARGB(255, 69, 69, 69),
                      //         size: 15,
                      //       ),
                      //     ),
                      //   ),
                      // ),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20.0),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(60.0),
                          color: const Color.fromARGB(221, 203, 203, 203),
                        ),
                        width: 40.0,
                        height: 40.0,
                        child: IconButton(
                          icon: _isPlaying
                              ? const Icon(Icons.pause)
                              : const Icon(Icons.play_arrow),
                          color: const Color.fromARGB(255, 69, 69, 69),
                          onPressed: () {
                            togglePlay();
                          },
                        ),
                      ),
                      // Container(
                      //   decoration: BoxDecoration(
                      //     borderRadius: BorderRadius.circular(30.0),
                      //     color: const Color.fromARGB(221, 203, 203, 203),
                      //   ),
                      //   width: 30.0,
                      //   height: 30.0,
                      //   child: InkWell(
                      //     onTapDown: (details) {
                      //       player.setPlaybackRate(2);
                      //     },
                      //     onTapUp: (details) {
                      //       player.setPlaybackRate(1);
                      //     },
                      //     child: const Center(
                      //       child: Icon(
                      //         Icons.fast_forward_rounded,
                      //         color: Color.fromARGB(255, 69, 69, 69),
                      //         size: 15,
                      //       ),
                      //     ),
                      //   ),
                      // ),
                    ],
                  )
                ],
              ),
            ),
          ]);
  }

  @override
  Widget build(BuildContext context) {
    // print("[DEBUG TICKET DETAIL]  ${widget.audio}");
    // print("[DEBUG TICKET DETAILS]  ${widget.tag_content}");

    String datee = DateCommon.formatTime(widget.date).substring(3);
    // DateMonthLanguage.getTitle(TranslateMinHours.getMonth(
    //         DateCommon.formatTime(date))) +
    //     datee,
    return InkWell(
        onTap: () {
          // cubit.changeVisible(payload: true);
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
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                widget.image == ""
                    ? ClipOval(
                        child: CircleAvatar(
                            child: Image.asset('assets/images/userunknow.png')),
                      )
                    : SizedBox(
                        child: CustomizeAvatar(
                            heigth: 40.0, image: widget.image, width: 40.0),
                        height: 40.0,
                        width: 40.0),
                Container(
                    padding: const EdgeInsets.only(left: 13.0),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                              width: MediaQuery.of(context).size.width * 0.5,
                              padding: const EdgeInsets.only(bottom: 5.0),
                              child: Text(
                                  widget.name.toString() == "Unknow"
                                      ? translation(context).unknow
                                      : widget.name.toString(),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: textMedium))),
                          Text(
                              DateMonthLanguage.getTitle(
                                      TranslateMinHours.getMonth(
                                          DateCommon.formatTime(widget.date))) +
                                  datee,
                              style: const TextStyle(
                                  fontSize: 13.0, color: kDateTime))
                        ]))
              ]),
              Padding(
                  padding: const EdgeInsets.only(top: 10.0, bottom: 5.0),
                  child: Builder(builder: (context) {
                    return Platform.isIOS && !widget.audio.contains("null")
                        ? buildContextIOS(widget.audio, widget.tag_content)
                        : HtmlWidget(
                            // customStylesBuilder: (element) {},
                            widget.title, onTapUrl: (p0) {
                            Navigator.push(
                                context,
                                CupertinoPageRoute(
                                    builder: (context) =>
                                        ScreenWebView(url: p0, title: p0)));
                            return true;
                          });
                  })),
              widget.file?.length != 0
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 5.0),
                      child: Text(translation(context).attachments,
                          style: const TextStyle(
                              fontSize: 12.0, fontWeight: FontWeight.w300)))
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
                                  mainAxisExtent: 70.0),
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
                                child: Column(children: [
                                  functionCommon().iconFile(
                                      widget.file?[index].fileExtension),
                                  Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 4.0),
                                      child: Text(
                                          widget.file?[index].fileOriginal
                                                  .toString() ??
                                              "",
                                          maxLines: 2,
                                          style: TextStyle(
                                              fontSize: textMiniSmall),
                                          overflow: TextOverflow.ellipsis))
                                ]));
                          }))
                  : const SizedBox()
            ])));
  }
}

Future openFile(BuildContext context,
    {required String name, required String url, String? fileName}) async {
  if (name.contains('png') || name.contains('jpg')) {
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => ImageMore(src: url)));
  } else {
    final file = await downloadFile(url, fileName!);
    if (file == null) return;
    print('Path:${file.path}');
    OpenFile.open(file.path);
  }
}

Future<String> convertOggToWav(String oggUrl) async {
  final Directory tempDir = Directory.systemTemp;
  final String oggFilePath = '${tempDir.path}/temp_audio.ogg';
  final String wavFilePaths = '${tempDir.path}/temp_audio.wav';
  await FFmpegKit.execute('-i $oggUrl $oggFilePath');
  FFmpegKit.execute('-y -i $oggFilePath -c:a pcm_s16le $wavFilePaths')
      .then((session) async {
    final returnCode = await session.getReturnCode();
    if (ReturnCode.isSuccess(returnCode)) {
      print("[FFmpegKit Success]");
    } else if (ReturnCode.isCancel(returnCode)) {
      print('[FFmpegKit] cancel: $wavFilePaths');
    } else {
      print('[FFmpegKit] error: $wavFilePaths');
    }
  });
  return wavFilePaths;
}

Future<bool> checkUrlIsValid(String url) async {
  try {
    final response = await http.head(Uri.parse(url));
    print("[DEBUG Check URL]  ${response.statusCode.toString()}");
    return response.statusCode == 200;
  } catch (e) {
    print("[DEBUG Check URL]  ${e.toString()}");
    return false;
  }
}

String formatDuration(Duration? duration) {
  if (duration == null) return '00:00';
  String twoDigits(int n) => n.toString().padLeft(2, '0');
  String minutes = twoDigits(duration.inMinutes);
  String seconds = twoDigits(duration.inSeconds % 60);
  return '$minutes:$seconds';
}

String formatWithInt(double duration) {
  String twoDigits(int n) => n.toString().padLeft(2, '0');

  int intValue = duration.toInt();
  String minutes = twoDigits((intValue / 60).floor());
  String seconds = twoDigits((intValue % 60).floor());

  return '$minutes:$seconds';
}

double getMaxValue(Duration? duration) {
  if (duration == null) return 100.0;
  double totalSeconds = duration.inSeconds.toDouble();
  double maxValue = 100.0;
  if (totalSeconds > 0) {
    maxValue = totalSeconds;
  }

  return maxValue;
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
    await raf.close();
    return file;
  } catch (e) {
    return null;
  }
}
