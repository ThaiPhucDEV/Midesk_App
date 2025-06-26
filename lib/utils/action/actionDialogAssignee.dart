import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/model/home/ticket/ticket/ticket_model.dart';
import '../../bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import '../../lang/l10n/language_constant.dart';
import '../../main.dart';
import '../../service/libs/auths/authorize.dart';
import '../components/item_loading.dart';
import '../../service/status_network/network_service.dart';
import '../../utils/accessories/style/HexColor.dart';
import '../../bloc/ticketNew_bloc/ticket_new_cubit.dart';
import '../../../../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../../utils/components/text_customize.dart';
import '../../model/user/user_locator.dart';
import '../../service/service_singleton.dart';
import '../../utils/app_string.dart';
import '../../utils/funtion_common.dart';
import '../accessories/size/scale_size.dart';
import '../components/widgets/widget_emptydata.dart';
import '../show_hide_info.dart';

class DialogAssignee {
  late TicketsCubit cubitTickets;
  late TicketDetailCubit cubitDetails;
  late TicketNewCubit cubitNew;
  final _debouncer = Debouncers();
  void onSearchDebounce(String text) {
    _debouncer.run(() {
      if (text.isNotEmpty) {
        cubitDetails.setLoading(true);
        cubitDetails
            .searchContactsCubit(data: text)
            .then((value) => cubitDetails.setLoading(false));
      } else {
        cubitDetails.fetchRequester();
      }
    }, milliseconds: 1000);
  }

  actionDialogAssignee(
      {required TicketsState state,
      required BuildContext context,
      required TextEditingController editingController}) {
    var size = MediaQuery.of(context).size;
    cubitTickets = BlocProvider.of<TicketsCubit>(context);

    return showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation,
            Animation secondaryAnimation) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Container(
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(15.0)),
                  color: kF4F4F4,
                ),
                padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 5.0),
                child: DefaultTextStyle(
                    style: const TextStyle(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          alignment: Alignment.center,
                          child: const Text(
                            AppString.textAssignee,
                            style: TextStyle(
                                color: Colors.black,
                                fontSize: 18.0,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        Card(
                          elevation: 0,
                          color: kF4F4F4,
                          child: Container(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 10.0),
                            child: TextFormField(
                              controller: editingController,
                              decoration: InputDecoration(
                                  hintText: AppString.textSearch,
                                  hintStyle: const TextStyle(color: kCFCFCF),
                                  suffixIcon: IconButton(
                                    icon: const Icon(Icons.search),
                                    onPressed: () {},
                                  )),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: size.height * 0.4,
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            itemBuilder: (context, index) => Card(
                              child: ListTile(
                                onTap: () {
                                  cubitTickets.onUpdateDepartmentName(
                                    data: state.departments[index]['team_name']
                                        .toString(),
                                  );
                                  context
                                      .read<TicketsCubit>()
                                      .getTicketByDepartmentCubit(
                                          id: state.departments[index]
                                              ['team_id']);

                                  cubitTickets.updateDepartmentId(
                                      state.departments[index]['team_id']);
                                  cubitTickets.fetchAgentByDepartmentsCubit(
                                      id: state.departments[index]['team_id']);
                                  Navigator.pop(context);
                                },
                                title: Text(
                                  state.departments[index]['team_name']
                                      .toString(),
                                  style: const TextStyle(
                                    color: kAppBar,
                                    fontSize: 16.0,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                leading: const CircleAvatar(
                                    backgroundColor: Colors.amber),
                                subtitle: Text(
                                  state.departments[index]['countAgent']
                                          .toString() +
                                      "\tMembers",
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                //     trailing: const Icon(Icons.arrow_right_sharp),
                              ),
                            ),
                            itemCount: state.departments.length,
                            shrinkWrap: true,
                          ),
                        ),
                        TextButton(
                            onPressed: () {},
                            child: const Text(
                              AppString.btnTakeme,
                              style: TextStyle(color: Colors.blue),
                            ))
                      ],
                    )),
              ),
            ),
          );
        });
  }

  _buildStyleTitle(String title) => Text(title,
      style: const TextStyle(fontWeight: FontWeight.bold, color: k9E9E9E));

  _TextFieldNewRequester(
      {required TextEditingController controller, TextInputType? type}) {
    return SizedBox(
      child: Card(
        elevation: 0,
        color: kF4F4F4,
        child: TextFormField(
            keyboardType: type,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter value';
              }
              return null;
            },
            textInputAction: TextInputAction.next,
            controller: controller,
            style: const TextStyle(fontWeight: FontWeight.bold),
            onChanged: (_) {},
            decoration: InputDecoration(
                suffixIcon: IconButton(
                    onPressed: () {
                      controller.clear();
                    },
                    icon: const Icon(Icons.highlight_remove_sharp)),
                isDense: true,
                focusedBorder: UnderlineInputBorder(
                    borderSide: new BorderSide(color: Colors.grey[350]!)),
                enabledBorder: UnderlineInputBorder(
                    borderSide: new BorderSide(color: Colors.grey[350]!)))),
      ),
    );
  }

  _TextFieldNoCondition(
      {required TextEditingController controller, TextInputType? type}) {
    return SizedBox(
      child: Card(
        elevation: 0,
        color: kF4F4F4,
        child: TextFormField(
            keyboardType: type,
            textInputAction: TextInputAction.next,
            controller: controller,
            style: const TextStyle(fontWeight: FontWeight.bold),
            onChanged: (_) {},
            decoration: InputDecoration(
                suffixIcon: IconButton(
                    onPressed: () {
                      controller.clear();
                    },
                    icon: const Icon(Icons.highlight_remove_sharp)),
                isDense: true,
                focusedBorder: UnderlineInputBorder(
                    borderSide: new BorderSide(color: Colors.grey[350]!)),
                enabledBorder: UnderlineInputBorder(
                    borderSide: new BorderSide(color: Colors.grey[350]!)))),
      ),
    );
  }

  addnewdialog(BuildContext context) {
    return showDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        builder: (context) {
          return BlocBuilder<TicketNewCubit, TicketNewState>(
            builder: (context, state) {
              return Dialog(
                  shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(20.0))),
                  backgroundColor: kF4F4F4,
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: DefaultTextStyle(
                        style: const TextStyle(),
                        child: Form(
                          child: SingleChildScrollView(
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    alignment: Alignment.center,
                                    child: const Text(
                                      AppString.textNewRequester,
                                      style: TextStyle(
                                          color: kBlackColor,
                                          fontSize: 18.0,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.only(bottom: 12.0),
                                    child: Divider(
                                      color: kBlackColor,
                                      thickness: 2,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      _buildStyleTitle(AppString.textFullName),
                                      const Text('*',
                                          style: TextStyle(color: kRedColor))
                                    ],
                                  ),
                                  _TextFieldNewRequester(
                                      controller: TextEditingController()),
                                  Row(
                                    children: [
                                      _buildStyleTitle(AppString.textPhone),
                                      const Text('*',
                                          style: TextStyle(color: kRedColor))
                                    ],
                                  ),
                                  _TextFieldNewRequester(
                                      type: TextInputType.number,
                                      controller: TextEditingController()),
                                  _buildStyleTitle(AppString.textEmail),
                                  _TextFieldNoCondition(
                                      controller: TextEditingController()),
                                  _buildStyleTitle(AppString.textAddress),
                                  _TextFieldNoCondition(
                                      controller: TextEditingController()),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(),
                                      TextButton(
                                          onPressed: () {
                                            // if (_formKey.currentState!
                                            //     .validate()) {
                                            //   NewContact data = NewContact(
                                            //       fullname:
                                            //           txtRequesterName.text,
                                            //       phone: txtRequesterPhone.text,
                                            //       email: txtRequesterEmail.text,
                                            //       address:
                                            //           txtRequesterAddress.text);

                                            //   cubit
                                            //       .createRequester(data)
                                            //       .then((value) {
                                            //     // cubit.changeRequest(
                                            //     //     data: data.fullname);

                                            //     txtRequesterName.clear();
                                            //     txtRequesterPhone.clear();
                                            //     txtRequesterEmail.clear();
                                            //     txtRequesterAddress.clear();
                                            //     Navigator.pop(context);
                                            //   });
                                            // }
                                          },
                                          child: const Text(
                                            AppString.textSubmit,
                                            style:
                                                TextStyle(color: Colors.blue),
                                          )),
                                    ],
                                  )
                                ]),
                          ),
                        )),
                  ));
            },
          );
        });
  }

  buildActionRequest(
      {required BuildContext context,
      required String title,
      required TicketDetailState state,
      required TextEditingController textController2}) {
    var user = locator.get<UserLocator>().getUser();
    var id = user.data_user.agent_id;
    cubitDetails = BlocProvider.of<TicketDetailCubit>(context);
    // state.loading = true;
    cubitDetails
        .fetchRequester()
        .then((value) => cubitDetails.setLoading(false));

    var contactHide = Authorize().hideInformation('config_hide');
    return showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation,
            Animation secondaryAnimation) {
          return BlocProvider.value(
            value: cubitDetails,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Container(
                  decoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(15.0)),
                      color: kF4F4F4),
                  padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 0.0),
                  child: DefaultTextStyle(
                      style: const TextStyle(),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title.toString(),
                            style: const TextStyle(
                                color: Colors.black,
                                fontSize: 18.0,
                                fontWeight: FontWeight.bold),
                          ),
                          Card(
                            elevation: 0,
                            color: kF4F4F4,
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10.0),
                              // padding: const EdgeInsets.all(10.0),
                              child: TextFormField(
                                controller: textController2,
                                onChanged: onSearchDebounce,
                                // controller: txtQuery,
                                decoration: InputDecoration(
                                    hintText: translation(context).search,
                                    hintStyle: const TextStyle(color: kCFCFCF),
                                    suffixIcon: IconButton(
                                      icon: const Icon(Icons
                                          .highlight_remove_sharp), //icon search
                                      onPressed: () {
                                        textController2.clear();
                                        cubitDetails.fetchRequester();
                                        //
                                        // cubitDetails
                                        //     .searchContactsCubit(data: textController2.text)
                                        //     .then((value) => cubitDetails.setLoading(false));
                                      },
                                    )),
                              ),
                            ),
                          ),
                          BlocBuilder<TicketDetailCubit, TicketDetailState>(
                              builder: (context, state) {
                            if (MyApp.network != NetworkStatus.connect) {
                              return SizedBox(
                                  height: SizeScreen.maxHeight * 0.4,
                                  child: EmptyData(
                                    height: 60.0,
                                    changeTitle: translation(context)
                                        .textSearchFailNameContact,
                                    width: 60.0,
                                  ));
                            }
                            if (state.loading) {
                              return const SizedBox(
                                  height: 400,
                                  child: Center(
                                      child: CircularProgressIndicator()));
                            }

                            if (state.ticketStatus == StatusDetail.success) {
                              return state.contacts.data.isNotEmpty
                                  ? SizedBox(
                                      height: 400,
                                      child: ListView.builder(
                                          padding: EdgeInsets.zero,
                                          itemBuilder: (context, index) {
                                            return Card(
                                                child: ListTile(
                                                    onTap: () {
                                                      cubitDetails
                                                          .changeRequest(
                                                              ticket:
                                                                  state.ticket,
                                                              name: state
                                                                  .contacts
                                                                  .data[index]
                                                                  .fullname,
                                                              idRequester: state
                                                                  .contacts
                                                                  .data[index]
                                                                  .id)
                                                          .whenComplete(() {
                                                        // cubitDetails.changeIdRequester(idRequest: state.contacts.data[index].id);
                                                        return cubitDetails
                                                            .isSend(
                                                                isRequester:
                                                                    true);
                                                      });
                                                      Navigator.pop(context);
                                                    },
                                                    title: Text(
                                                      ShowHideInfo
                                                          .maskPhoneNumber(state
                                                              .contacts
                                                              .data[index]
                                                              .fullname),
                                                      style: const TextStyle(
                                                        color: kAppBar,
                                                        fontSize: 16.0,
                                                      ),
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                    leading: CircleAvatar(
                                                        backgroundColor:
                                                            Colors.blue,
                                                        child: (state
                                                                    .contacts
                                                                    .data[index]
                                                                    .fullname !=
                                                                '')
                                                            ? Text(state
                                                                .contacts
                                                                .data[index]
                                                                .fullname[0]
                                                                .toString())
                                                            : const Text('1')),
                                                    subtitle: state.contacts.data[index].email ==
                                                            ""
                                                        ? Text(translation(context)
                                                            .noEmail)
                                                        : contactHide.email !=
                                                                const DataReplace
                                                                    .empty()
                                                            ? Text(ShowHideInfo.maskEmail(state.contacts.data[index].email),
                                                                maxLines: 2,
                                                                overflow: TextOverflow
                                                                    .ellipsis)
                                                            : Text(state.contacts.data[index].email,
                                                                maxLines: 2,
                                                                overflow: TextOverflow.ellipsis)));
                                          },
                                          itemCount: state.contacts.data.length,
                                          shrinkWrap: true))
                                  : SizedBox(
                                      height: 400,
                                      child: EmptyData(
                                        height: 60,
                                        width: 60,
                                        changeTitle: translation(context)
                                            .textSearchFailNameContact,
                                      ));
                            }
                            if (state.ticketStatus ==
                                StatusDetail.failureSearch) {
                              return SizedBox(
                                  height: 400.0,
                                  child: Center(
                                      child: Text(state.mess,
                                          style: TextStyleCustom
                                              .dynamicLightTextStyle(
                                                  fontStyle: FontStyle.italic,
                                                  fontSize: 13,
                                                  fontWeight:
                                                      FontWeight.w300))));
                            }
                            return const SizedBox(
                                height: 400.0,
                                child:
                                    Center(child: CircularProgressIndicator()));
                          }),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(''),
                                // TextButton(
                                //     onPressed: () {
                                //       // addnewdialog();
                                //       Navigator.of(context).pop();
                                //       addnewdialog(context);
                                //     },
                                //     child: Row(
                                //       children: const [
                                //         CircleAvatar(
                                //           backgroundColor: Colors.blue,
                                //           radius: 10.0,
                                //           child: Icon(Icons.add, size: 14.0),
                                //         ),
                                //         Padding(
                                //           child: Text(AppString.btnAddnew),
                                //           padding: EdgeInsets.only(left: 5.0),
                                //         )
                                //       ],
                                //     )),
                                TextButton(
                                    onPressed: () async {
                                      final name = locator
                                          .get<UserLocator>()
                                          .getUser()
                                          .data_user;
                                      cubitDetails.changeIdRequester(
                                          idRequest: id);
                                      cubitDetails.changeRequest(
                                          name: name.fullname,
                                          ticket: state.ticket);
                                      cubitDetails.isSend();
                                      //  _cubit.changeIdRequester(idRequest: id);
                                      Navigator.pop(context);
                                    },
                                    child: Text(
                                      translation(context).takeme,
                                      style:
                                          const TextStyle(color: Colors.blue),
                                    ))
                              ],
                            ),
                          )
                        ],
                      )),
                ),
              ),
            ),
          );
        });
  }

  dialogAssigneeDetail(
      {required BuildContext context,
      required String idTicket,
      required TicketDetailState state,
      TextEditingController? editingController}) {
    var size = MediaQuery.of(context).size;
    cubitDetails = BlocProvider.of<TicketDetailCubit>(context);
    return showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation,
            Animation secondaryAnimation) {
          cubitDetails
              .fetchDepartmentsCubit()
              .then((value) => cubitDetails.setLoading(false));
          editingController?.clear();
          return BlocProvider.value(
            value: cubitDetails,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 5.0),
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(15.0)),
                    color: kF4F4F4,
                  ),
                  child: DefaultTextStyle(
                      style: const TextStyle(),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            alignment: Alignment.center,
                            child: Text(
                              translation(context).assignee,
                              style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 18.0,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          Card(
                            elevation: 0,
                            color: kF4F4F4,
                            child: TextFormField(
                              controller: editingController,
                              onChanged: (data) {
                                _debouncer.run(() {
                                  if (data.isEmpty) {
                                    cubitDetails.fetchDepartmentsCubit().then(
                                        (value) =>
                                            cubitDetails.setLoading(false));
                                  } else {
                                    cubitDetails
                                        .fetchDepartmentsCubit(
                                            name: editingController?.text)
                                        .then((value) =>
                                            cubitDetails.setLoading(false));
                                  }
                                }, milliseconds: 1000);
                              },
                              decoration: InputDecoration(
                                  hintText: AppString.textSearch,
                                  hintStyle: const TextStyle(color: kCFCFCF),
                                  suffixIcon: IconButton(
                                    icon: const Icon(Icons.highlight_remove),
                                    onPressed: () {
                                      editingController?.clear();
                                      cubitDetails.fetchDepartmentsCubit().then(
                                          (value) =>
                                              cubitDetails.setLoading(false));
                                    },
                                  )),
                            ),
                            // Container(
                            //     padding: const EdgeInsets.symmetric(horizontal: 10.0),
                            //     child: const Divider(
                            //       thickness: 1.0,
                            //       color: Colors.black26,
                            //     )),
                          ),
                          BlocBuilder<TicketDetailCubit, TicketDetailState>(
                            builder: (context, state) {
                              if (MyApp.network != NetworkStatus.connect) {
                                return SizedBox(
                                    height: size.height * 0.4,
                                    child: EmptyData(
                                      height: 60.0,
                                      changeTitle: translation(context)
                                          .textSearchFailNameContact,
                                      width: 60.0,
                                    ));
                              }
                              if (state.loading) {
                                return SizedBox(
                                    height: size.height * 0.4,
                                    child: const Center(
                                        child: CircularProgressIndicator()));
                              } else {
                                return (state.departments.isEmpty)
                                    ? SizedBox(
                                        height: size.height * 0.4,
                                        child: EmptyData(
                                          height: 60.0,
                                          changeTitle: translation(context)
                                              .textSearchFailNameContact,
                                          width: 60.0,
                                        ))
                                    : SizedBox(
                                        height: size.height * 0.4,
                                        child: ListView.builder(
                                          padding: EdgeInsets.zero,
                                          itemBuilder: (context, index) => Card(
                                            child: ListTile(
                                              onTap: () {
                                                Navigator.pop(context);
                                                if (state.departments[index]
                                                        .countAgent !=
                                                    0) {
                                                  dialogAgent(cubitDetails,
                                                      idTicket: idTicket,
                                                      id: state
                                                          .departments[index]
                                                          .teamId,
                                                      context: context,
                                                      name: state
                                                          .departments[index]
                                                          .teamName);
                                                }
                                              },
                                              title: Text(
                                                state.departments[index]
                                                    .teamName,
                                                style: const TextStyle(
                                                  color: kAppBar,
                                                  fontSize: 16.0,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              leading: CircleAvatar(
                                                  backgroundColor: Colors.amber,
                                                  child: Text(state
                                                      .departments[index]
                                                      .teamName[0])),
                                              subtitle: state.departments[index]
                                                              .countAgent ==
                                                          null ||
                                                      state.departments[index]
                                                              .countAgent ==
                                                          0
                                                  ? Text(
                                                      "0\t${translation(context).members}",
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    )
                                                  : Text(
                                                      "${state.departments[index].countAgent}\t${translation(context).members}",
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                              trailing: state.departments[index]
                                                          .countAgent ==
                                                      0
                                                  ? null
                                                  : const Icon(
                                                      Icons.arrow_right_sharp),
                                            ),
                                          ),
                                          itemCount: state.departments.length,
                                          shrinkWrap: true,
                                        ),
                                      );
                              }
                            },
                          ),
                          TextButton(
                              onPressed: () {
                                final user = locator
                                    .get<UserLocator>()
                                    .getUser()
                                    .data_user;
                                cubitDetails.changeName(
                                    ticket: state.ticket, name: user.fullname);
                                cubitDetails.changeIdAgent(
                                    idAgent: user.agent_id);
                                //     .then((value) {
                                //   cubitDetails.updateAssignAgent(
                                //       id: int.parse(idTicket), idAgent: id);
                                // }
                                // );
                                print("change agent_id: ${user.agent_id}");
                                Navigator.pop(locator<NavigationService>()
                                    .navigatorKey
                                    .currentContext!);
                              },
                              child: Text(
                                translation(context).takeme,
                                style: const TextStyle(color: Colors.blue),
                              ))
                        ],
                      )),
                ),
              ),
            ),
          );
        });
  }

  dialogAgent(TicketDetailCubit cubit,
      {required BuildContext context,
      required int id,
      required String idTicket,
      String name = ''}) {
    cubitDetails.eventAssignTeamID = id;
    print("ID----------------: ${cubitDetails.eventAssignTeamID}");
    cubitDetails = BlocProvider.of<TicketDetailCubit>(context);
    bool check = true;
    cubitDetails
        .fetchAgentByDepartmentsCubit(id: id)
        .then((value) => check = false);
    //init ContactHide
    ContactHide data = Authorize().hideInformation(
        'config_hide'); //['config_hide']['contact']['phone']['start'] as int;

    showGeneralDialog(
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
              child: BlocBuilder<TicketDetailCubit, TicketDetailState>(
                  builder: (context, state) {
                return Dialog(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Container(
                        decoration: BoxDecoration(
                          borderRadius:
                              const BorderRadius.all(Radius.circular(15.0)),
                          color: '#F4F4F4'.HexToColor(),
                        ),
                        //  padding: EdgeInsets.all(15.0),   padding: EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 0.0),
                        padding: const EdgeInsets.all(20.0),
                        child: DefaultTextStyle(
                            style: const TextStyle(),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Container(
                                      margin: const EdgeInsets.only(bottom: 10),
                                      alignment: Alignment.center,
                                      child: Text(
                                        name,
                                        style: const TextStyle(
                                            color: Colors.black,
                                            fontSize: 18.0,
                                            fontWeight: FontWeight.bold),
                                      )),
                                  const Divider(
                                      thickness: 1.0, color: Colors.black26),
                                  // Card(
                                  //   elevation: 0,
                                  //   color: '#F4F4F4'.HextoColor(),
                                  //   child: Container(
                                  //     padding: EdgeInsets.symmetric(horizontal: 10.0),

                                  //     //    padding: const EdgeInsets.all(10.0),
                                  //     child: TextFormField(
                                  //       decoration: InputDecoration(
                                  //           hintText: 'Search',
                                  //           hintStyle: TextStyle(
                                  //               color: '#CFCFCF'.HextoColor()),
                                  //           suffixIcon: IconButton(
                                  //             color: Colors.green,
                                  //             icon: const Icon(Icons.search),
                                  //             onPressed: () {},
                                  //           )),
                                  //     ),
                                  //   ),
                                  // ),
                                  SizedBox(
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.37,
                                      child: check == true
                                          ? const Center(
                                              child:
                                                  CircularProgressIndicator(),
                                            )
                                          : ListView.builder(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 5),
                                              itemBuilder: (context, index) {
                                                return state.agents.isEmpty
                                                    ? const Text('Empty data')
                                                    : Card(
                                                        child: ListTile(
                                                            onTap: () {
                                                              print(
                                                                  "changeName------");
                                                              // cubitDetails
                                                              //     .updateAssignAgent(
                                                              //         id: int.parse(idTicket),
                                                              //         idAgent: state
                                                              //             .agents[index]['id'])
                                                              // .whenComplete(() =>
                                                              cubitDetails.changeIdAgent(
                                                                  idAgent: state
                                                                          .agents[
                                                                      index]['id']);
                                                              cubitDetails.changeName(
                                                                  ticket: state
                                                                      .ticket,
                                                                  name: state.agents[
                                                                          index]
                                                                      [
                                                                      'fullname']);
                                                              cubitDetails
                                                                  .isSend();
                                                              // );
                                                              Navigator.pop(
                                                                  context);
                                                            },
                                                            title: Text(
                                                              state.agents[
                                                                          index]
                                                                      [
                                                                      'fullname'] ??
                                                                  "null name",
                                                              style: TextStyle(
                                                                color: '#69BC86'
                                                                    .HexToColor(),
                                                                fontSize: 16.0,
                                                              ),
                                                              maxLines: 2,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            ),
                                                            leading: CircleAvatar(
                                                                maxRadius: 16,
                                                                backgroundColor:
                                                                    Colors.red,
                                                                child: Text(state
                                                                            .agents[
                                                                        index][
                                                                    'fullname'][0])),
                                                            subtitle:
                                                                // data.email == const DataReplace.empty()
                                                                //     ?
                                                                Text(
                                                              state.agents[
                                                                          index]
                                                                      [
                                                                      'email'] ??
                                                                  "null email",
                                                              maxLines: 2,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            )
                                                            // : Text(state.agents[index]['email'].toString().replaceRange(
                                                            //     data.phone.start, data.phone.replace, '*' * data.phone.replace)),
                                                            ),
                                                      );
                                              },
                                              itemCount: state.agents.length,
                                              shrinkWrap: true))
                                ]))));
              }));
        });
  }

  buildItemLabel(
      {required List<dynamic> labels,
      required BuildContext context,
      required Ticketdetail tickets,
      required String id,
      required TicketDetailState state}) {
    cubitDetails = BlocProvider.of<TicketDetailCubit>(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: BlocBuilder<TicketDetailCubit, TicketDetailState>(
        builder: (context, state) {
          if (state.ticketStatus == StatusDetail.loading) {
            return ItemLoading(title: 'title');
          }
          if (state.ticketStatus == StatusDetail.success) {
            return ListView.builder(
                padding: EdgeInsets.zero,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      cubitDetails
                          .updateLabelTicketCubit(
                              newName: labels[index]['name'],
                              idLabel: labels[index]['id'],
                              id: state.ticket.id)
                          .whenComplete(() => cubitDetails.fetchTicket(id: id));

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
                          Text(labels[index]['name'].toString()),
                          const Icon(Icons.arrow_right)
                        ],
                      ),
                    ),
                  );
                },
                itemCount: labels.length,
                shrinkWrap: true);
          }
          return ItemLoading(title: 'title');
        },
      ),
    );
  }

  buildItemLabelChild(
      BuildContext context, List title, List<dynamic> length, Widget widget) {
    return ListView.builder(
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              //ScaffoldMessenger.of(context).showSnackBar(
              //   SnackBar(content: Text(_categorychild[index].toString())));

              Navigator.pop(context);
            },
            child: Container(
              color: Colors.white,
              margin:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
              padding: const EdgeInsets.all(10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [Text(title[index].toString()), widget],
              ),
            ),
          );
        },
        itemCount: length.length,
        shrinkWrap: true);
  }

  buildItemTag(
      {required BuildContext context,
      required List<dynamic> tags,
      required int idTicket,
      required String id,
      dynamic color}) {
    cubitDetails = context.read<TicketDetailCubit>();

    return SizedBox(
        child: ListView(padding: EdgeInsets.zero, shrinkWrap: true, children: [
      for (var item in tags)
        GestureDetector(
          onTap: () {
            cubitDetails
                .updateTagCubit(
                    tag: item, idTag: item['id'], idTicket: idTicket)
                .whenComplete(() => cubitDetails.getTagsCubit())
                .whenComplete(
                    () => cubitDetails.fetchTicket(id: id, refresh: false));
            Navigator.pop(context);
          },
          child: Container(
              color: Colors.white,
              margin:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
              padding: const EdgeInsets.all(10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(item['name'].toString()),
                  Container(
                    color: item['color'].toString().HexToColor(),
                    height: 20.0,
                    width: 20.0,
                  )
                ],
              )),
        )
    ]));
  }
}
