// ignore_for_file: camel_case_types

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/contact_bloc/cubit/contact_cubit.dart';
import 'package:midesk/libs/src_action_sheets/bottom_sheet_action.dart';
import 'package:midesk/libs/src_action_sheets/cancel_action.dart';
import 'package:midesk/model/home/contacts/contact.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
import 'package:midesk/screen/navigation/Argument/agrument.dart';
import 'package:midesk/service/context_service.dart';
import 'package:midesk/utils/date_common.dart';
import 'package:mifone_sdk_flutter/mifone_sdk_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../libs/src_action_sheets/bottom_sheet_alert.dart';
import '../../../../utils/app_string.dart';
import '../../../navigation/router.dart';

enum typeScreen { fromTicket, fromChat }

typedef ButtonCallback = void Function();

// ignore: must_be_immutable
class ScreenProfile extends StatefulWidget {
  ScreenProfile({Key? key, required this.contact, required this.type})
      : super(key: key);
  Contact contact;
  typeScreen type;

  @override
  State<ScreenProfile> createState() => _ScreenProfileState();
}

class _ScreenProfileState extends State<ScreenProfile> {
  ButtonCallback? buttonCallback;

  TextEditingController companyController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController positionController = TextEditingController();
  TextEditingController facebookController = TextEditingController();
  TextEditingController zaloController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController relationshipController = TextEditingController();
  TextEditingController groupController = TextEditingController();
  TextEditingController tagController = TextEditingController();
  TextEditingController ownerController = TextEditingController();
  String? receivedMsg;
  String? receivedState;
  BuildContext? mContext;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    ContextService.init(context);
    //helper!.addSipUaHelperListener(this);
    //initialSIPVoip();
    companyController.text =
        widget.contact.getCustomer.map((e) => (e.fullname)).join(", ");
    positionController.text = widget.contact.position;
    phoneController.text = widget.contact.phone.join(", ");
    emailController.text = widget.contact.email.map((e) => (e)).join(", ");
    facebookController.text = widget.contact.facebookName;
    zaloController.text = widget.contact.zaloName;
    addressController.text = widget.contact.address;
    relationshipController.text = widget.contact.relationTitle;
    groupController.text = widget.contact.groupTitle;
    tagController.text =
        widget.contact.getAllTag.map((e) => (e.name)).join(", ");
    ownerController.text =
        widget.contact.getAssginAgent.map((e) => (e.fullname)).toString();
  }

  void setButtonCallback(ButtonCallback callback) {
    buttonCallback = callback;
  }

  void handleButton() {
    if (buttonCallback != null) {
      buttonCallback!();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ContactsCubit, ContactsState>(
      builder: (context, state) {
        return Scaffold(
          appBar: widget.type == typeScreen.fromChat
              ? AppBar(
                  actions: const [
                    // PopupMenuButton<int>(
                    //   itemBuilder: (context) => [
                    //     const PopupMenuItem(
                    //       value: 1,
                    //       child: Text(
                    //         "Edit",
                    //         style: TextStyle(
                    //             color: Colors.black,
                    //             fontWeight: FontWeight.w500),
                    //       ),
                    //     ),
                    //   ],
                    //   onSelected: (int menu) {
                    //     if (menu == 1) {
                    //       BlocProvider.of<ContactsCubit>(context)
                    //           .isEdit(state.isEdit);
                    //     }
                    //     // else if (menu == 2) {
                    //     //   Navigator.of(context).push(
                    //     //       CupertinoPageRoute(builder: (context) => TicketPage()));
                    //     // } else if (menu == 3) {
                    //     //   _buildActionPriority(context, 'Leave Conversation',
                    //     //       _buildItemPriority(context, priority, colorPri));
                    //     // }
                    //   },
                    //   icon: const Icon(
                    //     Icons.more_vert_rounded,
                    //     color: Colors.white,
                    //   ),
                    //   offset: const Offset(40, 50.0),
                    // )
                    IconButton(
                      onPressed: null,
                      icon: Icon(null),
                    )
                  ],
                  elevation: 0,
                  backgroundColor: kThemeApp,
                  title: const Text(
                    'Information Contact',
                    style: TextStyle(fontSize: 18.0),
                  ),
                  centerTitle: true,
                )
              : null,
          body: SingleChildScrollView(
            child: _buildBody(context, state),
          ),
        );
      },
    );
  }

  itemTags(String title, dynamic color, ContactsState state) {
    return IntrinsicWidth(
      child: GestureDetector(
        onTap: () {},
        child: Container(
            decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.all(Radius.circular(12.0))),
            padding:
                const EdgeInsets.symmetric(vertical: 2.0, horizontal: 10.0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: kWhiteColor),
                  ),
                ),
                if (state.isEdit == true)
                  const Icon(Icons.highlight_remove_outlined,
                      size: 15, color: kWhiteColor)
              ],
            )),
      ),
    );
  }

  _buildBody(BuildContext context, ContactsState state) {
    var dataCompany = widget.contact.getCustomer
        .map((e) => Text(e.fullname.toString()))
        .toList();
    //map data to widget
    var itemPhone = widget.contact.phone
        .map((e) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 3.0),
            child: _buildItemPhone(context, number: e)))
        .toList();
    var itemEmail = widget.contact.email
        .map((e) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 3.0),
            child: Text(e)))
        .toList();
    var itemOwner = widget.contact.getAssginAgent
        .map((e) => Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 2.0, horizontal: 3.0),
              child: itemTags(e.fullname, Colors.green, state),
            ))
        .toList();
    var itemTag = widget.contact.getAllTag
        .map<Widget>((e) => Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 2.0, horizontal: 3.0),
              child: itemTags(e.name, e.color.HextoColor(), state),
            ))
        .toList();

    return Container(
      padding: const EdgeInsets.all(15.0),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.only(top: 20.0, bottom: 20.0),
          child: const CircleAvatar(
            radius: 40.0,
            backgroundImage: AssetImage('assets/images/userunknow.png'),
          ),
        ),
        Text(
          widget.contact.fullname,
          style: TextStyle(fontSize: textLarge, fontWeight: FontWeight.w500),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [...itemEmail],
        ),
        const SizedBox(height: 5),
        InkWell(
          onTap: () {
            if (widget.contact.email.isEmpty && widget.contact.phone.isEmpty ||
                widget.contact.phone.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(20.0))),
                  content: Text(
                      'Email and Phone is empty, please choose another contact!')));
            } else {
              ArgNewTicket data = ArgNewTicket(
                  newContact: widget.contact,
                  newScreen: NewScreen.ticketprofile);
              Navigator.pushNamed(context, RoutePaths.screen_createTicket,
                  arguments: data);
            }
          },
          child: (state.isEdit == false)
              ? Container(
                  decoration: BoxDecoration(
                      color: kDarkTurquoiseColor,
                      borderRadius: BorderRadius.circular(5)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Image.asset(
                      'assets/images/ticketplus.png',
                      height: 30,
                    ),
                  ),
                )
              : const SizedBox(),
        ),
        const SizedBox(height: 15),
        // _buildItem(
        //     AppString.textName + ":",
        //     Text(
        //       widget.contact.fullname.toString(),
        //       style: TextStyle(fontWeight: FontWeight.w500),
        //     )),
        dataCompany.isNotEmpty
            ? _buildItem(
                '${AppString.textCompany}:',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [...dataCompany],
                ),
                dialogEdit(context,
                    title: AppString.textCompany,
                    controller: companyController,
                    submit: () {}),
                state)
            : _buildItem(
                '${AppString.textCompany}:',
                const Text(AppString.textUnknow),
                dialogEdit(context,
                    title: AppString.textCompany,
                    controller: companyController,
                    submit: () {}),
                state),
        _buildItem(
            '${AppString.textPosition}:',
            Text('${widget.contact.position} '),
            dialogEdit(context,
                title: AppString.textPosition,
                controller: positionController,
                submit: () {}),
            state),
        _buildItem(
            AppString.textPhone + ':',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [...itemPhone],
            ),
            dialogEdit(context,
                title: AppString.textPhone,
                controller: phoneController,
                submit: () {}),
            state),
        _buildItem(
            '${AppString.textEmail}:',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [...itemEmail],
            ),
            dialogEdit(context,
                title: AppString.textEmail,
                controller: emailController,
                submit: () {}),
            state),
        _buildItem(
            '${AppString.textFacebook}:',
            Text(
              widget.contact.facebookName.toString(),
            ),
            dialogEdit(context,
                title: AppString.textFacebook,
                controller: facebookController,
                submit: () {}),
            state),
        _buildItem(
            '${AppString.textZalo}:',
            Text(
              widget.contact.zaloName.toString(),
            ),
            dialogEdit(context,
                title: AppString.textZalo,
                controller: zaloController,
                submit: () {}),
            state),
        _buildItem(
            "${AppString.textAddress}:",
            Text(widget.contact.address.toString()),
            dialogEdit(context,
                title: AppString.textAddress,
                controller: addressController,
                submit: () {}),
            state),
        if (widget.contact.relationTitle != "")
          _buildItem(
              '${AppString.textRelationship}:',
              Wrap(children: [
                itemTags('${widget.contact.relationTitle} ',
                    widget.contact.relationColor.HextoColor(), state)
              ]),
              Container(),
              state
              // DialogEdit(context,
              //     title: AppString.textRelationship,
              //     controller: RelationshipController,
              //
              //     ok: null)
              ),
        if (widget.contact.groupTitle != "")
          _buildItem(
              '${AppString.textGroup} :',
              Wrap(children: [
                _buildItemGroup('${widget.contact.groupTitle} ',
                    widget.contact.groupColor.HextoColor(), state, onData: () {
                  print('print haha');
                })
              ]),
              Container(),
              state
              // DialogEdit(context,
              //     title: AppString.textGroup,
              //     controller: GroupController,
              //
              //     ok: null)
              ),
        _buildItem(
            '${AppString.textTag}:',
            Wrap(
              children: [...itemTag],
            ),
            Container(),
            state
            // DialogEdit(context,
            //     title: AppString.textTag,
            //     controller: TagController,
            //
            //     ok: null)
            ),
        _buildItem(
            '${AppString.textOwner}:',
            Wrap(
              children: [...itemOwner],
            ),
            const SizedBox(),
            state),
        _buildItem(
            AppString.textCreatedTime,
            Text(DateCommon.convertTimeStampToHumanDate(
                widget.contact.dateCreate)),
            dialogEdit(context,
                title: AppString.textCreatedTime, controller: null, submit: () {
              null;
            }),
            state),
        _buildItem(
            AppString.textCreatedBy,
            Text(widget.contact.createByUpdate),
            dialogEdit(context,
                title: AppString.textCreatedBy, controller: null, submit: () {
              null;
            }),
            state),
      ]),
    );
  }

  _buildItemGroup(dynamic title, var color, ContactsState state,
      {required Function onData}) {
    return IntrinsicWidth(
      child: GestureDetector(
        onTap: () => onData(),
        child: Container(
          decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.all(Radius.circular(12.0))),
          padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 10.0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title.toString(),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: kWhiteColor),
                ),
              ),
              state.isEdit == false
                  ? const SizedBox()
                  : const Icon(Icons.highlight_remove_sharp,
                      size: 15, color: kWhiteColor)
            ],
          ),
        ),
      ),
    );
  }

  _buildItemPhone(BuildContext context, {required String number}) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2.0),
        child: Row(
          children: [
            Text(
              number,
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(width: 4),
            ElevatedButton(
              onPressed: () {
                // customSnackBar(context,number);
                if (!isValidPhoneNumber(number)) {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: const Text('Error'),
                        content: const Text('Incorrect phone number'),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            child: const Text('OK'),
                          ),
                        ],
                      );
                    },
                  );
                } else {
                  customSnackBar(context, number);
                }
              },
              style: ButtonStyle(
                shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
                backgroundColor: MaterialStateProperty.all<Color>(Colors.green),
                minimumSize: MaterialStateProperty.all(const Size(10, 30)),
                padding: MaterialStateProperty.all(const EdgeInsets.all(10)),
                textStyle:
                    MaterialStateProperty.all(const TextStyle(fontSize: 16)),
              ),
              child: const Icon(
                Icons.call,
                color: Colors.white,
                size: 13,
              ),
            ),
          ],
        )
        // Row(
        //   children: [
        //     Expanded(
        //       child: Text(
        //         number,
        //         style: const TextStyle(fontSize: 13.0),
        //         overflow: TextOverflow.ellipsis,
        //       ),
        //     ),
        //     Expanded(
        //       child:
        //       Row(
        //         children: [
        //           Padding(
        //               padding: const EdgeInsets.only(left: 0.0, right: 8.0),
        //               child:
        //                   // InkWell(
        //                   //   child: const Icon(
        //                   //     Icons.phone,
        //                   //     size: 15.0,
        //                   //   ),
        //                   //   onTap: () {
        //                   //     customSnackBar(context,number);
        //                   //   },
        //                   // ),
        //                   ElevatedButton(
        //                 onPressed: () {
        //                   // Action to perform when the button is pressed
        //                 },
        //                 style: ElevatedButton.styleFrom(
        //                   shape: const CircleBorder(),
        //                   //padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
        //                   primary: Colors.green,
        //                 ),
        //                 child: const Icon(
        //                   Icons.call,
        //                   color: Colors.white,
        //                   size: 18,
        //                 ),
        //               )),
        //         ],
        //       ),
        //     )
        //   ],
        // ),
        );
  }

  _buildItem(
      String title, Widget? widget, Widget widget2, ContactsState state) {
    return Container(
      padding: const EdgeInsets.all(10.0),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
            flex: 2,
            child: Text(title.toString(),
                style: const TextStyle(fontWeight: FontWeight.bold))),
        Expanded(
            flex: 4,
            child: Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                    padding: const EdgeInsets.only(left: 15.0),
                    child: widget ?? const Text('-')))),
        Expanded(
            flex: 1, child: state.isEdit == true ? widget2 : const Text(''))
      ]),
    );
  }

  dialogEdit(BuildContext context,
      {required title, required controller, required Function submit}) {
    return GestureDetector(
      onTap: () => showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: kF4F4F4,
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20))),
              insetPadding: const EdgeInsets.only(
                  top: 10, bottom: 10, left: 10, right: 10),
              title: Text(title),
              content: TextFormField(
                maxLines: 6,
                controller: controller,
                autofocus: true,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  fillColor: kWhiteColor,
                  filled: true,
                ),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 15, right: 25),
                  child: GestureDetector(
                    onTap: () async {
                      Navigator.pop(context);
                    },
                    child: Text(
                      AppString.textCancel.toUpperCase(),
                      style: TextStyle(
                          color: kBlueColor,
                          fontWeight: FontWeight.bold,
                          fontSize: textSmall),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 25, bottom: 15),
                  child: GestureDetector(
                    onTap: () async {
                      submit;
                      // Navigator.pop(context);
                    },
                    child: Text(
                      AppString.textOk,
                      style: TextStyle(
                          color: kBlueColor,
                          fontWeight: FontWeight.bold,
                          fontSize: textSmall),
                    ),
                  ),
                )
              ],
            );
          }),
      child: const Icon(
        Icons.edit,
        size: 15,
        color: k9E9E9E,
      ),
    );
  }

  customSnackBar(BuildContext context, String? phone) {
    print('\n==============================================\n');
    print(phone);
    showAdaptiveActionSheet(
      context: context,
      title: Text(
        'Would you like to call the ($phone)',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 16.0, color: Colors.black),
      ),
      androidBorderRadius: 30,
      actions: <BottomSheetAction>[
        BottomSheetAction(
            title: const Text(
              'Call by phone',
              style: TextStyle(color: Colors.blue, fontSize: 18),
            ),
            onPressed: (context) async {
              final url = 'tel:$phone';
              if (await canLaunch(url)) {
                await launch(url);
              } else {
                throw 'Không thể gọi số điện thoại $url';
              }
            }),
        BottomSheetAction(
            title: const Text(
              'Call by MiDesk',
              style: TextStyle(color: Colors.blue, fontSize: 18),
            ),
            onPressed: (context) {
              Navigator.of(context).pop();
              _handleCall(phone!);
            }),
      ],
      cancelAction: CancelAction(title: const Text('Cancel')),
    );
  }

  _handleCall(String phone) {
    MifoneSdkFlutter.instance.makeCall('0768673001');
    Navigator.push(
        context,
        CupertinoPageRoute(
          builder: (context) => const CallScreenWidget(),
        ));
  }

  bool isValidPhoneNumber(String phoneNumber) {
    return RegExp(r'^\d{10,11}$').hasMatch(phoneNumber);
  }
}
