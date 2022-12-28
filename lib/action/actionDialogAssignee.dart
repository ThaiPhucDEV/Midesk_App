import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_seemore/ticket_seemore_cubit.dart';
import 'package:midesk/model/home/ticket/ticket2/ticket_model.dart';

import '../accessories/style/HexColor.dart';
import '../bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import '../../../../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../respository/seemore_repository.dart';
import '../utils/app_string.dart';
import 'actionStatus.dart';

class DialogAssignee {
  late TicketsCubit cubitTickets;
  late TicketSeemoreCubit cubitSeemore;
  late TicketDetailCubit cubitDetails;
  var action = actionChangeStatus();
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

  dialogAssigneeDetail(
      {required TicketDetailState state,
      required BuildContext context,
      required TextEditingController editingController}) {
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
                                  // cubitDetails.fetchAgentByDepartmentsCubit(
                                  //     id: state.departments[index]['team_id']);
                                  Navigator.pop(context);
                                  dialogAgent(
                                      id: state.departments[index]['team_id'],
                                      context: context,
                                      // state: state,
                                      edittingSearch: editingController);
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

  dialogAgent(
      {required BuildContext context,
      required int id,
      required TextEditingController edittingSearch}) {
    cubitDetails = BlocProvider.of<TicketDetailCubit>(context);
    cubitDetails.fetchAgentByDepartmentsCubit(id: id);

    showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black45,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation,
            Animation secondaryAnimation) {
          return BlocBuilder<TicketDetailCubit, TicketDetailState>(
            builder: (context, state) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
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
                                  controller: edittingSearch,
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
                              child: ListView.builder(
                                padding: EdgeInsets.symmetric(vertical: 5),
                                itemBuilder: (context, index) {
                                  return Card(
                                    child: ListTile(
                                      onTap: () {
                                        cubitDetails
                                            .updateAssignAgent(
                                                id: state.ticket.id,
                                                idAgent: state.agents[index]
                                                    ['id'])
                                            .whenComplete(() => cubitDetails
                                                .fetchTicketNoLoading(
                                                    id: state.ticket.id
                                                        .toString()));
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
                ),
              );
            },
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
      child: ListView.builder(
          padding: EdgeInsets.zero,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                cubitDetails
                    .updateTicketCubit2(
                        idLabel: labels[index]['id'], id: state.ticket.id)
                    .whenComplete(() => cubitDetails.fetchTicket(id: id));

                Navigator.pop(context);
              },
              child: Container(
                color: Colors.white,
                margin: EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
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
          shrinkWrap: true),
    );
  }

  buildItemCategory(
      {required List<dynamic> categorys, required BuildContext context}) {
    cubitDetails = BlocProvider.of<TicketDetailCubit>(context);
    return BlocBuilder<TicketDetailCubit, TicketDetailState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 6.0),
          child: ListView.builder(
              padding: EdgeInsets.zero,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    action.actionshowDialog(
                        context,
                        AppString.textCategory,
                        DialogAssignee().itemCategoryLevel2(
                            idparent: categorys[index]['id'],
                            context: context));

                    // _buildActionLabelChild(context, categorys[index].toString());
                  },
                  child: Container(
                    color: Colors.white,
                    margin:
                        EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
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
        );
      },
    );
  }

  itemCategoryLevel2({required BuildContext context, required int idparent}) {
    cubitDetails = BlocProvider.of<TicketDetailCubit>(context);
    cubitDetails.getCategorysCubit(idParent: idparent);
    return BlocBuilder<TicketDetailCubit, TicketDetailState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 6.0),
          child: ListView.builder(
              padding: EdgeInsets.zero,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    // cubitDetails.getCategorysCubit(
                    //   idParent: state.categorys[index]['id'],
                    // );
                    //if(state.categorys)
                    Navigator.pop(context);
                    action.actionshowDialog(
                        context,
                        AppString.textCategory,
                        DialogAssignee().itemCategoryLevel3(
                            idparent: state.categorys[index]['id'],
                            context: context));

                    // if (state.categorys == [] ||
                    //     state.categorys == null ||
                    //     state.categorys.isEmpty) {
                    //   ScaffoldMessenger.of(context)
                    //       .showSnackBar(SnackBar(content: Text('dasdasd')));
                    // } else {
                    //   action.actionshowDialog(
                    //       context,
                    //       AppString.textCategory,
                    //       DialogAssignee().itemCategoryLevel3(
                    //           idparent: state.categorys[index]['id'],
                    //           context: context));
                    // }
                  },
                  child: Container(
                    color: Colors.white,
                    margin:
                        EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                    padding: EdgeInsets.all(10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          width: 250,
                          child: Text(state.categorys[index]['name'],
                              overflow: TextOverflow.ellipsis),
                        ),
                        const Icon(Icons.arrow_right)
                      ],
                    ),
                  ),
                );
              },
              itemCount: state.categorys.length,
              shrinkWrap: true),
        );
      },
    );
  }

  itemCategoryLevel3({required BuildContext context, required int idparent}) {
    cubitDetails = BlocProvider.of<TicketDetailCubit>(context);
    cubitDetails.getCategorysCubit(idParent: idparent);
    return BlocBuilder<TicketDetailCubit, TicketDetailState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 6.0),
          child: ListView.builder(
              padding: EdgeInsets.zero,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    cubitDetails.updateCategoryTicketCubit(
                        id: state.ticket.id,
                        idCategory: state.categorys[index]['id']);
                  },
                  child: Container(
                    color: Colors.white,
                    margin:
                        EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                    padding: EdgeInsets.all(10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          width: 250,
                          child: Text(state.categorys[index]['name'],
                              overflow: TextOverflow.ellipsis),
                        ),
                        const Icon(Icons.arrow_right)
                      ],
                    ),
                  ),
                );
              },
              itemCount: state.categorys.length,
              shrinkWrap: true),
        );
      },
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
                      .whenComplete(() => cubitDetails.fetchTicket(id: id));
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
