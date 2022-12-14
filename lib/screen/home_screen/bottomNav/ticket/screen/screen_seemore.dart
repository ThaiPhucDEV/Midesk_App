import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/model/home/ticket/ticket2/ticket_model.dart';
import 'package:midesk/utils/funtion_common.dart';

import '../../../../../action/actionDialogAssignee.dart';
import '../../../../../action/actionStatus.dart';
import '../../../../../bloc/ticket_bloc_cubit/ticket_seemore/ticket_seemore_cubit.dart';
import '../../../../../utils/app_string.dart';
import '../item_ticket/item_tag.dart';

class SeemoreScreen extends StatefulWidget {
  SeemoreScreen({Key? key, required this.ticket}) : super(key: key);
  Ticketdetail ticket;
  @override
  State<SeemoreScreen> createState() => _SeemoreScreenState();
}

class _SeemoreScreenState extends State<SeemoreScreen> {
  late final TicketSeemoreCubit cubit;
  var action = actionChangeStatus();
  @override
  void initState() {
    super.initState();
    cubit = BlocProvider.of<TicketSeemoreCubit>(context);
    cubit.getLabelsCubit();
    cubit.getCategorysCubit();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: kAppBar,
          leading: IconButton(
            icon: Icon(Icons.keyboard_backspace_rounded, color: kWhiteColor),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: _buildAppBar(context),
        ),
        body: _buildBody(context));
  }

  _buildBody(BuildContext context) {
    cubit.getTagsCubit();
    return BlocBuilder<TicketSeemoreCubit, TicketSeemoreState>(
      builder: (context, state) {
        if (state.status == StateStatus.loading) {
          return ItemLoading(title: AppString.textLoadingWait);
        } else if (state.status == StateStatus.success) {
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: kDefaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _ItemRow(
                          text: AppString.textCategory,
                          widget: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              widget.ticket.getTicketCategory.childrenLevel1
                                          .name !=
                                      ''
                                  ? Text(functionCommon.textCategory(
                                      widget.ticket.getTicketCategory
                                          .childrenLevel1.name,
                                      widget.ticket.getTicketCategory
                                          .childrenLevel2.name,
                                      widget.ticket.getTicketCategory
                                          .childrenLevel3.name,
                                    ))
                                  : const Text('-'),
                            ],
                          )),
                      IconButton(
                        onPressed: () {
                          action.ActionshowDialog(
                              context,
                              AppString.textCategory,
                              DialogAssignee().buildItemCategory(
                                  categorys: state.categorys));
                        },
                        icon: Icon(Icons.edit),
                        iconSize: 15.0,
                      )
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: _ItemRow(
                              text: AppString.textTag,
                              widget: SizedBox(
                                height: 60.0,
                                child: ListView.builder(
                                  padding: EdgeInsets.zero,
                                  scrollDirection: Axis.horizontal,
                                  physics: const ClampingScrollPhysics(),
                                  itemBuilder: (context, index) {
                                    return Padding(
                                      padding: EdgeInsets.only(right: 5.0),
                                      child: ItemTag(
                                          itemtag:
                                              widget.ticket.tags[index].name),
                                    );
                                  },
                                  itemCount: widget.ticket.tags.length,
                                  shrinkWrap: true,
                                ),
                              ))),
                      IconButton(
                          onPressed: () {
                            action.ActionshowDialog(
                                context,
                                AppString.textTag,
                                DialogAssignee().buildItemTag(
                                    context: context,
                                    tags: state.tags,
                                    color: state.tags));
                          },
                          icon: const Icon(Icons.edit, size: 15.0))
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _ItemRow(
                          text: AppString.textLabel,
                          widget: widget.ticket.getTicketLabel.name.isNotEmpty
                              ? InputChip(
                                  padding: EdgeInsets.zero,
                                  backgroundColor: k3FFF3C,
                                  onDeleted: () {},
                                  label: Text(
                                      '${widget.ticket.getTicketLabel.name}'))
                              : Text('-')),
                      IconButton(
                          onPressed: () {
                            action.ActionshowDialog(
                                context,
                                AppString.textLabel,
                                DialogAssignee().buildItemLabel(
                                  labels: state.labels,
                                ));
                          },
                          icon: const Icon(Icons.edit, size: 15.0))
                    ],
                  ),
                  _ItemRow(
                      text: AppString.textEvents,
                      widget: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tư vấn(Meeting)',
                              style: TextStyleCustom.dynamicRegularTextStyle(
                                  fontSize: 14.0)),
                          Text('2022-07-23 00:00 (2 days)',
                              style: TextStyleCustom.dynamicRegularTextStyle(
                                  fontSize: 14.0)),
                          Text('Địa điểm: 271/10 An Dương Vương P3, Q5',
                              style: TextStyleCustom.dynamicRegularTextStyle(
                                  fontSize: 14.0)),
                          Text('Ghi chú: Tư vẫn khách hàng',
                              style: TextStyleCustom.dynamicRegularTextStyle(
                                  fontSize: 14.0))
                        ],
                      )),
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
        } else {
          return Text(AppString.textError);
        }
      },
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
      padding: EdgeInsets.symmetric(horizontal: 0.0, vertical: 15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          Padding(
            padding: EdgeInsets.only(top: 10.0),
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
