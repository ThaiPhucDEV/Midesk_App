import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_seemore/ticket_seemore_cubit.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/model/home/ticket/ticket/ticket_model.dart';
import 'package:midesk/model/user/User.dart';

import '../accessories/style/HexColor.dart';
import '../bloc/ticketNew_bloc/ticket_new_cubit.dart';
import '../bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import '../../../../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../components/text_customize.dart';
import '../utils/app_string.dart';
import '../utils/preference_utils.dart';
import 'actionStatus.dart';

class DialogAssignee {
  late TicketsCubit cubitTickets;
  late TicketSeemoreCubit cubitSeemore;
  late TicketDetailCubit cubitDetails;
  late TicketNewCubit cubitNew;
  var action = actionChangeStatus();

  var userMap = jsonDecode(PreferenceUtils.getString("profile")!);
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
                padding: EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 5.0),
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
                            padding: EdgeInsets.symmetric(horizontal: 10.0),
                            child: TextFormField(
                              controller: editingController,
                              decoration: InputDecoration(
                                  hintText: AppString.textSearch,
                                  hintStyle: TextStyle(color: kCFCFCF),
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
                                  context.read<TicketsCubit>().reloadName(
                                        data: state.departments[index]
                                                ['team_name']
                                            .toString(),
                                      );
                                  context
                                      .read<TicketsCubit>()
                                      .getTicketByDepartmentCubit(
                                          id: state.departments[index]
                                              ['team_id']);

                                  cubitTickets.realoadData(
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

  buildActionRequest(
      {required BuildContext context,
      required String title,
      required TicketDetailState state,
      required TextEditingController textController2}) {
    var user = User.fromJson(userMap!);
    var id = user.data_user.agent_id;
    cubitDetails = BlocProvider.of<TicketDetailCubit>(context);
    state.loading = true;
    cubitDetails
        .fetchRequester()
        .then((value) => cubitDetails.setLoading(false));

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
                  decoration: BoxDecoration(
                      borderRadius:
                          const BorderRadius.all(Radius.circular(15.0)),
                      color: kF4F4F4),
                  padding: EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 0.0),
                  child: DefaultTextStyle(
                      style: const TextStyle(),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            child: Text(
                              title.toString(),
                              style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 18.0,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          Card(
                            elevation: 0,
                            color: kF4F4F4,
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 10.0),
                              // padding: const EdgeInsets.all(10.0),
                              child: TextFormField(
                                controller: textController2,
                                onChanged: (_) {
                                  // _onSearchChange(textController);
                                },
                                // controller: txtQuery,
                                decoration: InputDecoration(
                                    hintText: AppString.textSearch,
                                    hintStyle: TextStyle(color: kCFCFCF),
                                    suffixIcon: IconButton(
                                      icon: Icon(Icons.search),
                                      onPressed: () {
                                        cubitDetails.setLoading(true);
                                        cubitDetails
                                            .searchContactsCubit(
                                                data: textController2.text)
                                            .then((value) =>
                                                cubitDetails.setLoading(false));
                                      },
                                    )),
                              ),
                            ),
                          ),
                          BlocBuilder<TicketDetailCubit, TicketDetailState>(
                            builder: (context, state) {
                              if (state.loading) {
                                return SizedBox(
                                  height: 400,
                                  child: Center(
                                      child: ItemLoading(
                                    title: '',
                                  )),
                                );
                              }

                              if (state.ticketstatus ==
                                  TicketDetailStatus.success) {
                                return SizedBox(
                                  height: 400,
                                  child: ListView.builder(
                                    padding: EdgeInsets.zero,
                                    itemBuilder: (context, index) {
                                      return Card(
                                        child: ListTile(
                                          onTap: () {
                                            cubitDetails
                                                .changeRequest(
                                                    ticket: state.ticket,
                                                    name: state.contacts
                                                        .data[index].fullname,
                                                    idAgent: state.contacts
                                                        .data[index].id)
                                                .whenComplete(() {
                                              cubitDetails.changeIdRequester(
                                                  idRequest: state
                                                      .contacts.data[index].id);

                                              return cubitDetails.isSend(
                                                  valueNew: true,
                                                  isRequester: true);
                                            });
                                            Navigator.pop(context);
                                          },
                                          title: Text(
                                            state.contacts.data[index].fullname,
                                            style: TextStyle(
                                              color: kAppBar,
                                              fontSize: 16.0,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          leading: CircleAvatar(
                                            child: Text(state.contacts
                                                .data[index].fullname[0]
                                                .toString()),
                                            backgroundColor: Colors.blue,
                                          ),
                                          subtitle: Text(
                                            state.contacts.data[index].email,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      );
                                    },
                                    itemCount: state.contacts.data.length,
                                    shrinkWrap: true,
                                  ),
                                );
                              }
                              if (state.ticketstatus ==
                                  TicketDetailStatus.failureSearch) {
                                return SizedBox(
                                    child: Center(
                                        child: Text(
                                      state.mess,
                                      style:
                                          TextStyleCustom.dynamicLightTextStyle(
                                              fontStyle: FontStyle.italic,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w300),
                                    )),
                                    height: 400.0);
                              }
                              return SizedBox(
                                  child: Center(
                                      child: CircularProgressIndicator()),
                                  height: 400.0);
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextButton(
                                    onPressed: () {
                                      // addnewdialog();
                                    },
                                    child: Row(
                                      children: const [
                                        CircleAvatar(
                                          backgroundColor: Colors.blue,
                                          radius: 10.0,
                                          child: Icon(Icons.add, size: 14.0),
                                        ),
                                        Padding(
                                          child: Text(AppString.btnAddnew),
                                          padding: EdgeInsets.only(left: 5.0),
                                        )
                                      ],
                                    )),
                                TextButton(
                                    onPressed: () async {
                                      cubitDetails.changeIdRequester(
                                          idRequest: id);
                                      cubitDetails.changeRequest(
                                          name: user.data_user.fullname,
                                          ticket: state.ticket);

                                      // cubitDetails.updateTicketDetailRequester(
                                      //     id: idContact,
                                      //     idTicket: state.ticket.id);

                                      cubitDetails.isSend(valueNew: true);
                                      //  _cubit.changeIdRequester(idRequest: id);
                                      Navigator.pop(context);
                                    },
                                    child: const Text(
                                      AppString.btnTakeme,
                                      style: TextStyle(color: Colors.blue),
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
    bool loading = true;

    cubitDetails.fetchDepartmentsCubit().then((value) => loading = false);

    var userMap = jsonDecode(PreferenceUtils.getString("profile")!);
    var user = User.fromJson(userMap!);
    var id = user.data_user.agent_id;

    return showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation,
            Animation secondaryAnimation) {
          return Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20.0, vertical: 150.0),
            child: BlocProvider.value(
              value: cubitDetails,
              child: Container(
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(15.0)),
                  color: kF4F4F4,
                ),
                padding: EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 5.0),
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
                        BlocBuilder<TicketDetailCubit, TicketDetailState>(
                          builder: (context, state) {
                            if (loading) {
                              return SizedBox(
                                  height: size.height * 0.4,
                                  child: Center(
                                      child: CircularProgressIndicator()));
                            }
                            return SizedBox(
                              height: size.height * 0.4,
                              child: ListView.builder(
                                padding: EdgeInsets.zero,
                                itemBuilder: (context, index) => Card(
                                  child: ListTile(
                                    onTap: () {
                                      Navigator.pop(context);
                                      dialogAgent(
                                          idTicket: idTicket,
                                          id: state.departments[index]
                                              ['team_id'],
                                          context: context);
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
                                    leading: CircleAvatar(
                                        child: Text(state.departments[index]
                                            ['team_name'][0]),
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
                            );
                          },
                        ),
                        TextButton(
                            onPressed: () {
                              cubitDetails.changeName(
                                  ticket: state.ticket,
                                  name: user.data_user.fullname);
                              cubitDetails.changeIdAgent(
                                idAgent: id,
                              );
                              cubitDetails.isSend(valueNew: true);
                              //     .then((value) {
                              //   cubitDetails.updateAssignAgent(
                              //       id: int.parse(idTicket), idAgent: id);
                              // }
                              // );
                              Navigator.pop(context);
                            },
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

  dialogAgent(
      {required BuildContext context,
      required int id,
      required String idTicket}) {
    cubitDetails = BlocProvider.of<TicketDetailCubit>(context);
    bool check = true;
    cubitDetails
        .fetchAgentByDepartmentsCubit(id: id)
        .then((value) => check = false);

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
            value: BlocProvider.of<TicketDetailCubit>(context),
            child: BlocBuilder<TicketDetailCubit, TicketDetailState>(
              builder: (context, state) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 150.0),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius:
                          const BorderRadius.all(Radius.circular(15.0)),
                      color: '#F4F4F4'.HextoColor(),
                    ),

                    //  padding: EdgeInsets.all(15.0),   padding: EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 0.0),
                    padding: EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 5.0),

                    child: DefaultTextStyle(
                        style: const TextStyle(),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              alignment: Alignment.center,
                              child: const Text(
                                'Agent',
                                style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 18.0,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            Card(
                              elevation: 0,
                              color: '#F4F4F4'.HextoColor(),
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 10.0),

                                //    padding: const EdgeInsets.all(10.0),
                                child: TextFormField(
                                  decoration: InputDecoration(
                                      hintText: 'Search',
                                      hintStyle: TextStyle(
                                          color: '#CFCFCF'.HextoColor()),
                                      suffixIcon: IconButton(
                                        color: Colors.green,
                                        icon: const Icon(Icons.search),
                                        onPressed: () {},
                                      )),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.4,
                              child: check == true
                                  ? Center(
                                      child: CircularProgressIndicator(),
                                    )
                                  : ListView.builder(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 5),
                                      itemBuilder: (context, index) {
                                        return Card(
                                          child: ListTile(
                                            onTap: () {
                                              // cubitDetails
                                              //     .updateAssignAgent(
                                              //         id: int.parse(idTicket),
                                              //         idAgent: state
                                              //             .agents[index]['id'])
                                              // .whenComplete(() =>
                                              cubitDetails.changeIdAgent(
                                                idAgent: state.agents[index]
                                                    ['id'],
                                              );
                                              cubitDetails.changeName(
                                                  ticket: state.ticket,
                                                  name: state.agents[index]
                                                      ['fullname']);

                                              cubitDetails.isSend(
                                                  valueNew: true);
                                              cubitDetails.isAssigne(
                                                  payload: true);

                                              // );
                                              Navigator.pop(context);
                                            },
                                            title: Text(
                                              state.agents[index]['fullname'] ??
                                                  "null name",
                                              style: TextStyle(
                                                color: '#69BC86'.HextoColor(),
                                                fontSize: 16.0,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            leading: CircleAvatar(
                                                child: Text(state.agents[index]
                                                    ['fullname'][0]),
                                                backgroundColor: Colors.red),
                                            subtitle: Text(
                                              state.agents[index]['email'] ??
                                                  "null email",
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        );
                                      },
                                      itemCount: state.agents.length,
                                      shrinkWrap: true,
                                    ),
                            ),
                          ],
                        )),
                  ),
                );
              },
            ),
          );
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
      padding: EdgeInsets.only(bottom: 6.0),
      child: BlocBuilder<TicketDetailCubit, TicketDetailState>(
        builder: (context, state) {
          if (state.ticketstatus == TicketDetailStatus.loading) {
            return ItemLoading(title: 'title');
          }
          if (state.ticketstatus == TicketDetailStatus.success) {
            return ListView.builder(
                padding: EdgeInsets.zero,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      cubitDetails
                          .updateTicketCubit(
                              idLabel: labels[index]['id'], id: state.ticket.id)
                          .whenComplete(() => cubitDetails.fetchTicket(id: id));

                      Navigator.pop(context);
                    },
                    child: Container(
                      color: Colors.white,
                      margin:
                          EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                      padding: EdgeInsets.all(10.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(labels[index]['name'].toString()),
                          Icon(Icons.arrow_right)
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

  buildItemCategory(
      {required List<dynamic> categorys, required BuildContext context}) async {
    cubitDetails = BlocProvider.of<TicketDetailCubit>(context);
    var list = await cubitDetails.getCategorysCubit();
    return BlocProvider.value(
      value: cubitDetails,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6.0),
        child: ListView.builder(
            padding: EdgeInsets.zero,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  action.actionshowDialog(
                      context, AppString.textCategory, list);
                  //  await   DialogAssignee().itemCategoryLevel2(
                  //                             ticketId: state.ticket.id,
                  //                             idparent: categorys[index]['id'],
                  //                             context: context)
                  // _buildActionLabelChild(context, categorys[index].toString());
                },
                child: Container(
                  color: Colors.white,
                  margin: EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                  padding: EdgeInsets.all(10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: 250,
                        child: Text(categorys[index]['name'],
                            overflow: TextOverflow.ellipsis),
                      ),
                      const Icon(Icons.arrow_right)
                    ],
                  ),
                ),
              );
            },
            itemCount: categorys.length,
            shrinkWrap: true),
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
              margin: EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
              padding: EdgeInsets.all(10.0),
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
        child: ListView.builder(
            padding: EdgeInsets.zero,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  cubitDetails
                      .updateTagCubit(
                          idTag: tags[index]['id'], idTicket: idTicket)
                      .whenComplete(() => cubitDetails.getTagsCubit())
                      .whenComplete(
                          () => cubitDetails.fetchTicketNoLoading(id: id));
                  Navigator.pop(context);
                },
                child: Container(
                    color: Colors.white,
                    margin:
                        EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                    padding: EdgeInsets.all(10.0),
                    child: Row(
                      children: [
                        Text(tags[index]['name'].toString()),
                        Container(
                          color: color[index]['color'].toString().HextoColor(),
                          height: 20.0,
                          width: 20.0,
                        )
                      ],
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    )),
              );
            },
            itemCount: tags.length,
            shrinkWrap: true));
  }
}
