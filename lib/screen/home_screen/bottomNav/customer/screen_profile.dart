// ignore_for_file: camel_case_typ
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:lottie/lottie.dart';
import 'package:midesk/accessories/size/size.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/contact_bloc/cubit/contact_cubit.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/libs/src_action_sheets/bottom_sheet_action.dart';
import 'package:midesk/libs/src_action_sheets/cancel_action.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
import 'package:midesk/screen/navigation/Argument/agrument.dart';
import 'package:midesk/service/mifone_service.dart';
import 'package:midesk/utils/date_common.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../lang/l10n/language_constant.dart';
import '../../../../libs/src_action_sheets/bottom_sheet_alert.dart';
import '../../../../utils/app_string.dart';
import '../../../navigation/router.dart';
import '../ticket/component/shimmer.dart';
import 'item_customer/item_sms.dart';
import 'item_customer/item_zns.dart';

enum typeScreen { fromTicket, fromChat }

enum typeContact { fromChat, fromMain }

typedef ButtonCallback = void Function();

// ignore: must_be_immutable
class ScreenProfile extends StatefulWidget {
  ScreenProfile(
      {Key? key,
      // required this.contact,
      required this.type,
      required this.tContact,
      required this.idKey,
      required this.id,
      required this.image})
      : super(key: key);
  // Contact contact;
  typeScreen type;
  typeContact tContact;
  String image;
  int id;
  String idKey;
  @override
  State<ScreenProfile> createState() => _ScreenProfileState();
}

class _ScreenProfileState extends State<ScreenProfile> {
  ButtonCallback? buttonCallback;

  final companyController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final positionController = TextEditingController();
  final facebookController = TextEditingController();
  final zaloController = TextEditingController();
  final addressController = TextEditingController();
  final relationshipController = TextEditingController();
  final groupController = TextEditingController();
  final tagController = TextEditingController();
  final ownerController = TextEditingController();
  final nameCompanyCtroller = TextEditingController();
  final emailCompanyCtroller = TextEditingController();
  final phoneCompanyCtroller = TextEditingController();
  final addressCompanyCtroller = TextEditingController();

  ///SMS

  var personReceiverController = TextEditingController();
  var phoneNumberController = TextEditingController();
  var contentController = TextEditingController();

  final _formkey = GlobalKey<FormState>();
  String? receivedMsg;
  String? receivedState;
  BuildContext? mContext;
  late ContactsCubit cubit;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    cubit = context.read<ContactsCubit>();
    cubit.getApiDropdown();
    cubit.getRelationships();
    cubit.getOwners();
    cubit.getTags();
    cubit.getGroup();
    cubit.fetchDetailContacts(
        id: widget.id, idKey: widget.idKey, type: widget.tContact);
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    cubit.resetTextFields();
  }

  void setButtonCallback(ButtonCallback callback) {
    buttonCallback = callback;
  }

  void handleButton() {
    if (buttonCallback != null) {
      buttonCallback!();
    }
  }

  final _numberOnlyRegex = RegExp(r'^[0-9]+$');

  bool containsNonNumeric(String text) {
    return !_numberOnlyRegex.hasMatch(text);
  }

  String getAlert(String data) {
    switch (data) {
      case "Successfully" || "Successfully!":
        return translation(context).success;
      case "Create Failed":
        return translation(context).fail;
      case "Failed":
        return translation(context).fail;
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ContactsCubit, ContactsState>(
      listener: (context, state) {
        if (state.status == StateContact.actionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              padding: EdgeInsets.all(4.0),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0)),
              content: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Lottie.asset('assets/lottie/checked.json',
                      animate: true, height: 45.0, width: 45.0),
                  Text(getAlert(state.message))
                ],
              ),
              behavior: SnackBarBehavior.floating,
              backgroundColor: kThemeApp));
        }
        if (state.status == StateContact.actionFailure) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0)),
              padding: EdgeInsets.all(4.0),
              content: Text(getAlert(state.message)),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.red));
        }
      },
      builder: (context, state) {
        if (state.status == StateContact.loading) {
          return LoadingShimmer.loadingShimmer(
              type: TypeLoading.profileContact, typeScr: widget.type);
        }
        if (state.status == StateContact.failure) {
          return Center(
            child: Text('${getAlert(state.message)},Try again!'),
          );
        }
        companyController.text =
            state.contact.getCustomer.map((e) => (e.fullname)).join(", ");
        positionController.text = state.contact.position;
        phoneController.text = state.contact.phone.join(", ");
        emailController.text = state.contact.email.map((e) => (e)).join(", ");
        facebookController.text = state.contact.facebookName;
        zaloController.text = state.contact.zaloName;
        addressController.text = state.contact.address;
        relationshipController.text = state.contact.relationTitle;
        groupController.text = state.contact.groupTitle;
        tagController.text =
            state.contact.getAllTag.map((e) => (e.name)).join(", ");
        ownerController.text =
            state.contact.getAssginAgent.map((e) => (e.fullname)).toString();
        return Scaffold(
          appBar: widget.type == typeScreen.fromChat
              ? AppBar(
                  actions: [
                    PopupMenuButton<int>(
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 1,
                          child: Text(
                            state.isEdit ? "Unedit" : "Edit",
                            style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                      onSelected: (int menu) {
                        if (menu == 1) {
                          cubit.isEdit(state.isEdit);
                        }
                        // else if (menu == 2) {
                        //   Navigator.of(context).push(
                        //       CupertinoPageRoute(builder: (context) => TicketPage()));
                        // } else if (menu == 3) {
                        //   _buildActionPriority(context, 'Leave Conversation',
                        //       _buildItemPriority(context, priority, colorPri));
                        // }
                      },
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        color: Colors.white,
                      ),
                      offset: const Offset(40, 50.0),
                    )
                    // IconButton(
                    //   onPressed: null,
                    //   icon: Icon(null),
                    // )
                  ],
                  elevation: 0,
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

  itemTags(String title, dynamic color, ContactsState state, String titleItem,
      {int? id}) {
    return GestureDetector(
      child: IntrinsicWidth(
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
                  GestureDetector(
                    onTap: () async {
                      if (titleItem == "Tag") {
                        await cubit.removeTagAgent(
                            id: state.contact.id, idTag: id);
                      } else if (titleItem == "Relationship") {
                        await cubit.removeAddPosGroupRela(
                            id: state.contact.id, deleteRela: 1);
                      } else {
                        await cubit.removeTagAgent(
                            id: state.contact.id, idAgent: id);
                      }
                    },
                    child: const Padding(
                      padding: EdgeInsets.only(left: 4.0),
                      child: Icon(Icons.highlight_remove_outlined,
                          size: 15, color: kWhiteColor),
                    ),
                  )
              ],
            )),
      ),
    );
  }

  _buildBody(BuildContext context, ContactsState state) {
    var dataCompany = state.contact.getCustomer.map((e) {
      int index = state.contact.getCustomer.indexOf(e);
      return _buildItemListToObject(
          title: AppString.textCompany,
          context,
          content: e.fullname,
          idCompany: e.id,
          index: index,
          state: state);
    }).toList();
    //map data to widget
    var itemPhone = state.contact.phone.map((e) {
      int index = state.contact.phone.indexOf(e);
      return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 0),
          child:
              _buildItemPhone(context, number: e, state: state, index: index));
    }).toList();
    var itemEmailCenter = state.contact.email
        .map((e) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 3.0),
            child: Text(
              e,
            )))
        .toList();
    var itemEmail = state.contact.email.map((e) {
      int index = state.contact.email.indexOf(e);
      return _buildItemListToObject(
          index: index,
          title: AppString.textEmail,
          context,
          content: e,
          state: state);
    }).toList();
    var itemOwner = state.contact.getAssginAgent
        .map((e) => Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 2.0, horizontal: 3.0),
              child:
                  itemTags(e.fullname, Colors.green, state, "Owner", id: e.id),
            ))
        .toList();
    var itemTag = state.contact.getAllTag
        .map<Widget>((e) => Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 2.0, horizontal: 3.0),
              child: itemTags(
                  e.name, e.color.toString().HexToColor(), state, "Tag",
                  id: e.idTag),
            ))
        .toList();

    return Container(
      padding: const EdgeInsets.all(15.0),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.only(top: 20.0, bottom: 20.0),
          child: !(widget.image.contains('https'))
              ? const CircleAvatar(
                  radius: 40.0,
                  backgroundImage: AssetImage("assets/images/userunknow.png"),
                )
              : CircleAvatar(
                  radius: 40.0,
                  backgroundImage: CachedNetworkImageProvider(widget.image),
                ),
        ),
        Text(
          state.contact.fullname,
          style: TextStyle(fontSize: textLarge, fontWeight: FontWeight.w500),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [...itemEmailCenter],
        ),
        const SizedBox(height: 5),
        InkWell(
          onTap: () {
            if (state.contact.email.isEmpty && state.contact.phone.isEmpty ||
                state.contact.phone.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(20.0))),
                  content: Text(
                      'Email and Phone is empty, please choose another contact!')));
            } else {
              ArgNewTicket data = ArgNewTicket(
                  newContact: state.contact,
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
        //       state.contact.fullname.toString(),
        //       style: TextStyle(fontWeight: FontWeight.w500),
        //     )),
        _buildItemCompanyEmail(
            '${translation(context).company}:',
            Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [...dataCompany]),
            dataCompany.isEmpty ? createNewCompany(context) : const SizedBox(),
            state),

        // : _buildItem(
        //     '${AppString.textCompany}:',
        //     const Text(AppString.textUnknow),
        //     dialogEdit(context,
        //         title: AppString.textCompany,
        //         controller: companyController,
        //         submit: () {}),
        // state),
        buildItemPhone(
          AppString.textPhone + ':',
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [...itemPhone],
          ),
          itemPhone.isEmpty
              ? dialogEditItems(context,
                  title: AppString.textPhone,
                  content: phoneController.text, submit: () {
                  cubit.createNewPhone(id: widget.id);
                }, icon: iconAdd())
              : const SizedBox(),
          state,
        ),
        _buildItemCompanyEmail(
            '${AppString.textEmail}:',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [...itemEmail],
            ),
            itemEmail.isEmpty
                ? dialogEditItems(context,
                    title: AppString.textEmail,
                    content: emailController.text, submit: () {
                    cubit.createNewEmail(
                      id: state.contact.id,
                    );
                  }, icon: iconAdd())
                : const SizedBox(),
            state),

        _buildItem(
            '${AppString.textFacebook}:',
            SelectableText(
              state.contact.facebookName.toString(),
            ),
            dialogEdit(context,
                title: AppString.textFacebook,
                controller: facebookController, submit: () {
              cubit.updatePositionAddress(facebook: facebookController.text);
            },
                icon: facebookController.text.isEmpty
                    ? iconAdd()
                    : handleEditDelete(state, event: () async {
                        await cubit.removeAddPosGroupRela(
                            id: state.contact.id, facebook: 1);
                      })),
            state),
        _buildItem(
            '${AppString.textZalo}:',
            SelectableText(state.contact.zaloName),
            dialogEdit(context,
                title: AppString.textZalo,
                controller: zaloController, submit: () {
              cubit.updatePositionAddress(zalo: zaloController.text);
            },
                icon: zaloController.text.isEmpty
                    ? iconAdd()
                    : handleEditDelete(state, event: () async {
                        await cubit.removeAddPosGroupRela(
                            id: state.contact.id, zalo: 1);
                      })),
            state),
        _buildItem(
            "${translation(context).position}:",
            SelectableText(state.contact.position),
            dialogEdit(context,
                title: translation(context).position,
                controller: positionController, submit: () {
              cubit.updatePositionAddress(
                  position: positionController.text, idKey: widget.idKey);
            },
                icon: positionController.text.isEmpty
                    ? iconAdd()
                    : handleEditDelete(state, event: () async {
                        await cubit.removeAddPosGroupRela(
                            id: state.contact.id, deletePos: 1);
                      })),
            state),
        _buildItem(
            "${translation(context).address}:",
            SelectableText(state.contact.address),
            dialogEdit(context,
                title: translation(context).address,
                controller: addressController, submit: () {
              cubit.updatePositionAddress(address: addressController.text);
            },
                icon: (state.contact.address == "")
                    ? iconAdd()
                    : handleEditDelete(state, event: () async {
                        await cubit.removeAddPosGroupRela(
                            id: state.contact.id, deleteAdd: 1);
                      })),
            state),
        (state.contact.relationTitle != "")
            ? _buildItem(
                '${translation(context).relationship}:',
                Wrap(children: [
                  itemTags(
                      '${state.contact.relationTitle} ',
                      state.contact.relationColor.HexToColor(),
                      state,
                      "Relationship")
                ]),
                dialogRelation(context, state,
                    title: translation(context).relationship, submit: () async {
                  print('have data relation');
                  // await cubit.addRelationship(
                  //     state.idRelationship, state.contact.id);
                }),
                state)
            : _buildItem(
                '${translation(context).relationship}:',
                const Text(''),
                dialogRelation(context, state,
                    title: translation(context).relationship, submit: () async {
                  print('no data relation');
                  // await cubit.addRelationship(
                  //     state.idRelationship, state.contact.id);
                }),
                state),
        (state.contact.groupTitle != "")
            ? _buildItem(
                '${translation(context).group} :',
                Wrap(children: [
                  _buildItemGroup('${state.contact.groupTitle} ',
                      state.contact.groupColor.HexToColor(), state)
                ]),
                dialogChip(
                  context,
                  state,
                  isTag: false,
                  title: translation(context).group,
                ),
                state)
            : _buildItem(
                '${translation(context).group} :',
                const Text(''),
                dialogChip(
                  context,
                  state,
                  isTag: false,
                  title: translation(context).group,
                ),
                state),
        _buildItem(
            '${AppString.textTag}:',
            Wrap(
              children: [...itemTag],
            ),
            dialogChip(
              context,
              state,
              isTag: true,
              title: AppString.textTag,
            ),
            state),
        _buildItem(
            '${translation(context).owner}:',
            Wrap(
              children: [...itemOwner],
            ),
            dialogOwners(
              context,
              state,
              title: translation(context).owner,
            ),
            state),
        _buildItem(
            "${translation(context).createdtime}:",
            SelectableText(DateCommon.convertTimeStampToHumanDate(
                state.contact.dateCreate)),
            const SizedBox(),
            state),
        _buildItem(
            "${translation(context).createdby}:",
            SelectableText(state.contact.createByUpdate),
            const SizedBox(),
            state)
      ]),
    );
  }

  handleEditDelete(ContactsState state, {required Function event}) {
    return Row(
      children: [
        GestureDetector(
            onTap: () async {
              await event();
            },
            child: const Icon(Icons.highlight_remove,
                color: Colors.grey, size: 20)),
        const Padding(
          padding: EdgeInsets.only(left: 4.0),
          child: Icon(Icons.edit, color: Colors.grey, size: 15),
        )
      ],
    );
  }

  Icon iconAdd() => const Icon(
        Icons.add,
        color: Colors.grey,
        size: 20,
      );
  _buildItemGroup(dynamic title, var color, ContactsState state) {
    return IntrinsicWidth(
        child: Container(
            decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.all(Radius.circular(12.0))),
            padding:
                const EdgeInsets.symmetric(vertical: 2.0, horizontal: 10.0),
            child: Row(children: [
              Expanded(
                  child: Text(title,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: kWhiteColor))),
              state.isEdit == false
                  ? const SizedBox()
                  : GestureDetector(
                      onTap: () async {
                        await cubit.removeAddPosGroupRela(
                            id: state.contact.id, deleteGroup: 1);
                      },
                      child: const Padding(
                          padding: EdgeInsets.only(left: 4.0),
                          child: Icon(Icons.highlight_remove_sharp,
                              size: 15, color: kWhiteColor)))
            ])));
  }

  final GlobalKey<ScaffoldState> navigatorKey = GlobalKey<ScaffoldState>();

  _buildItemPhone(BuildContext context,
      {required String number,
      required ContactsState state,
      required int index}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      // crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
            width: 100.0,
            child: SelectableText(number,
                style: const TextStyle(
                    fontSize: 13, overflow: TextOverflow.ellipsis))),
        GestureDetector(
            onTap: () {
              if (!isValidPhoneNumber(number)) {
                showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.0)),
                          title: Text(translation(context).error),
                          content: Text(translation(context).incorrectNumber),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                style: ButtonStyle(
                                    backgroundColor: MaterialStateProperty.all(
                                        Colors.green)),
                                child: Text(translation(context).submit,
                                    style: const TextStyle(color: kWhiteColor)))
                          ]);
                    });
              } else {
                customSnackBar(context, number);
              }
            },
            child: (state.isEdit == false)
                ? Container(
                    padding: const EdgeInsets.all(6.0),
                    decoration: const BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.all(Radius.circular(20.0))),
                    child:
                        const Icon(Icons.call, color: Colors.white, size: 13))
                : const SizedBox()),
        if ((state.isEdit == false))
          GestureDetector(
              onTap: () {
                cubit.getPhoneNumber(number);
                showDialog(
                    context: context,
                    builder: (context) {
                      return Dialog(
                          shape: const RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(20))),
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                            const SizedBox(height: 10.0),
                            Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(''),
                                  Padding(
                                      padding:
                                          const EdgeInsets.only(right: 8.0),
                                      child: GestureDetector(
                                          onTap: () {
                                            Navigator.pop(context);
                                          },
                                          child: const Icon(
                                            Icons.highlight_remove_sharp,
                                            color: Colors.red,
                                          )))
                                ]),
                            Text(translation(context).pleaseSelectAnOption,
                                style: const TextStyle(
                                    fontSize: 18.0,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 10.0),
                            TextButton(
                                style: ButtonStyle(
                                    shape: MaterialStateProperty.all<
                                            RoundedRectangleBorder>(
                                        RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(6.0),
                                            side: const BorderSide(
                                                color: k9E9E9E)))),
                                child: const Text('SMS',
                                    style: TextStyle(color: kThemeApp)),
                                onPressed: () {
                                  Navigator.pop(context);

                                  showModalBottomSheet(
                                    shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(20.0),
                                            topRight: Radius.circular(20.0))),
                                    isDismissible: false,
                                    isScrollControlled: true,
                                    context: context,
                                    builder: (context) {
                                      return Padding(
                                        padding: EdgeInsets.only(
                                            bottom: MediaQuery.of(context)
                                                .viewInsets
                                                .bottom),
                                        child: BlocProvider.value(
                                            value: cubit, child: ItemSMS()),
                                      );
                                    },
                                  );
                                  // showDialog(builder: (context) {

                                  // },context: context);
                                }),
                            TextButton(
                                style: ButtonStyle(
                                    shape: MaterialStateProperty.all<
                                            RoundedRectangleBorder>(
                                        RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(6.0),
                                            side: const BorderSide(
                                                color: k9E9E9E)))),
                                child: const Text('ZNS',
                                    style: TextStyle(color: Colors.blue)),
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  // Navigator.pop(context);
                                  // Navigator.push(
                                  //     context,
                                  //     MaterialPageRoute(
                                  //       builder: (context) => ItemZNS(),
                                  //     ));
                                  showModalBottomSheet(
                                          shape: const RoundedRectangleBorder(
                                              borderRadius: BorderRadius.only(
                                                  topLeft:
                                                      Radius.circular(20.0),
                                                  topRight:
                                                      Radius.circular(20.0))),
                                          isDismissible: false,
                                          isScrollControlled: true,
                                          builder: (context) {
                                            return Padding(
                                                padding: EdgeInsets.only(
                                                    bottom:
                                                        MediaQuery.of(context)
                                                            .viewInsets
                                                            .bottom),
                                                child: BlocProvider.value(
                                                    value: cubit,
                                                    child: const ItemZNS()));
                                          },
                                          context: context)
                                      .then((value) {
                                    cubit.clearFields();
                                  });
                                }),
                            const SizedBox(height: 20.0)
                          ]));
                    });
              },
              child: const Icon(Icons.maps_ugc, color: kThemeApp)),
        (state.isEdit == true)
            ? Row(
                children: [
                  dialogEditItems(context,
                      index: index,
                      content: number,
                      title: AppString.textPhone, submit: () {
                    // print('NUMBBER $number');
                    cubit.updatePhoneEmail(
                        id: state.contact.id, indexPhone: index);
                  }),
                  const SizedBox(
                    width: 5.0,
                  ),
                  InkWell(
                    child: const Icon(Icons.highlight_remove_rounded,
                        color: Colors.grey, size: 20),
                    onTap: () {
                      cubit.deletePhone(index);
                    },
                  ),
                  dialogEditItems(context,
                      title: AppString.textPhone, content: "", submit: () {
                    cubit.createNewPhone(id: widget.id);
                  }, icon: iconAdd())
                ],
              )
            : const SizedBox()
      ],
    );
  }

  var ds = ['-Branch NameName-', 'agaha', 'dasdasd', 'dasdsd '];
  _buildItemListToObject(BuildContext context,
      {required String content,
      int? idCompany = 0,
      required String title,
      required int index,
      required ContactsState state}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      // crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: SelectableText(
              content,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ),
        if (state.isEdit == true)
          Row(
            children: [
              if (title != "Company")
                dialogEditItems(
                  context,
                  index: index,
                  title: title,
                  content: content,
                  submit: () {
                    switch (title) {
                      case 'Email':
                        cubit.updatePhoneEmail(
                            id: state.contact.id, indexEmail: index);
                        break;
                      case 'Position':
                        print('=Position=');
                        break;
                    }
                  },
                ),
              const SizedBox(
                width: 5.0,
              ),
              InkWell(
                child: const Icon(Icons.highlight_remove_rounded,
                    color: Colors.grey, size: 20),
                onTap: () {
                  if (title == "Email") {
                    cubit.deleteEmail(index);
                  }
                  if (title == "Company") {
                    cubit.deleteCompany(idCompany ?? 0);
                  }
                },
              ),
              (title == "Company")
                  ? createNewCompany(context)
                  : dialogEditItems(context,
                      title: AppString.textEmail, content: "", submit: () {
                      if (title == "Email") {
                        cubit.createNewEmail(id: widget.id);
                      }
                    }, icon: iconAdd()),
            ],
          )
      ],
    );
  }

  bool isValidEmail(String email) {
    String emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
    RegExp regExp = RegExp(emailPattern);
    return regExp.hasMatch(email);
  }

  Widget createNewCompany(BuildContext context) {
    return InkWell(
        child: iconAdd(),
        onTap: () {
          showGeneralDialog(
              pageBuilder: (context, animation, secondaryAnimation) {
                return Dialog(
                    shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(20.0))),
                    child: Container(
                        margin: const EdgeInsets.all(20),
                        child: Form(
                            key: _formkey,
                            child: SingleChildScrollView(
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Padding(
                                    padding:
                                        const EdgeInsets.only(bottom: 12.0),
                                    child: Text(
                                      translation(context).addnew,
                                      style:
                                          TextStyleCustom.dynamicBoldTextStyle(
                                              fontSize: 20),
                                    ),
                                  ),
                                  textFieldCreateCompany(
                                      title: "Name",
                                      controller: nameCompanyCtroller),
                                  textFieldCreateCompany(
                                      title: "Phone",
                                      type: TextInputType.number,
                                      controller: phoneCompanyCtroller),
                                  textFieldCreateCompany(
                                      title: "Email",
                                      controller: emailCompanyCtroller),
                                  textFieldCreateCompany(
                                      title: translation(context).address,
                                      controller: addressCompanyCtroller),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        TextButton(
                                            child: Text(translation(context)
                                                .cancel
                                                .toUpperCase()),
                                            onPressed: () {
                                              Navigator.pop(context);
                                            }),
                                        TextButton(
                                            child: Text(translation(context)
                                                .submit
                                                .toUpperCase()),
                                            onPressed: () {
                                              if (_formkey.currentState!
                                                  .validate()) {
                                                Navigator.pop(context);
                                                cubit.createCompany(
                                                    textName:
                                                        nameCompanyCtroller
                                                            .text,
                                                    textPhone:
                                                        phoneCompanyCtroller
                                                            .text,
                                                    textEmail:
                                                        emailCompanyCtroller
                                                            .text,
                                                    textAddress:
                                                        addressCompanyCtroller
                                                            .text,
                                                    id: widget.id);
                                                // ignore: use_build_context_synchronously
                                              }
                                            })
                                      ])
                                ])))));
              },
              context: context);
        });
  }

  textFieldCreateCompany(
      {required String title,
      required TextEditingController controller,
      TextInputType? type}) {
    controller.clear();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        keyboardType: type ?? TextInputType.text,
        validator: (value) {
          if (value!.isEmpty && title == "Name" ||
              value.isEmpty && title == "Phone") {
            return translation(context).alertEmpty;
          }
          if (title == "Phone" && value.length < 8 ||
              title == "Phone" && value.length > 15) {
            return translation(context).alertlengthPhone;
          }
          if (title == "Phone") {
            bool hasNonNumeric = containsNonNumeric(value);
            if (hasNonNumeric == true) {
              return translation(context).alertContainCharacter;
            }
          }
          if (title == "Email" && !value.contains("@") && value.isNotEmpty) {
            return translation(context).alertEmailContain;
          }
          if (title == "Email" &&
              isValidEmail(value) == false &&
              value.isNotEmpty) {
            return translation(context).alertEmailFormat;
          }
        },
        onChanged: (_) {},
        controller: controller,
        decoration: InputDecoration(
            label: (title == "Name" || title == "Phone")
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title),
                      const Text(
                        "*",
                        style: TextStyle(color: Colors.red),
                      )
                    ],
                  )
                : Text(title),
            enabledBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: Colors.grey),
                borderRadius: BorderRadius.all(Radius.circular(8))),
            isDense: true,
            focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: Colors.grey),
                borderRadius: BorderRadius.all(Radius.circular(8)))),
      ),
    );
  }

  _buildItem(
      String title, Widget? widget, Widget widget2, ContactsState state) {
    return Container(
      padding: const EdgeInsets.all(10.0),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          flex: 2,
          child:
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        Expanded(
            flex: state.isEdit != true ? 6 : 5,
            child: Container(
                alignment: Alignment.centerLeft,
                child: Padding(
                    padding: const EdgeInsets.only(left: 15.0),
                    child: widget ?? const Text('-')))),
        if (state.isEdit == true) widget2
      ]),
    );
  }

  _buildItemCompanyEmail(
      String title, Widget? widget, Widget widget2, ContactsState state) {
    return Container(
      padding: const EdgeInsets.all(10.0),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
            flex: 2,
            child: Text(
              title.toString(),
              style: const TextStyle(fontWeight: FontWeight.bold),
            )),
        Expanded(
            flex: state.isEdit != true ? 5 : 5,
            child: Container(
                alignment: Alignment.centerLeft,
                child: Padding(
                    padding: const EdgeInsets.only(left: 0.0),
                    child: widget ?? const Text('-')))),
        if (state.isEdit == true) widget2
      ]),
    );
  }

  buildItemPhone(
      String title, Widget? widget, Widget widget2, ContactsState state) {
    return Container(
      padding: const EdgeInsets.all(10.0),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          flex: 2,
          child: Text(title.toString(),
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        Expanded(
            flex: state.isEdit != true ? 5 : 5,
            child: Container(
                alignment: Alignment.centerLeft,
                child: Padding(
                    padding: const EdgeInsets.only(left: 0.0),
                    child: widget ?? const Text('-')))),
        if (state.isEdit == true)
          Container(
            child: widget2,
          )
      ]),
    );
  }

  dialogEdit(
    BuildContext context, {
    required title,
    Widget? icon,
    required controller,
    required Function submit,
  }) {
    return GestureDetector(
      onTap: () => showDialog(
          context: context,
          builder: (BuildContext context) {
            return Form(
              key: _formkey,
              child: AlertDialog(
                backgroundColor: kF4F4F4,
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(20))),
                insetPadding: const EdgeInsets.only(
                    top: 10, bottom: 10, left: 10, right: 10),
                title: Text(title),
                content: TextFormField(
                  validator: (value) {
                    if (value!.isEmpty || value == '') {
                      return "Please enter value!";
                    }
                    return null;
                  },
                  maxLines: 4,
                  initialValue: controller.text,
                  autofocus: true,
                  onChanged: (value) {
                    controller.text = value;
                  },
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
                        translation(context).cancel.toUpperCase(),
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
                      onTap: () {
                        if (_formkey.currentState!.validate()) {
                          submit();
                          Navigator.pop(context);
                        }
                      },
                      child: Text(
                        translation(context).submit.toUpperCase(),
                        style: TextStyle(
                            color: kBlueColor,
                            fontWeight: FontWeight.bold,
                            fontSize: textSmall),
                      ),
                    ),
                  )
                ],
              ),
            );
          }),
      child: icon ??
          const Icon(
            Icons.edit,
            size: 15,
            color: k9E9E9E,
          ),
    );
  }

  dialogEditItems(BuildContext context,
      {required String title,
      required String content,
      required Function submit,
      int? index,
      Icon? icon}) {
    print(title + "ss");
    // cubit.resetEmail();
    return GestureDetector(
      onTap: () => showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: kF4F4F4,
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20))),
              insetPadding: const EdgeInsets.only(
                  top: 10, bottom: 10, left: 10, right: 10),
              title: Text(title),
              content: Form(
                key: _formkey,
                child: TextFormField(
                  keyboardType: title == "Phone"
                      ? TextInputType.number
                      : TextInputType.text,
                  validator: (value) {
                    if (value!.isEmpty || value == '') {
                      return "Please enter value!";
                    } else if (title == "Email" && !value.contains("@")) {
                      return "Email must contain @";
                    } else if (title == "Phone" && value.length < 8 ||
                        title == "Phone" && value.length > 15) {
                      return 'Phone must be more than 8 characters \nand less than 15 characters';
                    }
                    if (title == "Phone") {
                      bool hasNonNumeric = containsNonNumeric(value);
                      if (hasNonNumeric == true) {
                        return 'Phone number cannot contain \ncharacters';
                      }
                    }
                    return null;
                  },
                  maxLines: 4,
                  initialValue: content,
                  autofocus: true,
                  onChanged: (value) {
                    switch (title) {
                      case AppString.textCompany:
                        cubit.changeValueContact(company: value, index: index);
                        break;
                      case AppString.textPhone:
                        if (content.isNotEmpty) {
                          cubit.changeValueContact(phone: value, index: index);
                        } else {
                          cubit.changeNewPhone(phone: value);
                        }
                        break;
                      case AppString.textEmail:
                        if (content.isNotEmpty) {
                          cubit.changeValueContact(email: value, index: index);
                        } else {
                          cubit.changeNewEmail(email: value);
                        }
                        break;
                      case AppString.textPosition:
                        cubit.changeValueContact(position: value, index: index);
                        break;
                    }
                  },
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    fillColor: kWhiteColor,
                    filled: true,
                  ),
                ),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 15, right: 25),
                  child: GestureDetector(
                    onTap: () async {
                      switch (title) {
                        case AppString.textCompany:
                          cubit.getInitCompany();
                          break;
                        case AppString.textPhone:
                          break;
                        case AppString.textEmail:
                          break;
                        case AppString.textPosition:
                          break;
                      }
                      Navigator.pop(context);
                    },
                    child: Text(
                      translation(context).cancel.toUpperCase(),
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
                    onTap: () {
                      if (_formkey.currentState!.validate()) {
                        submit();
                        Navigator.pop(context);
                      }
                    },
                    child: Text(
                      translation(context).submit.toUpperCase(),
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
      child: icon ??
          const Icon(
            Icons.edit,
            size: 15,
            color: k9E9E9E,
          ),
    );
  }

  dialogChip(BuildContext context, ContactsState state,
      {required title, required bool isTag}) {
    return GestureDetector(
      onTap: () => showGeneralDialog(
          context: context,
          barrierDismissible: true,
          barrierLabel:
              MaterialLocalizations.of(context).modalBarrierDismissLabel,
          barrierColor: Colors.black45,
          transitionDuration: const Duration(milliseconds: 200),
          pageBuilder: (BuildContext buildContext, Animation animation,
              Animation secondaryAnimation) {
            return BlocProvider.value(
              value: cubit,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Container(
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(15.0)),
                        color: kF4F4F4,
                      ),
                      child: DefaultTextStyle(
                          style: const TextStyle(color: Colors.black),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                alignment: Alignment.center,
                                padding: const EdgeInsets.only(
                                    top: 20.0, bottom: 0.0),
                                child: Text(title,
                                    style: const TextStyle(
                                        fontSize: 16.0,
                                        fontWeight: FontWeight.bold)),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20.0),
                                child: Card(
                                  elevation: 0,
                                  color: kF4F4F4,
                                  child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10.0),
                                      child: const Divider(
                                        thickness: 1.5,
                                        color: Colors.black,
                                      )
                                      // child: TextFormField(
                                      //   onChanged: (data) {
                                      //     if (data.isEmpty) {
                                      //       // cubit.getTags();
                                      //     }
                                      //     // cubit.searchTagCubit(
                                      //     //     edittingSearch.text);
                                      //   },
                                      //   // controller: edittingSearch,
                                      //   decoration: InputDecoration(
                                      //       hintText: AppString.textSearch,
                                      //       hintStyle: TextStyle(color: kCFCFCF),
                                      //       suffixIcon: IconButton(
                                      //         icon: const Icon(
                                      //             Icons.highlight_remove_sharp),
                                      //         onPressed: () {
                                      //           // edittingSearch.clear();
                                      //           // cubit.getTags();
                                      //         },
                                      //       )),
                                      // ),
                                      ),
                                ),
                              ),
                              SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.270,
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 15.0),
                                  child: isTag == true
                                      ? buildTag(state, context)
                                      : buildGroup(state, context),
                                ),
                              )
                            ],
                          ))),
                ),
              ),
            );
          }),
      child: iconAdd(),
    );
  }

  Scrollbar buildTag(ContactsState state, BuildContext context) {
    return Scrollbar(
      child: ListView(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        children: [
          for (var item in state.tags)
            GestureDetector(
              onTap: () {
                print('tagss+$item');
                cubit.updatePhoneEmail(id: state.contact.id, idTag: item.idTag);
                // cubit.changeTag(
                //     data: item.name,
                //     idTag: item.idTag.toString(),
                //     colorTag: item.color);
                Navigator.pop(context);
              },
              child: Container(
                  color: Colors.white,
                  margin: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 5.0),
                  padding: const EdgeInsets.all(10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(item.name),
                      Container(
                          color: item.color.toString().HexToColor(),
                          height: 20.0,
                          width: 20.0)
                    ],
                  )),
            ),
        ],
      ),
    );
  }

  Scrollbar buildGroup(ContactsState state, BuildContext context) {
    return Scrollbar(
      child: ListView(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        children: [
          for (var item in state.group)
            GestureDetector(
              onTap: () {
                cubit.addRelationship(
                    idContact: state.contact.id, idGroup: item.id);
                // cubit.changeTag(
                //     data: item.name,
                //     idTag: item.idTag.toString(),
                //     colorTag: item.color);
                Navigator.pop(context);
              },
              child: Container(
                  color: Colors.white,
                  margin: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 5.0),
                  padding: const EdgeInsets.all(10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(item.group_name),
                      Container(
                          color: item.color.toString().HexToColor(),
                          height: 20.0,
                          width: 20.0)
                    ],
                  )),
            ),
        ],
      ),
    );
  }

  dialogRelation(BuildContext context, ContactsState state,
      {required title, required Function submit}) {
    return GestureDetector(
      onTap: () => showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20))),
              insetPadding: const EdgeInsets.all(10),
              title: Center(child: Text(title)),
              content: SizedBox(
                width: 300,
                height: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.0),
                      child: Divider(
                        thickness: 1.5,
                        color: Colors.black,
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        children: [
                          for (var item in state.relationships)
                            InkWell(
                              onTap: () async {
                                print('ontap in $item');
                                Navigator.pop(context);
                                await cubit.addRelationship(
                                    idRelation: item.id,
                                    idContact: state.contact.id);
                              },
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10.0),
                                margin: const EdgeInsets.symmetric(
                                    vertical: 6.0, horizontal: 12.0),
                                decoration: BoxDecoration(
                                  color: Colors.grey[350],
                                ),
                                child: Row(children: [
                                  const SizedBox(width: 20),
                                  Container(
                                      width: 30,
                                      height: 30,
                                      color: item.color.HexToColor()),
                                  Expanded(
                                    child: Container(
                                        padding:
                                            const EdgeInsets.only(left: 10),
                                        child: Text(item.title)),
                                  ),
                                ]),
                              ),
                            )
                        ],
                      ),
                    ),
                  ],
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
                      translation(context).cancel.toUpperCase(),
                      style: TextStyle(
                          color: kBlueColor,
                          fontWeight: FontWeight.bold,
                          fontSize: textSmall),
                    ),
                  ),
                ),
              ],
            );
          }),
      child: iconAdd(),
    );
  }

  dialogOwners(BuildContext context, ContactsState state, {required title}) {
    return GestureDetector(
      onTap: () => showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20))),
              insetPadding: const EdgeInsets.all(10),
              title: Center(child: Text(title)),
              content: SizedBox(
                  width: 300,
                  height: 400,
                  child: Column(children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.0),
                      child: Divider(
                        thickness: 1.5,
                        color: Colors.black,
                      ),
                    ),
                    Expanded(
                        child: ListView(children: [
                      for (var item in state.owners)
                        InkWell(
                            onTap: () async {
                              Navigator.pop(context);
                              await cubit.updatePhoneEmail(
                                  id: state.contact.id, idAssign: item['id']);
                            },
                            child: Container(
                                margin:
                                    const EdgeInsets.symmetric(vertical: 6.0),
                                decoration: BoxDecoration(
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(8.0)),
                                    color: Colors.blue[50]),
                                child: Row(children: [
                                  const SizedBox(width: 12.0),
                                  CircleAvatar(
                                    backgroundColor: kThemeApp,
                                    minRadius: 14,
                                    child: Text(item['fullname'][0]),
                                  ),
                                  const SizedBox(width: 6.0),
                                  Expanded(
                                      child: Container(
                                          padding: const EdgeInsets.all(10.0),
                                          child: Text(
                                              item['fullname'] ?? "nulls")))
                                ])))
                    ]))
                  ])),
              actions: [
                Padding(
                    padding: const EdgeInsets.only(bottom: 15, right: 25),
                    child: GestureDetector(
                        onTap: () async {
                          Navigator.pop(context);
                        },
                        child: Text(translation(context).cancel.toUpperCase(),
                            style: TextStyle(
                                color: kBlueColor,
                                fontWeight: FontWeight.bold,
                                fontSize: textSmall)))),
                Padding(
                  padding: const EdgeInsets.only(right: 25, bottom: 15),
                  child: GestureDetector(
                    onTap: () async {
                      // Navigator.pop(context);
                    },
                    child: Text(
                      translation(context).submit.toUpperCase(),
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
      child: iconAdd(),
    );
  }

  customSnackBar(BuildContext context, String phone) {
    if (MifoneService.instance
            .getStateRegistered()
            .contains("RegistrationStateEnum.REGISTRATION_FAILED") ||
        MifoneService.instance
            .getStateRegistered()
            .contains("RegistrationStateEnum.NONE") ||
        MifoneService.instance
            .getStateRegistered()
            .contains("RegistrationStateEnum.UNREGISTERED")) {
      showAdaptiveActionSheet(
        context: context,
        title: Text(
          translation(context).alertCall(phone),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16.0, color: Colors.black),
        ),
        androidBorderRadius: 30,
        actions: <BottomSheetAction>[
          BottomSheetAction(
              title: Text(translation(context).callByPhone,
                  style: TextStyle(color: Colors.blue, fontSize: 18)),
              onPressed: (context) async {
                final url = 'tel:$phone';
                if (await canLaunch(url)) {
                  await launch(url);
                } else {
                  throw 'Không thể gọi số điện thoại $url';
                }
              }),
        ],
        cancelAction: CancelAction(title: Text(translation(context).cancel)),
      );
    } else {
      showAdaptiveActionSheet(
        context: context,
        title: Text(
          translation(context).alertCall(phone),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16.0, color: Colors.black),
        ),
        androidBorderRadius: 30,
        actions: <BottomSheetAction>[
          BottomSheetAction(
              title: Text(
                translation(context).callByPhone,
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
              title: Text(
                translation(context).callByMidesk,
                style: TextStyle(color: Colors.blue, fontSize: 18),
              ),
              onPressed: (context) {
                Navigator.of(context).pop();
                _handleCall(phone);
              }),
        ],
        cancelAction: CancelAction(title: Text(translation(context).cancel)),
      );
    }
  }

  _handleCall(String phone) {
    if (MifoneService.instance
            .getStateRegistered()
            .contains("RegistrationStateEnum.REGISTRATION_FAILED") ||
        MifoneService.instance
            .getStateRegistered()
            .contains("RegistrationStateEnum.NONE") ||
        MifoneService.instance
            .getStateRegistered()
            .contains("RegistrationStateEnum.UNREGISTERED")) {
      Fluttertoast.showToast(
        msg: "User is not logged in connection!",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: const Color.fromARGB(255, 109, 109, 109),
        textColor: Colors.white,
        fontSize: 16.0,
      );
    } else if (MifoneService.instance
        .getStateRegistered()
        .contains("RegistrationStateEnum.REGISTERED")) {
      MifoneService.instance.makeCall(phone: phone); // 0768673001 // 0938790617
      // Navigator.push(
      //     context,
      //     MaterialPageRoute(
      //       builder: (context) => CallScreenWidget(phone),
      //     ));
      //makeCallOut(ext: phone);
    }
  }

  bool isValidPhoneNumber(String phoneNumber) {
    return RegExp(r'^\d{10,11}$').hasMatch(phoneNumber);
  }
}

BottomSheetAction buildActionBottom(String phone, String title, bool isHiden) {
  if (MifoneService.instance
          .getStateRegistered()
          .contains("RegistrationStateEnum.REGISTRATION_FAILED") ||
      MifoneService.instance
          .getStateRegistered()
          .contains("RegistrationStateEnum.NONE") ||
      MifoneService.instance
          .getStateRegistered()
          .contains("RegistrationStateEnum.UNREGISTERED")) {}
  return BottomSheetAction(
      title: Text(
        title,
        style: const TextStyle(color: Colors.blue, fontSize: 18),
      ),
      onPressed: (context) async {
        final url = 'tel:$phone';
        if (await canLaunch(url)) {
          await launch(url);
        } else {
          throw 'Không thể gọi số điện thoại $url';
        }
      });
}
