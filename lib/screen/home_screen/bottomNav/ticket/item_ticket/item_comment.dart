// ignore_for_file: prefer_is_empty, must_be_immutable, sort_child_properties_last, non_constant_identifier_names, unnecessary_string_interpolations, unnecessary_null_comparison

import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:dio/dio.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:midesk/bloc/sip/cubit.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';
import 'package:midesk/utils/components/snackCustom.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';
import 'package:midesk/utils/accessories/size/size.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_imagemore.dart';
import 'package:midesk/utils/download_service.dart';
import 'package:midesk/utils/date_common.dart';
import 'package:midesk/utils/funtion_common.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:open_file_plus/open_file_plus.dart';
import '../../../../../model/home/ticket/ticket/ticket_model.dart';
import '../../../../../utils/datemonth_language.dart';
import '../../../../../utils/show_hide_info.dart';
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
  dynamic name, date, image;
  String title;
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
  bool _isLoadingConverFile = false;
  bool _isPlaying = false;
  // tag_content
  String content1 = "";
  String content2 = "";
  String content3 = "";
  String content4 = "";
  String content6 = "";
  String wavFilePath = "";

  late WebViewController _webViewController2;
  UniqueKey _key = UniqueKey();
  final Set<Factory<OneSequenceGestureRecognizer>> gestureRecognizers = {
    Factory(() => EagerGestureRecognizer())
  };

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

  void _handleURLButtonPress(String title) {
    String datee = DateCommon.formatTime(widget.date).substring(3);
    showModalBottomSheet(
        // isDismissible: false,
        // enableDrag: false,
        isScrollControlled: true, //show data full screen bottomsheet
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
        context: context,
        builder: (context) {
          return FractionallySizedBox(
            heightFactor: 0.8,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Padding(
                    padding: const EdgeInsets.only(left: 14.0, top: 8.0),
                    child: Row(children: [
                      widget.image == ""
                          ? ClipOval(
                              child: CircleAvatar(
                                  child: Image.asset(
                                      'assets/images/userunknow.png')))
                          : SizedBox(
                              child: CustomizeAvatar(
                                  height: 40.0,
                                  image: widget.image,
                                  width: 40.0),
                              height: 40.0,
                              width: 40.0),
                      const SizedBox(width: 10.0),
                      Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                                width: 170,
                                child: Text(widget.name,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2)),
                            Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Text(
                                  DateMonthLanguage.getTitle(
                                          TranslateTime.getMonth(
                                              DateCommon.formatTime(
                                                  widget.date))) +
                                      datee,
                                  style: const TextStyle(
                                      fontSize: 13.0, color: kDateTime)),
                            )
                          ])
                    ])),
                IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon:
                        const Icon(Icons.highlight_remove, color: Colors.grey))
              ]),
              const Divider(color: kBlackColor),
              Expanded(
                child: WebView(
                    gestureRecognizers: gestureRecognizers,
                    key: _key,
                    gestureNavigationEnabled: true,
                    // zoomEnabled: false,
                    initialUrl: '',
                    onWebViewCreated: (WebViewController webViewController) {
                      _webViewController2 = webViewController;
                      _webViewController2.loadHtmlString(widget.title);
                    }),
              ),
            ]),
          );
        });
  }

  void togglePlay() async {
    setState(() {
      _isPlaying = !_isPlaying;
      _isLoading = !_isLoading;
    });

    if (_isPlaying) {
      if (wavFilePath.isNotEmpty) {
        print("Path: $wavFilePath");
        _isLoading = false;
        await player.play((DeviceFileSource(wavFilePath)));
        await player.setVolume(1.0);
        duration = await player.getDuration();
        print("duration: $duration");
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
          backgroundColor: const Color.fromARGB(255, 199, 199, 199),
          textColor: Colors.white,
          fontSize: 16.0,
        );
        setState(() {
          _isPlaying = false;
          _isLoading = false;
        });
      }
    } else {
      player.pause();
    }
  }

  String parseTextSymbols(String text) {
    String valueParse = const Utf8Decoder().convert(text.codeUnits);
    return ShowHideInfo.maskPhoneAndEmail(valueParse) ?? text.toString();
  }

  List<String> extractNumbers(String input) {
    RegExp regex = RegExp(r'\b\d+\b');
    Iterable<RegExpMatch> matches = regex.allMatches(input);

    List<String> numbers = [];
    for (RegExpMatch match in matches) {
      numbers.add(match.group(0)!);
    }
    return numbers;
  }

  Widget buildContextIOS(String audio, List<dynamic> tag_content) {
    print('title buildContextIOS:${widget.title}');
    List<String> numbers = extractNumbers(widget.title);
    for (var i in numbers) {
      print('data buildContextIOS $i \n');
    }
    if (numbers.length > 6) {
      content2 = numbers[2];
      content3 = numbers[3];
      content4 = widget.title.isNotEmpty || widget.title != null
          ? widget.title.contains('Queue')
              ? "${numbers[5]}:${numbers[6]}:${numbers[6]}"
              : "${numbers[4]}:${numbers[5]}:${numbers[6]}"
          : "";
      content6 = widget.title
          .split('<b>')
          .last
          .replaceAll('</div>', '')
          .replaceAll('</b>', '');
    }

    return audio.contains('null')
        ? const SizedBox()
        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
                padding: const EdgeInsets.only(left: 5, bottom: 10),
                child: Text(
                  content1 != null ? "${parseTextSymbols(content1)}" : '',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600),
                )),
            Padding(
                padding: const EdgeInsets.only(left: 5, bottom: 10),
                child: Text(
                  content2 != null
                      ? "${translation(context).from}: ${parseTextSymbols(content2)}"
                      : '',
                  style: const TextStyle(fontSize: 13),
                )),
            Padding(
                padding: const EdgeInsets.only(left: 5, bottom: 10),
                child: Text(
                  content3 != null
                      ? "${translation(context).to}: ${parseTextSymbols(content3)}"
                      : '',
                  style: const TextStyle(fontSize: 13),
                )),
            Padding(
                padding: const EdgeInsets.only(left: 5, bottom: 10),
                child: Text(
                  content4 != null
                      ? "${translation(context).timeCall}: ${parseTextSymbols(content4)}"
                      : '',
                  style: const TextStyle(fontSize: 13),
                )),
            Padding(
                padding: const EdgeInsets.only(left: 5, bottom: 10),
                child: Text(
                  content1 != null
                      ? "${translation(context).status}: ${parseTextSymbols(content6)}"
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
                    ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 240.0,
                        ),
                        child: Slider.adaptive(
                            onChangeEnd: (new_value) async {
                              setState(() => value = new_value);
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
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(60.0),
                        color: const Color.fromARGB(221, 203, 203, 203),
                      ),
                      width: 40.0,
                      height: 40.0,
                      child: _isLoadingConverFile
                          ? CircularProgressIndicator()
                          : IconButton(
                              icon: _isPlaying
                                  ? const Icon(Icons.pause)
                                  : const Icon(Icons.play_arrow),
                              color: const Color.fromARGB(255, 69, 69, 69),
                              onPressed: () {
                                togglePlay();
                              },
                            ),
                    ),
                  ])
                ]))
          ]);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    widget.image == ""
                        ? ClipOval(
                            child: CircleAvatar(
                                child: Image.asset(
                                    'assets/images/userunknow.png')))
                        : SizedBox(
                            child: CustomizeAvatar(
                                height: 40.0, image: widget.image, width: 40.0),
                            height: 40.0,
                            width: 40.0),
                    Container(
                        padding: const EdgeInsets.only(left: 13.0),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                  width:
                                      MediaQuery.of(context).size.width * 0.5,
                                  padding: const EdgeInsets.only(bottom: 5.0),
                                  child: Text(
                                      widget.name.toString() == "Unknow"
                                          ? translation(context).unknow
                                          : widget.name.toString(),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: textMedium))),
                              Text("${DateCommon.formatTime(widget.date)}",
                                  style: const TextStyle(
                                      fontSize: 13.0, color: kDateTime))
                            ]))
                  ],
                ),
                if (showWebView('<p>') ||
                    showWebView('Nội dung chat') ||
                    showWebView('<h'))
                  IconButton(
                      onPressed: () {
                        _handleURLButtonPress(widget.title);
                      },
                      icon: const Icon(
                          FontAwesomeIcons.upRightAndDownLeftFromCenter,
                          color: Colors.black54,
                          size: 18.0))
              ]),
          Padding(
              padding: const EdgeInsets.only(top: 10.0, bottom: 5.0),
              child: Builder(builder: (context) {
                return Platform.isIOS && !widget.audio.contains("null")
                    ? buildContextIOS(widget.audio, widget.tag_content)
                    : showWebView(
                                '<p>') || /*
                            widget.title.toString().contains('Nội dung chat') ||*/
                            showWebView('<h') ||
                            showWebView('Tổng số tiền phải thanh toán') ||
                            showWebView('Nội dung chat')
                        ? SizedBox(
                            height: 300.0.h,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    _buildIconNavigation(
                                        const Icon(Icons.arrow_back), () async {
                                      if (await _webViewController2
                                          .canGoBack()) {
                                        _webViewController2.goBack();
                                      }
                                    }),
                                    _buildIconNavigation(
                                        const Icon(Icons.arrow_forward),
                                        () async {
                                      if (await _webViewController2
                                          .canGoForward()) {
                                        _webViewController2.goForward();
                                      }
                                    }),
                                  ],
                                ),
                                Flexible(
                                  child: WebView(
                                      gestureRecognizers: gestureRecognizers,
                                      key: _key,
                                      gestureNavigationEnabled: true,
                                      // zoomEnabled: false,
                                      initialUrl: '',
                                      onWebViewCreated: (WebViewController
                                          webViewController) {
                                        _webViewController2 = webViewController;
                                        _webViewController2.loadHtmlString(
                                            ShowHideInfo.maskPhoneAndEmail(
                                                widget.title));
                                      }),
                                ),
                              ],
                            ))
                        : HtmlWidget(
                            "${ShowHideInfo.maskPhoneAndEmail(widget.title)}"
                                .replaceAll('\n', '<br>'), onTapUrl: (p0) {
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
          if (widget.file?.length != 0)
            SizedBox(
                child: Wrap(children: [
              for (var i in widget.file ?? [])
                InkWell(
                    onTap: () async {
                      if (i.link == '') {
                        print("[TEST] openFile offline");
                        await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => ImageMore(
                                    name: i.fileOriginal
                                        .toString()
                                        .split('-')
                                        .last,
                                    src: i.fileOriginal.toString(),
                                    offline: true)));
                      } else {
                        if (isOpening == false) {
                          setState(() => isOpening = true);
                          var data = await openFile(context,
                              name: i.fileName,
                              fileOriginal:
                                  i.fileOriginal.toString().split('-').last ??
                                      "",
                              url: i.link.toString(),
                              fileName: i.fileName,
                              onTap: (p0) => setState(() => isOpening = p0));
                          if (!data) {
                            if (mounted)
                              MySnackBar.showSnackBar(context,
                                  title:
                                      'Can not open this file,please try again!',
                                  color: kredAccent);
                          }
                        }
                      }
                    },
                    child: Hero(
                        tag: i.link,
                        child: SingleChildScrollView(
                            child: Container(
                                padding: const EdgeInsets.only(right: 5),
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      i.link == ''
                                          ? Container(
                                              height: 80.0,
                                              width: 80.0,
                                              decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          12.0),
                                                  image: DecorationImage(
                                                      fit: BoxFit.cover,
                                                      image: FileImage(File(
                                                          i.fileOriginal)))),
                                            )
                                          : Stack(
                                              children: [
                                                FunctionCommon().iconFile(
                                                    i.fileExtension,
                                                    i.link ?? ""),
                                                if (isOpening)
                                                  const CupertinoActivityIndicator(
                                                    color: Colors.white,
                                                  )
                                              ],
                                            ),
                                      Container(
                                          width: 80,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 4.0),
                                          child: Text(
                                              i.link == ''
                                                  ? "${i.fileOriginal}"
                                                          .split('/')
                                                          .toString()
                                                          .split('-')
                                                          .last ??
                                                      ""
                                                  : "${i.fileOriginal}"
                                                          .split('-')
                                                          .last ??
                                                      "",
                                              maxLines: 2,
                                              style: TextStyle(
                                                  fontSize: textMiniSmall),
                                              overflow: TextOverflow.ellipsis))
                                    ])))))
            ]))
        ]));
  }

  TextButton _buildIconNavigation(Icon icon, Function onTap) {
    return TextButton(child: icon, onPressed: () => onTap());
  }

  bool showWebView(String data) => widget.title.toString().contains('$data');

  bool isOpening = false;

  Future openFile(BuildContext context,
      {required String name,
      required String fileOriginal,
      required String url,
      String? fileName,
      Function(bool)? onTap}) async {
    SipCubit.instance.isOpenInFile = true;
    var data = await DownLoadService.downloadFile(url, fileName!);
    try {
      log('opening closed1 $isOpening');
      if (name.contains('png') || name.contains('jpg')) {
        // Navigator.push(context, MaterialPageRoute(builder: (context) => ImageMore(src: url, name: fileOriginal)));
        if (context.mounted) {
          Navigator.push(context, CupertinoPageRoute(
            builder: (context) {
              return ImageMore(
                tag: url,
                src: data.path,
                name: fileOriginal,
                offline: true,
              );
            },
          )).then((value) {
            isOpening = false;
            return onTap!(isOpening);
          });
        }
      } else {
        log('data file $data');
        if (data != null) {
          log('Path:${data.path}');
          OpenFile.open(data.path).then((value) {
            isOpening = false;
            return onTap!(isOpening);
          });
        }
      }
      return true;
    } catch (e, st) {
      log('bug when openFIle $e,,,, st $st');
      return false;
    }
  }

  Future downloadFile(Dio dio, String url, String savePath) async {
    try {
      File file = File(savePath);
      Uint8List uint8list = Uint8List(0);
      final response = await dio.get(
        url,
        options: Options(
          followRedirects: false,
          validateStatus: (status) {
            return (status ?? 0) < 500;
          },
        ),
      );

      if (response.statusCode == 301 || response.statusCode == 302) {
        final redirectUrl = response.headers['location']?.first;
        if (redirectUrl != null) {
          final newResponse = await dio.get(
            redirectUrl,
            options: Options(responseType: ResponseType.bytes),
          );
          uint8list = newResponse.data;
        }
      } else {
        uint8list = response.data;
      }
      file.writeAsBytesSync(uint8list.toList());
    } catch (e) {
      print(e);
    }
  }

  Future<String> convertOggToWav(String oggUrl) async {
    print('oggUrl:$oggUrl');
    if (oggUrl.isNotEmpty) {
      setState(() {
        _isLoadingConverFile = true;
      });

      final Directory tempDir = await getTemporaryDirectory();
      final String oggFilePath = '${tempDir.path}/temp_audio.ogg';
      final String wavFilePaths = '${tempDir.path}/temp_audio.wav';
      Dio dio = Dio();
      await downloadFile(dio, oggUrl, oggFilePath);

      FFmpegKit.execute('-y -i $oggFilePath -c:a pcm_s16le $wavFilePaths')
          .then((session) async {
        final returnCode = await session.getReturnCode();

        if (ReturnCode.isSuccess(returnCode)) {
          log("[FFmpegKit Success]");
          // 🔍 Get duration using FFprobe
          final probeSession =
              await FFprobeKit.getMediaInformation(wavFilePath);
          final info = probeSession.getMediaInformation();

          if (info != null) {
            final durationStr = info.getDuration(); // in seconds, string
            final durationFormat = double.tryParse(durationStr ?? '0.0') ?? 0.0;
            setState(() {
              duration =
                  Duration(milliseconds: (durationFormat * 1000).toInt());
            });
            _isLoadingConverFile = false;
            log('Audio duration: $duration seconds');
          } else {
            log('Could not get media info');
            _isLoadingConverFile = false;
          }
        } else {
          log('[FFmpegKit] error: $wavFilePaths');
          _isLoadingConverFile = false;
        }
      });

      return wavFilePaths;
    }
    _isLoadingConverFile = false;
    return '';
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
}
