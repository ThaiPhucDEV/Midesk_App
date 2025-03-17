import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:midesk/bloc/call/cubit.dart';
import 'package:midesk/bloc/call/state.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_ticket_screen.dart';
import 'package:midesk/utils/my_navigator.dart';
import '../../../bloc/home/home_cubit.dart';
import '../../../bloc/sip/cubit.dart';
import '../../../model/home/contacts/contacts.dart';
import '../../../repositories/firebase_push_token.dart';
import '../../../service/libs/dart_sip/src/mifone_helper.dart';
import '../../../utils/date_common.dart';
import '../../call_out/dialer_phone.dart';

class CallingPage extends StatefulWidget {
  CallingPage(
      {Key? key,
      required this.isCallOut,
      required this.extension,
      this.currCall,
      this.isLaunchedApp = false,
      this.isFromPusher = false,
      this.backScreen = false,
      this.idTicket = '',
      this.durationString = '',
      required String from,
      required this.displayName})
      : super(key: key) {
    print("FROM CALLCB: $from");
    print("CurrlCall CONSTRUCTOR :${currCall}");
  }

  final String displayName;
  final bool isFromPusher;
  final bool isCallOut;
  final bool isLaunchedApp;
  Call? currCall;
  String durationString;
  bool backScreen;
  final String extension;
  final String idTicket;
  static bool isOpening = false;

  @override
  State<CallingPage> createState() => CallingPageState();
}

class AnimationComponent {
  AnimationController controller;
  late Animation colorAnimation;
  late Animation sizeAnimation;
  late Animation<double> opacity;
  double maxSizeAni;

  AnimationComponent({required this.controller, required this.maxSizeAni}) {
    colorAnimation =
        ColorTween(begin: kPrimaryColor, end: Colors.white).animate(controller);
    sizeAnimation =
        Tween<double>(begin: 0, end: maxSizeAni).animate(controller);
    opacity = Tween<double>(begin: 1, end: 0).animate(controller);
  }
}

class CallingPageState extends State<CallingPage>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  static late CallCubit callCubit;
  static bool isOpenTicket = false;
  List<AnimationComponent> components = [];
  String nameContact = '';
  bool isEqualName = false;
  int indexComp = 0;
  static late Timer timer;
  late double maxSizeAni;
  List<DataContacts> listContact = [];

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // TODO: implement didChangeAppLifecycleState
    if (state == AppLifecycleState.detached) {
      callCubit.cancelCall();
    }
  }

  void initDisplayName(String name) async {
    try {
      var value =
          await TicketsCubit.getContactByPhone(widget.extension); //'0362690451'
      if (value != null || (value['data']['data'] as List).isNotEmpty) {
        var data = (value['data']['data'] as List)
            .map((e) => DataContacts.fromJson(e))
            .toList();
        setState(() => nameContact = data.isEmpty ? name : data.first.fullname);
        if (nameContact.trim().contains(widget.extension.trim())) {
          isEqualName = true;
        }
        if (data.length >= 2) listContact = data;
      } else {
        setState(() {
          nameContact = widget.displayName;
          listContact = [];
        });
      }
      MyApp.displayNameDrag = nameContact;
    } catch (e) {
      setState(() {
        nameContact = widget.displayName;
        listContact = [];
      });
    }
  }

  @override
  void initState() {
    // TODO: implement initState

    super.initState();
    maxSizeAni = 300;
    if (!widget.isFromPusher) {
      components = [
        AnimationComponent(
            controller: AnimationController(
                vsync: this,
                duration: const Duration(seconds: 1, milliseconds: 800)),
            maxSizeAni: maxSizeAni),
        AnimationComponent(
            controller: AnimationController(
                vsync: this,
                duration: const Duration(seconds: 1, milliseconds: 800)),
            maxSizeAni: maxSizeAni),
        AnimationComponent(
            controller: AnimationController(
                vsync: this,
                duration: const Duration(seconds: 1, milliseconds: 800)),
            maxSizeAni: maxSizeAni)
      ];
      components[0].controller.addListener(() {
        callCubit.buildWave();
      });
      components[0]
          .controller
          .repeat(period: const Duration(milliseconds: 1800));
      timer = Timer.periodic(const Duration(milliseconds: 600), (timer) {
        ++indexComp;
        if (indexComp == 3) {
          CallingPageState.timer.cancel();
          return;
        }
        try {
          components[indexComp]
              .controller
              .repeat(period: const Duration(milliseconds: 1800));
        } catch (e) {}
      });
    }
    initDisplayName(widget.extension);
    CallingPage.isOpening = true;
    WidgetsBinding.instance.addObserver(this);
    callCubit = context.read<CallCubit>();
    callCubit.disposeWave(data: false);
    callCubit.init(
        backScreen: widget.backScreen,
        durationString: widget.durationString,
        remoteTarget: widget.extension,
        isFromPusher: widget.isFromPusher,
        isCallOut: widget.isCallOut,
        currCall: widget.currCall);
  }

  @override
  void dispose() async {
    CallingPage.isOpening = false;
    CallingPageState.callCubit.disposeWave(); // callCubit.disposeWave();

    // Dispose all animation controllers in the list
    for (var component in components) {
      component.controller
          .dispose(); // Ensure each animation controller is disposed
    }

    components.clear(); // Clear the list to remove references
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;
    bool isBackScreen = widget.backScreen == true;
    return BlocListener<CallCubit, AppCallState>(
        listenWhen: (prev, curr) {
          return curr is AppCallingState;
        },
        listener: (context, state) {
          if (state is AppCallingState) {
            print(
                'callscreen state ${state.callingState}  idticketCall :: ${SocketChat.idTicketCall}');
            if (state.callingState == AppCallingStateEnum.end ||
                state.callingState == AppCallingStateEnum.answer) {
              try {
                for (var e in components) {
                  e.controller.clearListeners();
                  e.controller.dispose();
                }
              } catch (e) {}
              if (state.callingState == AppCallingStateEnum.end) {}
            }
            if (state.callingState == AppCallingStateEnum.failed) {
              // if (widget.isCallOut) {
              //   Navigator.pop(context);
              // }
            }
          }
        },
        child: Scaffold(
            resizeToAvoidBottomInset: false,
            backgroundColor: kPrimaryColor,
            body: PopScope(
                canPop: false,
                child: Stack(children: [
                  Container(
                    width: screenWidth,
                    height: screenHeight,
                    decoration: const BoxDecoration(
                        gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [kThemeColor, kMainColor],
                    )),
                  ),
                  Padding(
                      padding: const EdgeInsets.all(12),
                      child: Stack(alignment: Alignment.topCenter, children: [
                        BlocBuilder<CallCubit, AppCallState>(
                          builder: (context, state) {
                            if (state is BuildWaveState) {
                              return Container(
                                margin: const EdgeInsets.only(top: (10)),
                                child: SizedBox(
                                  width: maxSizeAni,
                                  height: maxSizeAni,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      FadeTransition(
                                        opacity: components[0].opacity,
                                        child: Container(
                                          height:
                                              components[0].sizeAnimation.value,
                                          width:
                                              components[0].sizeAnimation.value,
                                          decoration: BoxDecoration(
                                              color: components[0]
                                                  .colorAnimation
                                                  .value,
                                              shape: BoxShape.circle),
                                        ),
                                      ),
                                      FadeTransition(
                                        opacity: components[1].opacity,
                                        child: Container(
                                          height:
                                              components[1].sizeAnimation.value,
                                          width:
                                              components[1].sizeAnimation.value,
                                          decoration: BoxDecoration(
                                              color: components[1]
                                                  .colorAnimation
                                                  .value,
                                              shape: BoxShape.circle),
                                        ),
                                      ),
                                      FadeTransition(
                                        opacity: components[2].opacity,
                                        child: Container(
                                          height:
                                              components[2].sizeAnimation.value,
                                          width:
                                              components[2].sizeAnimation.value,
                                          decoration: BoxDecoration(
                                              color: components[2]
                                                  .colorAnimation
                                                  .value,
                                              shape: BoxShape.circle),
                                        ),
                                      ),
                                      Container(
                                        width: (150),
                                        height: (150),
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(300)),
                                        ),
                                        child: const Icon(
                                          Icons.person,
                                          size: (80),
                                          color: Color.fromARGB(
                                              255, 196, 196, 196),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            } else if (state is AppCallingState) {
                              if (state.callingState ==
                                  AppCallingStateEnum.answer) {
                                for (var e in components) {
                                  e.controller.clearListeners();
                                }
                              }
                              return Container(
                                margin: const EdgeInsets.only(top: (48)),
                                child: SizedBox(
                                  width: maxSizeAni,
                                  height: maxSizeAni,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Container(
                                        width: (150),
                                        height: (150),
                                        decoration: const BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.all(
                                                Radius.circular(100))),
                                        child: const Icon(
                                          Icons.person,
                                          size: (80),
                                          color: Color.fromARGB(
                                              255, 196, 196, 196),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            } else {
                              return Container(
                                margin: const EdgeInsets.only(top: (48)),
                                child: SizedBox(
                                  width: maxSizeAni,
                                  height: maxSizeAni,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Container(
                                        width: (150),
                                        height: (150),
                                        decoration: const BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.all(
                                                Radius.circular(100))),
                                        child: const Icon(
                                          Icons.person,
                                          size: (80),
                                          color: Color.fromARGB(
                                              255, 196, 196, 196),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                        Column(mainAxisSize: MainAxisSize.max, children: [
                          SizedBox(height: widget.isCallOut ? 250 : 280), //258
                          Text(isEqualName == false ? nameContact : '',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: (24),
                                  fontWeight: FontWeight.bold)),
                          Text(widget.extension,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: (18),
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          BlocBuilder<CallCubit, AppCallState>(
                            buildWhen: (prev, curr) {
                              return curr is TimerSate;
                            },
                            builder: (context, state) {
                              if (state is TimerSate) {
                                return buildDuration(
                                    context, state.durationString);
                              }
                              return buildDuration(
                                context,
                                (widget.isCallOut)
                                    ? "Calling"
                                    : "Incoming call",
                              );
                            },
                          ),
                          Column(children: [
                            if (listContact.isNotEmpty)
                              Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  child: Text(
                                      translation(context)
                                          .listContactSamplePhone,
                                      style: const TextStyle(
                                          color: Colors.white))),
                            (listContact.isNotEmpty)
                                ? Container(
                                    constraints: const BoxConstraints(
                                        maxHeight: 110,
                                        minHeight: 100,
                                        maxWidth: 260,
                                        minWidth: 260),
                                    decoration: BoxDecoration(
                                        color: Colors.grey.withOpacity(0.8),
                                        borderRadius:
                                            BorderRadius.circular(14)),
                                    padding: const EdgeInsets.all(10),
                                    alignment: Alignment.topCenter,
                                    child: ListView(
                                        padding: EdgeInsets.zero,
                                        children: [
                                          for (var item in listContact)
                                            buildItem(
                                                name: item.fullname,
                                                email: item.email,
                                                date:
                                                    DateCommon.convertTimeToDMY(
                                                        item.datecreate),
                                                phone: item.phone)
                                        ]))
                                : const SizedBox(height: 110)
                          ]),
                          BlocBuilder<CallCubit, AppCallState>(
                              buildWhen: (prev, curr) {
                            return curr is AppCallingState;
                          }, builder: (context, state) {
                            if (state is AppCallingState) {
                              return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: (30), vertical: 14),
                                  child: buildOptionAction(
                                      context, state.callingState));
                            } else {
                              return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: (30), vertical: 10),
                                  child: buildOptionAction(
                                      context,
                                      (widget.isCallOut)
                                          ? AppCallingStateEnum.callOut
                                          : AppCallingStateEnum.incoming));
                            }
                          }),
                          const Spacer(),
                          BlocBuilder<CallCubit, AppCallState>(
                              buildWhen: (prev, curr) {
                            return curr is AppCallingState ||
                                curr is DisableHangupButton;
                          }, builder: (context, state) {
                            if (state is AppCallingState) {
                              print("AppCallingState");
                              return buildAnswerDecline(
                                  context, state.callingState);
                            } else {
                              print("hong biet");
                              return buildAnswerDecline(
                                  context,
                                  widget.isCallOut
                                      ? AppCallingStateEnum.callOut
                                      : AppCallingStateEnum.incoming);
                            }
                          }),
                          const SizedBox(height: 36)
                        ])
                      ])),
                  if (isBackScreen)
                    Positioned(
                        top: 60,
                        left: 10,
                        child: GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                              SipCubit.listContextTransfer.remove(1);
                              BlocProvider.of<HomeCubit>(context)
                                  .showDragCall('show');
                            },
                            child: const Row(children: [
                              Icon(Icons.arrow_back_ios_new,
                                  color: kWhiteColor),
                              Text("Trở về",
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 18))
                            ])))
                ]))));
  }

  Widget buildItem(
      {String name = 'Do ngoc hoang han',
      String email = 'hando009239@gmail.com',
      String phone = '09093238231',
      String date = '09-09-2992'}) {
    return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(name,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(email,
                        style: const TextStyle(
                            fontSize: 12.0, color: Colors.grey)),
                    Text(phone,
                        style:
                            const TextStyle(fontSize: 12.0, color: Colors.grey))
                  ])),
              Text(date,
                  style: const TextStyle(fontSize: 10.0, color: Colors.grey))
            ])));
  }

  Widget buildDuration(BuildContext context, String stringDuration) {
    return Text(
      stringDuration,
      style: const TextStyle(color: Colors.white, fontSize: (20)),
    );
  }

  Widget buildOptionAction(
      BuildContext context, AppCallingStateEnum stateCalling) {
    bool isAnswerCall = stateCalling == AppCallingStateEnum.answer ||
        stateCalling == AppCallingStateEnum.disableButton;
    return (isAnswerCall || widget.isCallOut)
        ? BlocBuilder<CallCubit, AppCallState>(buildWhen: (prev, curr) {
            return curr is BuildOptionCallState;
          }, builder: (context, state) {
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () {
                            // if (SipCubit.currentCallState == CallStateEnum.STREAM || SipCubit.lengthPhone <= 4) {
                            //   return;
                            // }
                            SipCubit.listContextKeyboard.add(2);
                            MyNavigator.pushScreen(
                                context,
                                const DialerPhone(
                                    keyboard: StateKeyboard.Keyboard));
                          },
                          child: buildButtonAction(
                            context,
                            Icons.dialpad,
                            "Keyboard",
                            false,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                            onTap: () {
                              if (SipCubit.currentCallState !=
                                  CallStateEnum.PROGRESS)
                                callCubit.toggleHold();
                            },
                            child: buildButtonAction(context, Icons.pause,
                                "Hold", callCubit.isHold)),
                        const Spacer(),
                        GestureDetector(
                            onTap: () {
                              callCubit.toggleMute();
                            },
                            child: buildButtonAction(
                                context,
                                Icons.keyboard_voice_outlined,
                                "Mute",
                                callCubit.isMute))
                      ]),
                  const SizedBox(height: 24),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    GestureDetector(
                        onTap: () {
                          //handle case extension call extension
                          // if (SipCubit.lengthPhone > 4 && SipCubit.currentCallState == CallStateEnum.CONFIRMED ||
                          //     (SipCubit.lengthPhone > 4 && SipCubit.currentCallState != CallStateEnum.STREAM))
                          {
                            SipCubit.listContextTransfer.add(2);
                            print(
                                'open of show dialog ${SipCubit.listContextTransfer}');
                            showDialog(
                                    context: context,
                                    builder: (context) =>
                                        DialogTransfer(callCubit: callCubit))
                                .then((value) {
                              var dd = SipCubit.listContextTransfer;
                              dd.remove(2);
                              print('pop of show dialog $dd');
                            });
                          }
                        },
                        child: buildButtonAction(
                            context, Icons.phone_forwarded, "Transfer", false)),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => callCubit.toggleSpeaker(),
                      child: buildButtonAction(context, Icons.volume_up,
                          "Speaker", callCubit.isEnableSpeaker),
                    ),
                    const Spacer(),
                    const SizedBox(width: (65), height: (65))
                  ])
                ]);
          })
        : Container();
  }

  Widget buildButtonAction(BuildContext context, IconData iconData,
      String actionName, bool isTapped) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: (65),
          height: (65),
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
              color: (isTapped) ? Colors.white : Colors.white24,
              borderRadius: const BorderRadius.all(Radius.circular(50))),
          child: Icon(
            iconData,
            color: isTapped ? Colors.black : Colors.white,
          ),
        ),
        Text(
          actionName,
          style: const TextStyle(color: Colors.white, fontSize: (12)),
        )
      ],
    );
  }

  Widget buildAnswerDecline(
      BuildContext context, AppCallingStateEnum stateCalling) {
    double size = 65;
    print("buildAnswerDecline: $stateCalling");
    if (stateCalling == AppCallingStateEnum.disableButton) {
      Fluttertoast.showToast(
          msg: "Handling...",
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          timeInSecForIosWeb: 1,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 20.0);
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ///
        GestureDetector(
          onTap: () {
            if (stateCalling == AppCallingStateEnum.disableButton) {
              print("disable button");
              return;
            }
            if (stateCalling == AppCallingStateEnum.incoming) {
              callCubit.declineCall();
            } else {
              // CallingPageState.isOpenTicket = false;
              callCubit.cancelCall();
            }
          },
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
                color: (stateCalling == AppCallingStateEnum.disableButton)
                    ? Colors.red[200]
                    : Colors.red[700],
                borderRadius: const BorderRadius.all(Radius.circular(100))),
            child: const Icon(
              Icons.call_end,
              color: Colors.white,
              size: (30),
            ),
          ),
        ),
        if (stateCalling == AppCallingStateEnum.incoming &&
                !widget.isFromPusher ||
            (widget.isLaunchedApp &&
                stateCalling == AppCallingStateEnum.incoming))
          GestureDetector(
            onTap: () {
              callCubit.acceptCall();
            },
            child: Container(
              margin: const EdgeInsets.only(left: (50)),
              width: size,
              height: size,
              decoration: const BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.all(Radius.circular(100))),
              child: const Icon(
                Icons.phone,
                color: Colors.white,
                size: 30,
              ),
            ),
          )
      ],
    );
  }
}

class DialogTransfer extends StatefulWidget {
  const DialogTransfer({Key? key, required this.callCubit}) : super(key: key);
  final CallCubit callCubit;
  @override
  State<DialogTransfer> createState() => _DialogTransferState();
}

class _DialogTransferState extends State<DialogTransfer> {
  TextEditingController searchTransfer = TextEditingController();
  List<dynamic> listExtension = [];
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    searchTransfer.clear();
    getListExtension();
  }

  void getListExtension({String search = ''}) {
    FirebaseTokenRepository().fetchListExtension(search: search).then((value) {
      setState(() => listExtension = value['data']['data']);
      print("Extentionss $listExtension");
    }).onError((error, stackTrace) {
      print("getListExtension onError:: $error");
      setState(() => listExtension = []);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
        actionsAlignment: MainAxisAlignment.spaceAround,
        actions: [
          OutlinedButton(
              style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          OutlinedButton(
              onPressed: () {
                SipCubit.listContextTransfer.add(3);
                // MyNavigator.pushScreen(context, DialerPhone(keyboard: StateKeyboard.Transfer));
                Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                DialerPhone(keyboard: StateKeyboard.Transfer)))
                    .then((value) {
                  var dd = SipCubit.listContextTransfer;
                  dd.remove(3);
                });
              },
              style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
              child: const Icon(
                Icons.dialpad,
                color: Colors.white,
              )),
        ],
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20))),
        title: const Center(child: Text("Transfer")),
        content: StatefulBuilder(
          builder: (context, setState) =>
              Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
                height: 40,
                child: TextFormField(
                    controller: searchTransfer,
                    onFieldSubmitted: (value) =>
                        getListExtension(search: value),
                    decoration: InputDecoration(
                        prefixIcon: IconButton(
                          splashRadius: 24,
                          icon: const Icon(Icons.search, size: 18),
                          onPressed: () =>
                              getListExtension(search: searchTransfer.text),
                        ),
                        hintText: translation(context).search,
                        // isDense: true,
                        contentPadding: const EdgeInsets.only(left: 10),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(width: 0.5))))),
            const SizedBox(height: 10),
            SizedBox(
                height: 200,
                width: 250,
                child: listExtension.isEmpty
                    ? Center(
                        child: Text(translation(context).emptyData,
                            style: const TextStyle(
                                color: kGreyText, fontSize: 14)))
                    : ListView(children: [
                        for (var index in listExtension)
                          GestureDetector(
                              onTap: () {
                                print("extension:: ");
                                widget.callCubit
                                    .referCall('${index['extension']}');
                                Navigator.pop(context);
                              },
                              child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 8),
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(width: 0.2)),
                                  height: 40.0,
                                  child: Row(children: [
                                    Expanded(
                                        flex: 2,
                                        child: Text("\t${index['username']}",
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 2)),
                                    Expanded(
                                        child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                          Expanded(
                                              child: Text(index['extension'],
                                                  textAlign: TextAlign.end,
                                                  overflow:
                                                      TextOverflow.ellipsis)),
                                          const SizedBox(width: 6),
                                          const Icon(Icons.call,
                                              color: Colors.green)
                                        ]))
                                  ])))
                      ]))
          ]),
        ));
  }
}
