// ignore_for_file: camel_case_typ
import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:midesk/bloc/contact_bloc/cubit/contact_cubit.dart';
import 'package:midesk/bloc/sip/cubit.dart';
import 'package:midesk/components/snackCustom.dart';
import 'package:midesk/libs/widgets/widget_emptydata.dart';
import 'package:midesk/screen/chat/call/callscreen.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_ticket_detail.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen/screen_newTicket.dart';
import 'package:midesk/utils/accessories/size/scale_size.dart';

import '../../../../model/home/contacts/contact.dart';
import '../ticket/item_ticket/item_ticket.dart';
import 'item_customer/item_sms.dart';
import 'item_customer/item_zns.dart';

enum TypeScreen { fromTicket, fromChat }

enum TypeContact { fromChat, fromMain }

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
  TypeScreen type;
  TypeContact tContact;
  String image;
  int id;
  String idKey;
  @override
  State<ScreenProfile> createState() => _ScreenProfileState();
}

class _ScreenProfileState extends State<ScreenProfile> {
  ButtonCallback? buttonCallback;
  late ContactsCubit cubit;

  final nameController = TextEditingController();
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

  final authPermission = Authorize();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    authPermission.init(locator.get<UserLocator>().getUserMap());
    cubit = context.read<ContactsCubit>();
    cubit.getApiDropdown();
    cubit.getRelationships();
    cubit.getOwners();
    cubit.getTags();
    // cubit.getListZaloID();
    cubit.getGroup();
    cubit.getActivityContact(widget.id);
    cubit.fetchDetailContacts(id: widget.id, idKey: widget.idKey, type: widget.tContact);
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

  @override
  Widget build(BuildContext context) {
    print("size ${MediaQuery.of(context).size.width}");
    // authPermission.IsHidePhone('config_hide');
    return BlocConsumer<ContactsCubit, ContactsState>(listener: (context, state) {
      print('current STATE :: ${state.status}');
      if (state.status == StateContact.handleStatusCode) {
        print('eerror state.message ${state.message}');
        FunctionCommon().dialogHandleByStatusCode(state.message, state.message, () {
          Navigator.pop(context);
        });
      }
      if (state.status == StateContact.actionSuccess) {
        MySnackBar.showSnackBar(context,
            title: FunctionCommon.getAlert(state.message),
            icon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Lottie.asset('assets/lottie/checked.json',
                    animate: true, height: 25.0, width: 25.0),
              ],
            ),
            color: kThemeApp);
        // ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        //     padding: const EdgeInsets.all(4.0),
        //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
        //     content: Row(
        //       mainAxisSize: MainAxisSize.min,
        //       children: [
        //         Lottie.asset('assets/lottie/checked.json', animate: true, height: 30.0, width: 45.0),
        //         Text(FunctionCommon.getAlert(state.message))
        //       ],
        //     ),
        //     behavior: SnackBarBehavior.floating,
        //     backgroundColor: kThemeApp));
      }
      if (state.status == StateContact.actionFailure) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
            padding: const EdgeInsets.all(4.0),
            content: Row(
              children: [
                const SizedBox(width: 8.0),
                Text(FunctionCommon.getAlert((state.message))),
                const SizedBox(height: 40.0)
              ],
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.red));
      }
    }, builder: (context, state) {
      //init data
      initDataTextField(state);
      if (state.status == StateContact.loading) {
        return LoadingShimmer.loadingShimmer(
            type: TypeLoading.profileContact, typeScr: widget.type);
      }
      if (state.status == StateContact.failure) {
        return Center(
          child: Text('${FunctionCommon.getAlert((state.message))},Try again!'),
        );
      }

      return Scaffold(
          appBar: widget.type == TypeScreen.fromChat
              ? AppBar(
                  actions: [
                    PopupMenuButton<int>(
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 1,
                          child: Text(
                            state.isEdit ? "Unedit" : "Edit",
                            style:
                                const TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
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
          body: _buildBody(context, state));
    });
  }

  void initDataTextField(ContactsState state) {
    companyController.text = state.contact.getCustomer.map((e) => (e.fullname)).join(", ");
    positionController.text = state.contact.position;
    nameController.text = state.contact.fullname;
    phoneController.text = state.contact.phone.join(", ");
    emailController.text = state.contact.email.map((e) => (e)).join(", ");
    facebookController.text = state.contact.facebookName;
    zaloController.text = state.contact.zaloName;
    addressController.text = state.contact.address;
    relationshipController.text = state.contact.relationTitle;
    groupController.text = state.contact.groupTitle;
    tagController.text = state.contact.getAllTag.map((e) => (e.name)).join(", ");
    ownerController.text = state.contact.getAssginAgent.map((e) => (e.fullname)).toString();
  }

  itemTags(String title, dynamic color, ContactsState state, String titleItem, {int? id}) {
    return GestureDetector(
      child: IntrinsicWidth(
        child: Container(
            decoration: BoxDecoration(
                color: color, borderRadius: const BorderRadius.all(Radius.circular(12.0))),
            padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 10.0),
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
                        await cubit.removeTagAgent(id: state.contact.id, idTag: id);
                      } else if (titleItem == "Relationship") {
                        await cubit.removeAddPosGroupRela(id: state.contact.id, deleteRela: 1);
                      } else {
                        await cubit.removeTagAgent(id: state.contact.id, idAgent: id);
                      }
                    },
                    child: const Padding(
                      padding: EdgeInsets.only(left: 4.0),
                      child: Icon(Icons.highlight_remove_outlined, size: 15, color: kWhiteColor),
                    ),
                  )
              ],
            )),
      ),
    );
  }

  Widget buildZaloID(ContactsState state) {
    // SelectableText(state.contact.zaloId)
    if (state.contact.zaloId.contains(',')) {
      List<String> list = state.contact.zaloId.split(',');
      return Column(
        children: [
          for (var item in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                children: [
                  SelectableText(item),
                  SizedBox(width: 4),
                  if (isShowIconZCC(state))
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        var listId = state.contact.zaloId.isNotEmpty;
                        if (listId) {
                          handleDialogCallZcc(context, state.contact, item);
                        } else {
                          MySnackBar.showSnackBar(context,
                              title: 'Nhắn tin cho Quản trị viên để sử dụng tính năng này',
                              color: kredAccent);
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(width: 0.5, color: Colors.grey)),
                        child: const Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.call, color: Colors.green, size: 14),
                          Text("Zalo")
                        ]),
                      ),
                    )
                ],
              ),
            )
        ],
      );
    } else {
      return Row(
        children: [
          SelectableText(state.contact.zaloId),
          const SizedBox(width: 4),
          if (isShowIconZCC(state))
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () {
                var listId = state.contact.zaloId.isNotEmpty;
                if (listId) {
                  handleDialogCallZcc(context, state.contact, state.contact.zaloId);
                } else {
                  MySnackBar.showSnackBar(context,
                      title: 'Nhắn tin cho Quản trị viên để sử dụng tính năng này',
                      color: kredAccent);
                }
              },
              child: Container(
                padding: EdgeInsets.all(2),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(width: 0.5, color: Colors.grey)),
                child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [Icon(Icons.call, color: Colors.green, size: 14), Text("Zalo")]),
              ),
            )
        ],
      );
    }
  }

  //hide display zaloZcc icon
  bool isShowIconZCC(ContactsState state) =>
      !state.isEdit &&
      state.contact.zaloId != '' &&
      state.contact.zaloConfig.isNotEmpty &&
      authPermission.IsView('zalo_call');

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
          padding: EdgeInsets.only(bottom: state.contact.phone.length > 1 ? 10.0 : 0),
          child: _buildItemPhone(context, number: e, state: state, index: index));
    }).toList();
    var itemEmailCenter = state.contact.email.map((e) {
      int index = state.contact.email.indexOf(e);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 3.0),
        child: _buildItemListToObject(
            index: index,
            title: AppString.textEmail,
            context,
            content: e,
            state: state,
            isCenter: true),
      );
    }).toList();

    var itemEmail = state.contact.email.map((e) {
      int index = state.contact.email.indexOf(e);
      return _buildItemListToObject(
          index: index, title: AppString.textEmail, context, content: e, state: state);
    }).toList();
    var itemOwner = state.contact.getAssginAgent
        .map((e) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 3.0),
            child: itemTags(e.fullname, Colors.green, state, "Owner", id: e.id)))
        .toList();
    var itemTag = state.contact.getAllTag
        .map<Widget>((e) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 3.0),
            child: itemTags(e.name, e.color.toString().HexToColor(), state, "Tag", id: e.idTag)))
        .toList();

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              cubit.fetchDetailContacts(id: widget.id, idKey: widget.idKey, type: widget.tContact);
            },
            child: Container(
              padding: const EdgeInsets.all(10.0),
              child: SingleChildScrollView(
                child: Column(children: [
                  Container(
                      padding: const EdgeInsets.only(top: 20.0, bottom: 20.0),
                      child: !(widget.image.contains('https'))
                          ? const CircleAvatar(
                              radius: 40.0,
                              backgroundImage: AssetImage("assets/images/userunknow.png"))
                          : CircleAvatar(
                              radius: 40.0,
                              backgroundImage: CachedNetworkImageProvider(widget.image))),
                  Container(
                      margin: const EdgeInsets.all(8.0),
                      child: Row(children: [
                        if (state.isEdit) SizedBox(width: 30),
                        Expanded(
                            child: Text(state.contact.fullname,
                                // state.contact.fullname.replaceAll(state.contact.fullname, '*' * state.contact.fullname.length),
                                style: TextStyle(fontSize: textLarge, fontWeight: FontWeight.w500),
                                textAlign: TextAlign.center)),
                        if (state.isEdit)
                          dialogEdit(context,
                              title: translation(context).namest,
                              controller: nameController, submit: () {
                            cubit.updatePhoneEmail(name: nameController.text, id: state.contact.id);
                          },
                              icon: const Padding(
                                  padding: EdgeInsets.only(right: 12.0),
                                  child: Icon(Icons.edit, size: 18, color: k9E9E9E)))
                      ])),
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start, children: [...itemEmailCenter]),
                  const SizedBox(height: 5),
                  InkWell(
                    onTap: () {
                      if (state.contact.email.isEmpty && state.contact.phone.isEmpty ||
                          state.contact.phone.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: Colors.redAccent,
                            shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(Radius.circular(20.0))),
                            content: Text(translation(context).emailPhoneEmpty)));
                      } else {
                        ArgNewTicket data = ArgNewTicket(
                            newContact: state.contact, newScreen: NewScreen.ticketProfile);
                        Navigator.pushNamed(context, RoutePaths.screen_createTicket,
                            arguments: data);
                      }
                    },
                    child: (state.isEdit == false)
                        ? Container(
                            decoration: BoxDecoration(
                                color: kDarkTurquoiseColor, borderRadius: BorderRadius.circular(5)),
                            child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Image.asset('assets/images/ticketplus.png', height: 30)))
                        : const SizedBox(),
                  ),
                  const SizedBox(height: 15),
                  // _buildItem(
                  //     AppString.textName + ":",
                  //     Text(
                  //       state.contact.fullname.toString(),
                  //       style: TextStyle(fontWeight: FontWeight.w500),
                  //     )),
                  Container(
                    padding: const EdgeInsets.all(10.0),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      SizedBox(
                        width: 95,
                        // flex: 3,
                        // width: 150,
                        // flex: 2,
                        child: Text("${translation(context).codeContact} :",
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Expanded(
                          // flex: 7,
                          child: Container(
                              padding: const EdgeInsets.only(left: 0.0),
                              alignment: Alignment.centerLeft,
                              child: Text('\t${state.contact.contactId}')))
                    ]),
                  ),
                  _buildItemCompanyEmail(
                      '${translation(context).company}:',
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.start, children: [...dataCompany]),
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
                      '${translation(context).phone}:',
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [...itemPhone],
                      ),
                      dialogEditItems(context,
                          title: translation(context).phone,
                          content: phoneController.text = '', submit: () {
                        cubit.insertPhone(id: widget.id);
                      }, icon: Padding(padding: const EdgeInsets.only(left: 4), child: iconAdd())),
                      state),
                  _buildItemCompanyEmail(
                      '${AppString.textEmail}:',
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [...itemEmail],
                      ),
                      dialogEditItems(context, title: AppString.textEmail, content: "", submit: () {
                        cubit.insertEmail(id: widget.id);
                      }, icon: Padding(padding: EdgeInsets.only(left: 4), child: iconAdd())),
                      state),
                  _buildItem(
                      '${AppString.textFacebook}:',
                      SelectableText(state.contact.facebookName),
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
                      Row(
                        children: [
                          Container(
                              margin: const EdgeInsets.only(right: 10),
                              constraints: BoxConstraints(
                                  minWidth: SizeExtension.maxWidth * 0.45,
                                  maxWidth: SizeExtension.maxWidth * 0.45),
                              child: SelectableText(state.contact.zaloName)),
                        ],
                      ),
                      dialogEdit(context, title: AppString.textZalo, controller: zaloController,
                          submit: () {
                        cubit.updatePositionAddress(zalo: zaloController.text);
                      },
                          icon: zaloController.text.isEmpty
                              ? iconAdd()
                              : handleEditDelete(state, event: () async {
                                  await cubit.removeAddPosGroupRela(id: state.contact.id, zalo: 1);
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
                      "Zalo ID:",
                      buildZaloID(state),
                      dialogEdit(context,
                          title: translation(context).position,
                          controller: zaloController, submit: () {
                        cubit.updatePositionAddress(
                            position: zaloController.text, idKey: widget.idKey);
                      }, icon: const SizedBox()),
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
                            itemTags('${state.contact.relationTitle} ',
                                state.contact.relationColor.HexToColor(), state, "Relationship")
                          ]),
                          dialogRelation(context, state, title: translation(context).relationship,
                              submit: () async {
                            print('have data relation');
                            // await cubit.addRelationship(
                            //     state.idRelationship, state.contact.id);
                          }),
                          state)
                      : _buildItem(
                          '${translation(context).relationship}:',
                          const Text(''),
                          dialogRelation(context, state, title: translation(context).relationship,
                              submit: () async {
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
                      SelectableText(
                          DateCommon.convertTimeStampToHumanDate(state.contact.dateCreate)),
                      const SizedBox(),
                      state),
                  _buildItem("${translation(context).createdby}:",
                      SelectableText(state.contact.createByUpdate), const SizedBox(), state)
                ]),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<dynamic> handleDialogCallZcc(BuildContext context, Contact contact, String zaloId) {
    List<String> listId = contact.zaloId.split(',');

    log('list idd $listId');
    return showAdaptiveActionSheet(
        context: context,
        title: Text(translation(context).selectZaloToCall,
            textAlign: TextAlign.center,
            style:
                const TextStyle(fontSize: 18.0, color: Colors.black, fontWeight: FontWeight.w500)),
        androidBorderRadius: 30,
        actions: <BottomSheetAction>[
          for (var item in contact.zaloConfig)
            BottomSheetAction(
                title: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ClipOval(child: Image.network(item.avatar, width: 30, height: 30)),
                      SizedBox(
                          width: SizeExtension.maxWidth * 0.7,
                          child: Text(item.page,
                              style: const TextStyle(color: Colors.blue, fontSize: 18)))
                    ]),
                onPressed: (context) {
                  validateAndCall("${item.prefix}$zaloId");
                }),
        ],
        cancelAction: CancelAction(title: Text(translation(context).cancel)));
  }

  void validateAndCall(String phone) {
    if (SipCubit.instance.helper.registered) {
      Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) =>
                      CallingPage(isCallOut: true, extension: phone, displayName: phone)))
          .whenComplete(() => Navigator.of(context).pop());
    } else {
      Navigator.pop(context);
      MySnackBar.showSnackBar(context,
          title: translation(context).invalidSipState, color: Colors.red);
    }
  }

  handleEditDelete(ContactsState state, {required Function event}) {
    return Row(children: [
      GestureDetector(
          onTap: () async {
            await event();
          },
          child: const Icon(Icons.highlight_remove, color: Colors.grey, size: 20)),
      const SizedBox(width: 10.0),
      const Padding(
          padding: EdgeInsets.only(left: 4.0),
          child: Icon(Icons.edit, color: Colors.grey, size: 18))
    ]);
  }

  iconAdd() => const Icon(Icons.add_circle_outline, color: Colors.grey, size: 20);

  _buildItemGroup(dynamic title, var color, ContactsState state) {
    return IntrinsicWidth(
        child: Container(
            decoration: BoxDecoration(
                color: color, borderRadius: const BorderRadius.all(Radius.circular(12.0))),
            padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 10.0),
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
                        await cubit.removeAddPosGroupRela(id: state.contact.id, deleteGroup: 1);
                      },
                      child: const Padding(
                          padding: EdgeInsets.only(left: 4.0),
                          child: Icon(Icons.highlight_remove_sharp, size: 15, color: kWhiteColor)))
            ])));
  }

  final GlobalKey<ScaffoldState> navigatorKey = GlobalKey<ScaffoldState>();
  Map<String, dynamic> fakeDataPhone = {
    "config_hide": {
      "contact": {
        "fullname": "full",
        "phone": {"start": 2, "replace": 5},
        "email": {"start": 2, "replace": 8}
      }
    }
  };
  _buildItemPhone(BuildContext context,
      {required String number, required ContactsState state, required int index}) {
    //condition hide information
    String phoneOriginal = number;
    ContactHide data = authPermission
        .hideInformation('config_hide'); //['config_hide']['contact']['phone']['start'] as int;
    if (data.phone != const DataReplace.empty()) {
      number = number.replaceRange(data.phone.start, data.phone.replace, '*' * data.phone.replace);
    }

    return Container(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
        // crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
              // child: SelectableText(
              // child: SelectableText(authPermission.IsView('hide_phone') ? showPhone : number,
              child: Row(
            children: [
              ConstrainedBox(
                  constraints: BoxConstraints(minWidth: SizeExtension.maxWidth * 0.4),
                  child: SelectableText(number,
                      style: const TextStyle(fontSize: 13, overflow: TextOverflow.ellipsis))),
              if ((state.isEdit == false))
                // GestureDetector(
                //   onTap: () {
                //     showModalBottomSheet(
                //         shape: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(width: 0.2)),
                //         context: context,
                //         builder: (context) => Container(
                //               child: Column(
                //                 children: [
                //                   Padding(
                //                     padding: const EdgeInsets.symmetric(vertical: 12.0),
                //                     child: Text(
                //                       'List phone and Zalo ID',
                //                       style: TextStyle(fontSize: 18),
                //                     ),
                //                   )
                //                 ],
                //               ),
                //             ));
                //   },
                //   child: Padding(
                //     padding: const EdgeInsets.only(right: 10.0),
                //     child: Image.asset('assets/images/zalo_icon.png', width: 26, height: 26),
                //   ),
                // ),
                GestureDetector(
                    onTap: () {
                      if (!isValidPhoneNumber(phoneOriginal)) {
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
                                            backgroundColor:
                                                MaterialStateProperty.all(Colors.green)),
                                        child: Text(translation(context).submit,
                                            style: const TextStyle(color: kWhiteColor)))
                                  ]);
                            });
                      } else {
                        customSnackBar(context, number, phoneOriginal);
                      }
                    },
                    child: (state.isEdit == false)
                        ? Container(
                            padding: const EdgeInsets.all(6.0),
                            decoration: const BoxDecoration(
                                color: Colors.green,
                                borderRadius: BorderRadius.all(Radius.circular(20.0))),
                            child: const Icon(Icons.call, color: Colors.white, size: 13))
                        : const SizedBox()),
              if ((state.isEdit == false))
                GestureDetector(
                    onTap: () {
                      cubit.updatePhoneNumber(phoneOriginal);
                      showDialog(
                          context: context,
                          builder: (context) {
                            return BlocProvider.value(value: cubit, child: dialogContent(context));
                          });
                    },
                    child: Container(
                        padding: EdgeInsets.only(left: 10),
                        child: const Icon(Icons.maps_ugc, color: kThemeApp, size: 26))),
            ],
          )),
          (state.isEdit == true && authPermission.IsEdit('contact'))
              ? Row(
                  children: [
                    dialogEditItems(context,
                        index: index,
                        content: number,
                        title: translation(context).phone, submit: () {
                      // print('NUMBBER $number');
                      cubit.updatePhoneEmail(id: state.contact.id, indexPhone: index);
                    }),
                    const SizedBox(width: 8.0),
                    GestureDetector(
                      child:
                          const Icon(Icons.highlight_remove_rounded, color: Colors.grey, size: 20),
                      onTap: () {
                        cubit.deletePhone(index);
                      },
                    ),
                    const SizedBox(width: 12.0),
                    // dialogEditItems(context,
                    //     title: AppString.textPhone, content: "", submit: () {
                    //   cubit.createNewPhone(id: widget.id);
                    // }, icon: Icon(null))
                  ],
                )
              : const SizedBox()
        ],
      ),
    );
  }

  Widget dialogContent(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Stack(
        children: <Widget>[
          Container(
            margin: const EdgeInsets.only(top: 13.0, right: 12.0, left: 12.0),
            padding: EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.rectangle,
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: BlocBuilder<ContactsCubit, ContactsState>(builder: (context, state) {
              return SizedBox(
                width: double.infinity,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const SizedBox(height: 10.0),
                  Text(translation(context).pleaseSelectAnOption,
                      style: const TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10.0),
                  TextButton(
                      style: ButtonStyle(
                          shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                              RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6.0),
                                  side: const BorderSide(color: k9E9E9E)))),
                      child: const Text('SMS', style: TextStyle(color: kThemeApp)),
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
                                    bottom: MediaQuery.of(context).viewInsets.bottom),
                                child: BlocProvider.value(value: cubit, child: ItemSMS()),
                              );
                            });
                      }),
                  TextButton(
                      style: ButtonStyle(
                          shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                              RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6.0),
                                  side: const BorderSide(color: k9E9E9E)))),
                      onPressed: state.fieldOA.key.isEmpty
                          ? () {}
                          : () {
                              Navigator.of(context).pop();
                              showModalBottomSheet(
                                      shape: const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.only(
                                              topLeft: Radius.circular(20.0),
                                              topRight: Radius.circular(20.0))),
                                      isDismissible: false,
                                      isScrollControlled: true,
                                      builder: (context) {
                                        return Padding(
                                            padding: EdgeInsets.only(
                                                bottom: MediaQuery.of(context).viewInsets.bottom),
                                            child: BlocProvider.value(
                                                // create: (context) =>
                                                //     ContactsCubit(ContactsRepo()),
                                                value: cubit,
                                                child: const ItemZNS()));
                                      },
                                      context: context)
                                  .then((value) {
                                cubit.clearFields();
                              });
                            },
                      child: state.fieldOA.key.isEmpty
                          ? Row(mainAxisSize: MainAxisSize.min, children: [
                              Text('${translation(context).loading} ZNS'),
                              const SizedBox(width: 5.0),
                              const SizedBox(
                                  height: 18.0,
                                  width: 18.0,
                                  child: CircularProgressIndicator(color: kThemeApp))
                            ])
                          : const Text('ZNS', style: TextStyle(color: Colors.blue))),
                  const SizedBox(height: 20.0)
                ]),
              );
            }),
          ),
          Positioned(
            right: 0.0,
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).pop();
              },
              child: Align(
                alignment: Alignment.topRight,
                child: CircleAvatar(
                  radius: 14.0,
                  backgroundColor: Colors.deepOrange,
                  child: Icon(Icons.close, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Map<String, dynamic> fakeDataEmail = {'config_hide':{'contact':}};
  _buildItemListToObject(BuildContext context,
      {required String content,
      int? idCompany = 0,
      required String title,
      required int index,
      required ContactsState state,
      bool isCenter = false}) {
    ContactHide data = authPermission
        .hideInformation('config_hide'); //['config_hide']['contact']['phone']['start'] as int;
    if (data.email != const DataReplace.empty()) {
      content = content.replaceRange(data.email.start, 3, '*' * data.email.replace);
      print('consolog content $content');
    }
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isCenter && state.isEdit) SizedBox(width: 60),
            // SizedBox(width: isCenter ? 60 : 0),
            Expanded(
                child: Container(
                    alignment: isCenter ? Alignment.center : Alignment.centerLeft,
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: SelectableText(
                        // authPermission.IsView('hide_contact') ? showEmail : content,
                        content,
                        style: const TextStyle(fontSize: 13)))),
            if (state.isEdit == true)
              Row(children: [
                // if (title == "Company" && title != 'Email')
                /*show hide icon edit*/
                if (title != 'Company')
                  dialogEditItems(context, index: index, title: title, content: content,
                      submit: () {
                    switch (title) {
                      case 'Email':
                        cubit.updatePhoneEmail(id: state.contact.id, indexEmail: index);
                        break;
                      case 'Position':
                        break;
                    }
                  }),
                const SizedBox(width: 8.0),
                // if (title !== 'Email')
                InkWell(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                        constraints: BoxConstraints(maxWidth: 30, minWidth: 25),
                        child: const Icon(Icons.highlight_remove_rounded,
                            color: Colors.grey, size: 20)),
                    onTap: () {
                      if (title == "Email") {
                        cubit.deleteEmail(index);
                      } else if (title == "Company") {
                        cubit.deleteCompany(idCompany ?? 0);
                      }
                    }),
                const SizedBox(width: 12.0),
                /*//show hide icon add*/
                if (title == "Company") createNewCompany(context)
                // (title == "Company")
                //     ? createNewCompany(context)
                //     : dialogEditItems(context, title: AppString.textEmail, content: "", submit: () {
                //         if (title == "Email") {
                //           cubit.insertEmail(id: widget.id);
                //         }
                //       }, icon: iconAdd())
              ])
          ],
        )
      ],
    );
  }

  bool isValidEmail(String email) {
    String emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{3,4}$';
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
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 12.0),
                                    child: Text(
                                      translation(context).addnew,
                                      style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 20),
                                    ),
                                  ),
                                  textFieldCreateCompany(
                                      title: translation(context).namest,
                                      controller: nameCompanyCtroller),
                                  textFieldCreateCompany(
                                      title: translation(context).phone,
                                      type: TextInputType.number,
                                      controller: phoneCompanyCtroller),
                                  textFieldCreateCompany(
                                      title: "Email", controller: emailCompanyCtroller),
                                  textFieldCreateCompany(
                                      title: translation(context).address,
                                      controller: addressCompanyCtroller),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                                    TextButton(
                                        child: Text(translation(context).cancel.toUpperCase()),
                                        onPressed: () {
                                          Navigator.pop(context);
                                        }),
                                    TextButton(
                                        child: Text(translation(context).submit.toUpperCase()),
                                        onPressed: () {
                                          if (_formkey.currentState!.validate()) {
                                            Navigator.pop(context);
                                            cubit.createCompany(
                                                textName: nameCompanyCtroller.text,
                                                textPhone: phoneCompanyCtroller.text,
                                                textEmail: emailCompanyCtroller.text,
                                                textAddress: addressCompanyCtroller.text,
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
      {required String title, required TextEditingController controller, TextInputType? type}) {
    controller.clear();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        keyboardType: type ?? TextInputType.text,
        validator: (value) {
          if (value!.isEmpty && title == translation(context).namest ||
              value.isEmpty && title == translation(context).phone) {
            return translation(context).alertEmpty;
          }
          if (title == translation(context).phone && value.length < 8 ||
              title == translation(context).phone && value.length > 15) {
            return translation(context).alertlengthPhone;
          }
          if (title == translation(context).phone) {
            bool hasNonNumeric = containsNonNumeric(value);
            if (hasNonNumeric == true) {
              return translation(context).alertContainCharacter;
            }
          }
          if (title == "Email" && !value.contains("@") && value.isNotEmpty) {
            return translation(context).alertEmailContain;
          }
          if (title == "Email" && isValidEmail(value) == false && value.isNotEmpty) {
            return translation(context).alertEmailFormat;
          }
        },
        onChanged: (_) {},
        controller: controller,
        decoration: InputDecoration(
            label: (title == translation(context).namest || title == translation(context).phone)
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

  _buildItem(String title, Widget? widget, Widget widget2, ContactsState state) {
    return Container(
      padding: const EdgeInsets.all(10.0),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 100,
          // flex: 3,
          child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        Expanded(
            flex: state.isEdit != true ? 6 : 5,
            child: Container(
                alignment: Alignment.centerLeft,
                child: Padding(
                    padding: const EdgeInsets.only(left: 0), child: widget ?? const Text('-')))),
        if (state.isEdit == true) widget2
      ]),
    );
  }

  _buildItemCompanyEmail(String title, Widget? widget, Widget widget2, ContactsState state) {
    return Container(
      padding: const EdgeInsets.all(10.0),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 100,
          child: Text(
            title.toString(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
            flex: 5,
            child: Container(
                alignment: Alignment.centerLeft,
                child: Padding(
                    padding: const EdgeInsets.only(left: 0.0), child: widget ?? const Text('-')))),
        if (state.isEdit == true) widget2
      ]),
    );
  }

  buildItemPhone(String title, Widget? widget, Widget icon, ContactsState state) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10.0, 6.0, 10.0, 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
            width: 100,
            child: Padding(
                padding: EdgeInsets.only(top: state.isEdit ? 0 : 4.0),
                child:
                    Text(title.toString(), style: const TextStyle(fontWeight: FontWeight.bold)))),
        Expanded(
            flex: state.isEdit != true ? 5 : 5,
            child: Container(
                alignment: Alignment.centerLeft,
                child: Padding(
                    padding: const EdgeInsets.only(left: 0.0), child: widget ?? const Text('-')))),
        if (state.isEdit == true) icon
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
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => showDialog(
          context: context,
          builder: (BuildContext context) {
            return Form(
              key: _formkey,
              child: AlertDialog(
                backgroundColor: kF4F4F4,
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(20))),
                insetPadding: const EdgeInsets.only(top: 10, bottom: 10, left: 10, right: 10),
                title: Text(title),
                content: TextFormField(
                  validator: (value) {
                    if (value!.isEmpty || value == '') {
                      return translation(context).alertEmpty;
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
                            color: kBlueColor, fontWeight: FontWeight.bold, fontSize: textSmall),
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
                            color: kBlueColor, fontWeight: FontWeight.bold, fontSize: textSmall),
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

  String getTitle(String data) {
    String title = '';
    getLocale().then((value) {
      if (value.languageCode == "vi") {
        if (data == translation(context).phone) {
          title = "Điện thoại";
        } else if (data == translation(context).namest) {
          title = "Họ tên";
        }
      } else {
        if (data == translation(context).phone) {
          title = "Phone";
        } else if (data == translation(context).namest) {
          title = "Name";
        }
      }
    });
    return title;
  }

  dialogEditItems(BuildContext context,
      {required String title,
      required String content,
      required Function submit,
      int? index,
      Widget? icon}) {
    return InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => showDialog(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext context) {
              return AlertDialog(
                  backgroundColor: kF4F4F4,
                  shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(20))),
                  insetPadding: const EdgeInsets.only(top: 10, bottom: 10, left: 10, right: 10),
                  title: Text(title),
                  content: Form(
                    key: _formkey,
                    child: TextFormField(
                      keyboardType: title == translation(context).phone
                          ? TextInputType.number
                          : TextInputType.text,
                      validator: (value) {
                        if (value!.isEmpty || value == '') {
                          return translation(context).alertEmpty;
                        } else if (title == "Email" &&
                            isValidEmail(value) == false &&
                            value.isNotEmpty) {
                          return translation(context).alertEmailFormat;
                        } else if (title == "Email" && !value.contains("@")) {
                          return translation(context).alertEmailContain;
                        } else if (title == translation(context).phone && value.length < 8 ||
                            title == translation(context).phone && value.length > 15) {
                          return translation(context).alertlengthPhone;
                        }
                        if (title == translation(context).phone) {
                          bool hasNonNumeric = containsNonNumeric(value);
                          if (hasNonNumeric == true) {
                            return translation(context).alertContainCharacter;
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
                            cubit.updateContact(company: value, index: index);
                            break;
                          case AppString.textPhone || "Điện thoại":
                            if (content.isNotEmpty) {
                              cubit.updateContact(phone: value, index: index);
                            } else {
                              cubit.updateNewPhone(phone: value);
                            }
                            break;
                          case AppString.textEmail:
                            if (content.isNotEmpty) {
                              cubit.updateContact(email: value, index: index);
                            } else {
                              cubit.updateNewEmail(email: value);
                            }
                            break;
                          case AppString.textPosition:
                            cubit.updateContact(position: value, index: index);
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
                            child: Text(translation(context).cancel.toUpperCase(),
                                style: TextStyle(
                                    color: kBlueColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: textSmall)))),
                    Padding(
                        padding: const EdgeInsets.only(right: 25, bottom: 15),
                        child: GestureDetector(
                            onTap: () {
                              if (_formkey.currentState!.validate()) {
                                submit();
                                Navigator.pop(context);
                              }
                            },
                            child: Text(translation(context).submit.toUpperCase(),
                                style: TextStyle(
                                    color: kBlueColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: textSmall))))
                  ]);
            }),
        child: Container(
            constraints: BoxConstraints(maxWidth: 30, minWidth: 25),
            child: icon ?? const Icon(Icons.edit, size: 18, color: k9E9E9E)));
  }

  dialogChip(BuildContext context, ContactsState state, {required title, required bool isTag}) {
    return GestureDetector(
      onTap: () => showGeneralDialog(
          context: context,
          barrierDismissible: true,
          barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
          barrierColor: Colors.black45,
          transitionDuration: const Duration(milliseconds: 200),
          pageBuilder:
              (BuildContext buildContext, Animation animation, Animation secondaryAnimation) {
            return BlocProvider.value(
              value: cubit,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Container(
                      decoration: const BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(15.0)), color: kF4F4F4),
                      child: DefaultTextStyle(
                          style: const TextStyle(color: Colors.black),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                alignment: Alignment.center,
                                padding: const EdgeInsets.only(top: 20.0, bottom: 0.0),
                                child: Text(title,
                                    style: const TextStyle(
                                        fontSize: 16.0, fontWeight: FontWeight.bold)),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                                child: Card(
                                  elevation: 0,
                                  color: kF4F4F4,
                                  child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                                      child: const Divider(thickness: 1.0, color: Colors.black26)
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
                                height: MediaQuery.of(context).size.height * 0.4,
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
          if (state.tags.isEmpty)
            Container(margin: const EdgeInsets.only(top: 50), child: EmptyData()),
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
                  margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                  padding: const EdgeInsets.all(10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(item.name),
                      Container(
                          color: item.color.toString().HexToColor(), height: 20.0, width: 20.0)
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
          if (state.group.isEmpty)
            Container(margin: const EdgeInsets.only(top: 50), child: EmptyData()),
          for (var item in state.group)
            GestureDetector(
              onTap: () {
                if (item.group_name == state.contact.groupTitle) {
                  cubit.eventFail();
                } else {
                  cubit.addRelationship(idContact: state.contact.id, idGroup: item.id);
                }

                // cubit.changeTag(
                //     data: item.name,
                //     idTag: item.idTag.toString(),
                //     colorTag: item.color);
                Navigator.pop(context);
              },
              child: Container(
                  color: Colors.white,
                  margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                  padding: const EdgeInsets.all(10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(item.group_name),
                      Container(
                          color: item.color.toString().HexToColor(), height: 20.0, width: 20.0)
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
              shape:
                  const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
              insetPadding: const EdgeInsets.all(10),
              title: Column(children: [
                Text(title),
                const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.0),
                    child: Divider(thickness: 1.0, color: Colors.black26))
              ]),
              content: SizedBox(
                  width: 250.0,
                  height: 300.0,
                  child: ListView(padding: EdgeInsets.zero, children: [
                    if (state.relationships.isEmpty)
                      Container(margin: const EdgeInsets.only(top: 50), child: EmptyData()),
                    for (var item in state.relationships)
                      InkWell(
                          onTap: () async {
                            Navigator.pop(context);
                            await cubit.addRelationship(
                                idRelation: item.id, idContact: state.contact.id);
                          },
                          child: Container(
                              color: Colors.grey.shade300,
                              margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                              padding: const EdgeInsets.all(10.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(item.title),
                                  Container(
                                      color: item.color.toString().HexToColor(),
                                      height: 20.0,
                                      width: 20.0)
                                ],
                              ))
                          // Container(
                          //     padding: const EdgeInsets.symmetric(vertical: 8.0),
                          //     margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 8.0),
                          //     decoration: BoxDecoration(color: Colors.grey[350], borderRadius: BorderRadius.circular(12.0)),
                          //     child: Row(children: [
                          //       const SizedBox(width: 20),
                          //       Container(width: 30, height: 30, color: item.color.HexToColor()),
                          //       Expanded(child: Container(padding: const EdgeInsets.only(left: 10), child: Text(item.title)))
                          //     ]))

                          )
                  ])),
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
                          color: kBlueColor, fontWeight: FontWeight.bold, fontSize: textSmall),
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
              shape:
                  const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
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
                                margin: const EdgeInsets.symmetric(vertical: 6.0),
                                decoration: BoxDecoration(
                                    borderRadius: const BorderRadius.all(Radius.circular(8.0)),
                                    color: kF4F4F4),
                                child: Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Row(children: [
                                    const SizedBox(width: 12.0),
                                    CircleAvatar(
                                      backgroundColor: ItemTicket.renderColorAvatar(
                                          item['fullname'].toString().length),
                                      minRadius: 14,
                                      child: Text(item['fullname'][0] ?? ""),
                                    ),
                                    const SizedBox(width: 6.0),
                                    Expanded(
                                        child: Container(
                                            padding: const EdgeInsets.all(10.0),
                                            child: Text(item['fullname'] ?? "null")))
                                  ]),
                                )))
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
                          color: kBlueColor, fontWeight: FontWeight.bold, fontSize: textSmall),
                    ),
                  ),
                )
              ],
            );
          }),
      child: iconAdd(),
    );
  }

  customSnackBar(BuildContext context, String phone, String phoneOriginal) {
    if (!SipCubit.instance.helper.registered) {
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
                  style: const TextStyle(color: Colors.blue, fontSize: 18)),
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
                style: const TextStyle(color: Colors.blue, fontSize: 18),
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
                style: const TextStyle(color: Colors.blue, fontSize: 18),
              ),
              onPressed: (context) {
                Navigator.of(context).pop();
                validateAndCall(phoneOriginal);
              }),
        ],
        cancelAction: CancelAction(title: Text(translation(context).cancel)),
      );
    }
  }

  bool isValidPhoneNumber(String phoneNumber) {
    return RegExp(r'^\d{10,11}$').hasMatch(phoneNumber);
  }
}

// BottomSheetAction buildActionBottom(String phone, String title, bool isHiden) {
//   if (MifoneService.instance.getStateRegistered().contains("RegistrationStateEnum.REGISTRATION_FAILED") ||
//       MifoneService.instance.getStateRegistered().contains("RegistrationStateEnum.NONE") ||
//       MifoneService.instance.getStateRegistered().contains("RegistrationStateEnum.UNREGISTERED")) {}
//   return BottomSheetAction(
//       title: Text(
//         title,
//         style: const TextStyle(color: Colors.blue, fontSize: 18),
//       ),
//       onPressed: (context) async {
//         final url = 'tel:$phone';
//         if (await canLaunch(url)) {
//           await launch(url);
//         } else {
//           throw 'Không thể gọi số điện thoại $url';
//         }
//       });
// }
