import 'package:chat_bubbles/bubbles/bubble_normal.dart';
import 'package:chat_bubbles/bubbles/bubble_normal_audio.dart';
import 'package:chat_bubbles/bubbles/bubble_special_one.dart';
import 'package:chat_bubbles/bubbles/bubble_special_three.dart';
import 'package:chat_bubbles/bubbles/bubble_special_two.dart';
import 'package:chat_bubbles/date_chips/date_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:chat_bubbles/chat_bubbles.dart';
import 'package:audioplayers/audioplayers.dart';

class ChatScreen extends StatefulWidget {
  ChatScreen({Key? key}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  AudioPlayer audioPlayer = new AudioPlayer();
  Duration duration = new Duration();

  Duration position = new Duration();

  bool isPlaying = false;

  bool isLoading = false;

  bool isPause = false;
  Widget buildAppbar(BuildContext context) {
    return Container(
      color: Colors.grey[350],
      child: Row(
        children: [
          Expanded(
              flex: 1,
              child: IconButton(
                  onPressed: () {}, icon: Icon(Icons.arrow_back_ios))),
          Expanded(flex: 1, child: Text('')),
          const Expanded(
            flex: 5,
            child: Text(
              'Name',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20.0),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
              flex: 1,
              child: IconButton(
                onPressed: () {},
                icon: Icon(Icons.call),
                iconSize: 22.0,
              )),
          Expanded(
              flex: 1,
              child: IconButton(
                  iconSize: 30.0,
                  onPressed: () {},
                  icon: Icon(Icons.video_call_rounded)))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = new DateTime.now();
    void _changeSeek(double value) {
      setState(() {
        audioPlayer.seek(new Duration(seconds: value.toInt()));
      });
    }

    void _playAudio() async {
      const url =
          'https://vnso-zn-23-tf-mp3-s1-m-zmp3.zmdcdn.me/ea859fb645f2acacf5e3/2153293163773944052?authen=exp=1654412850~acl=/ea859fb645f2acacf5e3/*~hmac=1cd3b8483e5b78ed7bc33cb79e71b60a&fs=MTY1NDI0MDA1MDE1M3x3ZWJWNHwxMTMdUngMTYxLjk1LjE2Mw';
      if (isPause) {
        await audioPlayer.resume();
        setState(() {
          isPlaying = true;
          isPause = false;
        });
      } else if (isPlaying) {
        await audioPlayer.pause();
        setState(() {
          isPlaying = false;
          isPause = true;
        });
      } else {
        setState(() {
          isLoading = true;
        });
        await audioPlayer.play(url);
        setState(() {
          isPlaying = true;
        });
      }

      audioPlayer.onDurationChanged.listen((Duration d) {
        setState(() {
          duration = d;
          isLoading = false;
        });
      });
      audioPlayer.onAudioPositionChanged.listen((Duration p) {
        setState(() {
          position = p;
        });
      });
      audioPlayer.onPlayerCompletion.listen((event) {
        setState(() {
          isPlaying = false;
          duration = new Duration();
          position = new Duration();
        });
      });
    }

    return SafeArea(
      child: Scaffold(
        body: Column(
          children: [
            Container(
              child: buildAppbar(context),
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height * 0.08,
            ),
            Expanded(
              flex: 12,
              child: Padding(
                padding: const EdgeInsets.all(5.0),
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          child: BubbleNormalAudio(
                            color: Color(0xFFE8E8EE),
                            duration: duration.inSeconds.toDouble(),
                            position: position.inSeconds.toDouble(),
                            isPlaying: isPlaying,
                            isLoading: isLoading,
                            isPause: isPause,
                            onSeekChanged: _changeSeek,
                            onPlayPauseButtonClick: _playAudio,
                            sent: true,
                          ),
                        ),
                        BubbleSpecialOne(
                          text: 'today is a beautiful day',
                          isSender: false,
                          color: Color(0xFF1B97F3),
                          tail: true,
                          textStyle: TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                          ),
                        ),
                        BubbleSpecialOne(
                          text: 'today is a beautiful day',
                          isSender: true,
                          color: Color(0xFFE8E8EE),
                          tail: true,
                          sent: true,
                        ),
                        DateChip(
                          date: new DateTime(now.year, now.month, now.day - 2),
                        ),
                        BubbleSpecialOne(
                          text: 'today is a beautiful days',
                          isSender: false,
                          color: Color(0xFF1B97F3),
                          tail: true,
                          textStyle: TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                          ),
                        ),
                        BubbleSpecialOne(
                          text: 'today is a beautiful day',
                          color: Color(0xFFE8E8EE),
                          tail: true,
                          sent: true,
                          seen: true,
                          delivered: true,
                        ),
                        BubbleSpecialOne(
                          text: 'today is a beautiful day',
                          isSender: false,
                          tail: true,
                          color: Color(0xFF1B97F3),
                          textStyle: TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                          ),
                        ),
                        DateChip(
                          date: new DateTime(now.year, now.month, now.day - 1),
                        ),
                        BubbleSpecialOne(
                          text: 'today is a beautiful day',
                          color: Color(0xFFE8E8EE),
                          seen: true,
                          tail: true,
                        ),
                        BubbleSpecialOne(
                          text: 'today is a beautiful day',
                          isSender: false,
                          tail: true,
                          color: Color(0xFF1B97F3),
                          textStyle: TextStyle(
                            fontSize: 20,
                            color: Colors.black,
                          ),
                        ),
                        BubbleSpecialOne(
                          text: 'today is a beautiful day',
                          tail: true,
                          color: Color(0xFFE8E8EE),
                          sent: true,
                        ),
                        BubbleSpecialOne(
                          text: 'today is a beautiful day',
                          isSender: false,
                          tail: true,
                          color: Color(0xFF1B97F3),
                          textStyle: TextStyle(
                            fontSize: 20,
                            color: Colors.black,
                          ),
                        ),
                        DateChip(
                          date: now,
                        ),
                        BubbleSpecialOne(
                          text: 'today is a beautiful day',
                          isSender: true,
                          color: Color(0xFFE8E8EE),
                          sent: true,
                          tail: true,
                        ),
                        BubbleSpecialOne(
                          text: 'today is a beautiful day',
                          isSender: false,
                          tail: true,
                          color: Color(0xFF1B97F3),
                          textStyle: TextStyle(
                            fontSize: 20,
                            color: Colors.black,
                          ),
                        ),
                        BubbleSpecialOne(
                          text: 'today is a beautiful day',
                          tail: true,
                          color: Color(0xFFE8E8EE),
                          delivered: true,
                        ),
                        BubbleSpecialOne(
                          text: 'today is a beautiful day',
                          color: Color(0xFF1B97F3),
                          tail: true,
                          textStyle:
                              TextStyle(color: Colors.white, fontSize: 16),
                        ),
                        BubbleSpecialOne(
                          text: "today is a beautiful day",
                          color: Color(0xFFE8E8EE),
                          tail: true,
                          isSender: false,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SingleChildScrollView(
              reverse: true,
              child: Container(
                height: MediaQuery.of(context).size.height * 0.08,
                width: MediaQuery.of(context).size.width,
                child: buildBottom(context),
                // height: MediaQuery.of(context).size.height * 0.05,
              ),
            )
          ],
        ),
        // This trailing comma makes auto-formatting nicer for build methods.
      ),
    );
  }

  Widget buildBottom(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          border: Border.all(width: 1.0),
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(40.0), topRight: Radius.circular(40.0))),
      height: MediaQuery.of(context).size.height * 0.5,
      width: MediaQuery.of(context).size.width,
      child: Row(children: [
        Expanded(
            flex: 1,
            child: IconButton(
                onPressed: () {}, icon: Icon(Icons.file_present_outlined))),
        Expanded(
            flex: 1,
            child: IconButton(
                onPressed: () {}, icon: Icon(Icons.camera_alt_outlined))),
        Expanded(
            flex: 1,
            child: IconButton(onPressed: () {}, icon: Icon(Icons.image))),
        Expanded(
            flex: 1,
            child: IconButton(
                onPressed: () {}, icon: Icon(Icons.mic_none_rounded))),
        Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
              child: TextFormField(
                  decoration: InputDecoration(
                      suffixIcon: IconButton(
                          onPressed: () {},
                          icon: Icon(Icons.insert_emoticon_rounded)),
                      border: InputBorder.none,
                      focusedBorder: (OutlineInputBorder(
                          borderRadius:
                              BorderRadius.all(Radius.circular(20.0)))),
                      enabledBorder: (OutlineInputBorder(
                          borderRadius:
                              BorderRadius.all(Radius.circular(20.0)))))),
            )),
        Expanded(
          child: IconButton(onPressed: () {}, icon: Icon(Icons.send)),
          flex: 1,
        )
      ]),
    );
  }
}
//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//         child: Scaffold(
//             body: Column(
//       children: [
//         Row(
//           children: [
//             Expanded(
//                 flex: 1,
//                 child: IconButton(
//                     onPressed: () {}, icon: Icon(Icons.arrow_back_ios))),
//             Expanded(flex: 1, child: Text('')),
//             const Expanded(
//               flex: 5,
//               child: Text(
//                 'Name',
//                 style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20.0),
//                 textAlign: TextAlign.center,
//               ),
//             ),
//             Expanded(
//                 flex: 1,
//                 child: IconButton(
//                   onPressed: () {},
//                   icon: Icon(Icons.call),
//                   iconSize: 24.0,
//                 )),
//             Expanded(
//                 flex: 1,
//                 child: IconButton(
//                     iconSize: 24.0,
//                     onPressed: () {},
//                     icon: Icon(Icons.video_call_rounded)))
//           ],
//         )
//       ],
//     )));
//   }
// }
