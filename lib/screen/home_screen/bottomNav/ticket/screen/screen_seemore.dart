import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/libs/src/auths/authorize.dart';
import 'package:midesk/model/home/ticket/ticket2/ticket_model.dart';
import 'package:midesk/screen/home_screen/bottomNav/Ticket_screen.dart';
import 'package:midesk/screen/navigation/router.dart';
import 'package:midesk/utils/funtion_common.dart';

import '../../../../../action/actionDialogAssignee.dart';
import '../../../../../action/actionStatus.dart';
import '../../../../../bloc/ticket_bloc_cubit/ticket_seemore/ticket_seemore_cubit.dart';
import '../../../../../utils/app_string.dart';
import '../../../../../utils/preference_utils.dart';
import '../item_ticket/item_tag.dart';

class SeemoreScreen extends StatefulWidget {
  SeemoreScreen({
    required this.id,
    this.checkPer,
    Key? key,
  }) : super(key: key);
  // Ticketdetail ticket;
  String id;
  bool? checkPer;
  @override
  State<SeemoreScreen> createState() => _SeemoreScreenState();
}

class _SeemoreScreenState extends State<SeemoreScreen> {
  late final TicketDetailCubit cubit;
  var action = actionChangeStatus();
  final auth = Authorize();

  var userMap = jsonDecode(PreferenceUtils.getString("profile")!);
  @override
  void initState() {
    super.initState();
    auth.init(userMap);
    cubit = BlocProvider.of<TicketDetailCubit>(context);
    cubit.getLabelsCubit();
    cubit.getTagsCubit();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: kAppBar,
          leading: IconButton(
            icon: Icon(Icons.keyboard_backspace_rounded, color: kWhiteColor),
            onPressed: () {
              Navigator.of(context).popUntil((router) => router.isFirst);
            },
          ),
          title: _buildAppBar(context),
        ),
        body: buildBody(context));
  }

  showLoadingIndicator(String text) {
    return Stack(children: [
      Container(
        alignment: Alignment.center,
        height: 200,
        width: 200,
      ),
      AlertDialog(
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8.0))),
        backgroundColor: Colors.black87,
        content: SizedBox(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            CircularProgressIndicator(),
            SizedBox(height: 10.0),
            Text(text, style: TextStyle(color: Colors.white))
          ]),
          width: 200,
          height: 200,
        ),
      )
    ]);
  }

  buildBody(BuildContext context) {
    return BlocBuilder<TicketDetailCubit, TicketDetailState>(
        builder: (context, state) {
      return Stack(
        children: [
          buidSuccess(state, context),
          // Center(
          //   child: ClipRRect(
          //     borderRadius: BorderRadius.circular(20.0),
          //     child: const SizedBox(
          //       height: 200,
          //       width: 200,
          //       child: Opacity(
          //         opacity: 0.8,
          //         child:
          //             ModalBarrier(dismissible: false, color: Colors.black87),
          //       ),
          //     ),
          //   ),
          // ),
          // Center(
          //   child: ItemLoading(
          //     title: AppString.textLoading,
          //     colors: Colors.white,
          //   ),
          // ),
          if (state.ticketstatus == TicketDetailStatus.loading)
            LoadingWidget(
              title: AppString.textLoading,
            )
        ],
      );

      // if (state.ticketstatus == TicketDetailStatus.success) {
      //   return buidSuccess(state, context);
      // } else {
      //   return ItemLoading(
      //     title: AppString.textLoadingWait,
      //     colors: Colors.white,
      //   );
      // }
    });
  }

  buidSuccess(TicketDetailState state, BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 10.0,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [],
            ),
            SizedBox(
              height: 10.0,
            ),
            Row(
              children: [
                Expanded(
                    child: _ItemRow(
                        text: AppString.textTag,
                        widget: state.ticket.tags.isNotEmpty
                            ? SizedBox(
                                height: 60.0,
                                child: ListView.builder(
                                  padding: EdgeInsets.zero,
                                  scrollDirection: Axis.horizontal,
                                  physics: const ClampingScrollPhysics(),
                                  itemBuilder: (context, index) {
                                    return Padding(
                                        padding:
                                            const EdgeInsets.only(right: 5.0),
                                        child: ItemTag(
                                            checkPer: auth.IsEdit('timeline'),
                                            id: widget.id.toString(),
                                            state: state,
                                            index: state.ticket.tags[index].id,
                                            itemtag:
                                                state.ticket.tags[index].name));
                                  },
                                  itemCount: state.ticket.tags.length,
                                  shrinkWrap: true,
                                ),
                              )
                            : Text('-'))),
                IconButton(
                    onPressed: () {
                      if (widget.checkPer!) {
                        action.actionshowDialog(
                            context,
                            AppString.textTag,
                            DialogAssignee().buildItemTag(
                                context: context,
                                id: widget.id,
                                tags: state.tags,
                                idTicket: state.ticket.id,
                                color: state.tags));
                      }
                    },
                    icon: const Icon(
                      Icons.add,
                      size: 15,
                      color: k9E9E9E,
                    ))
              ],
            ),
            Row(children: [
              Expanded(
                  child: _ItemRow(
                      text: AppString.textLabel,
                      widget: state.ticket.getTicketLabel.name.isNotEmpty
                          ? GestureDetector(
                              onTap: () {
                                if (widget.checkPer!) {
                                  action.actionshowDialog(
                                      context,
                                      AppString.textLabel,
                                      DialogAssignee().buildItemLabel(
                                        id: widget.id,
                                        context: context,
                                        tickets: state.ticket,
                                        state: state,
                                        labels: state.labels,
                                      ));
                                }
                              },
                              child: InputChip(
                                  padding: EdgeInsets.zero,
                                  backgroundColor: kGreenColor,
                                  deleteIconColor: kWhiteColor,
                                  onDeleted: () {
                                    if (widget.checkPer!) {
                                      action.actionshowDialog(
                                          context,
                                          AppString.textLabel,
                                          DialogAssignee().buildItemLabel(
                                            id: widget.id,
                                            context: context,
                                            tickets: state.ticket,
                                            state: state,
                                            labels: state.labels,
                                          ));
                                    }
                                  },
                                  label: Text(
                                      '${state.ticket.getTicketLabel.name}',
                                      style: TextStyle(color: kWhiteColor))),
                            )
                          : const Text('-'))),
              state.ticket.getTicketLabel.name.isEmpty
                  ? IconButton(
                      onPressed: () {
                        if (widget.checkPer!) {
                          action.actionshowDialog(
                              context,
                              AppString.textLabel,
                              DialogAssignee().buildItemLabel(
                                id: widget.id,
                                context: context,
                                tickets: state.ticket,
                                state: state,
                                labels: state.labels,
                              ));
                        }
                      },
                      icon: const Icon(
                        Icons.add,
                        size: 15,
                        color: k9E9E9E,
                      ))
                  : Container()
            ]),
            _ItemRow(
                text: AppString.textEvents,
                widget: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tư vấn(Meeting)',
                        style: TextStyleCustom.dynamicRegularTextStyle(
                          fontSize: 14.0,
                        )),
                    Text('2022-07-23 00:00 (2 days)',
                        style: TextStyleCustom.dynamicRegularTextStyle(
                            fontSize: 14.0, textColor: k9E9E9E)),
                    Text('Địa điểm: 271/10 An Dương Vương P3, Q5',
                        style: TextStyleCustom.dynamicRegularTextStyle(
                            fontSize: 14.0, textColor: k9E9E9E)),
                    Text('Ghi chú: Tư vẫn khách hàng',
                        style: TextStyleCustom.dynamicRegularTextStyle(
                            fontSize: 14.0, textColor: k9E9E9E))
                  ],
                )),
            SizedBox(
              height: 10,
            ),
            _ItemRow(
                text: AppString.textLinkticket,
                widget: Column(
                  children: [
                    _buildLinkTicket(
                        'New',
                        '#1941',
                        '39 minutes ago',
                        'Gọi điện hỗ trợ khách hàng ',
                        'Chỉ định xử lí:',
                        'Mặc định/Chế Anh',
                        kNewStatus),
                    Padding(
                      padding: EdgeInsets.only(top: 10.0),
                      child: _buildLinkTicket(
                          'Open',
                          '#1992',
                          '11 minutes ago',
                          'Tư vấn chăm sóc khách hàng',
                          'Chỉ định xử lí:',
                          'Mặc định/Ngọc Thùy',
                          kOpenStatus),
                    ),
                  ],
                ))
          ],
        ),
      ),
    );
  }

  _buildLinkTicket(String status, String id, String minutes, String title,
      String action, String nameAssignee, Color color) {
    return Container(
      decoration: const BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(10.0)),
          color: kEBEBEB),
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            children: [
              Container(
                width: MediaQuery.of(context).size.width * 0.12,
                color: color,
                child: DefaultTextStyle(
                  style: TextStyle(),
                  child: DefaultTextStyle(
                    style: TextStyle(),
                    child: Center(
                      child: Text(
                        status,
                        style: TextStyle(color: Colors.white, fontSize: 12.0),
                      ),
                    ),
                  ),
                ),
                padding: EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(
                  id,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(
                  minutes,
                  style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12.0),
                ),
              )
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              title,
              style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w500,
                  color: kBlackColor),
            ),
          ),
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 10.0),
                child: Text(action, style: TextStyle(color: kBlackColor)),
              ),
              Text(nameAssignee,
                  style: TextStyle(fontWeight: FontWeight.w500, color: k242424))
            ],
          )
        ]),
      ),
    );
  }

  _ItemRow({required String text, required Widget widget}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 0.0, vertical: 0.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          Padding(
            padding: EdgeInsets.only(top: 5.0),
            child: widget,
          ),
        ],
      ),
    );
  }

  _buildAppBar(BuildContext context) {
    return Column(
      children: [
        Container(
          color: kAppBar,
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height * 0.07,
          child: Row(
            children: const [
              Expanded(
                flex: 5,
                child: Align(
                  alignment: Alignment.center,
                  child: Text(
                    'Properties',
                    style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w500,
                        color: kWhiteColor),
                  ),
                ),
              ),
              Expanded(flex: 1, child: SizedBox())
            ],
          ),
        ),
        // Padding(
        //   padding: EdgeInsets.symmetric(horizontal: 10.0),
        //   child: Container(
        //       decoration: BoxDecoration(
        //     border: Border.all(color: Color.fromARGB(255, 223, 223, 223)),
        //   )),
        // )
      ],
    );
  }
}
