import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/components/text_customize.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/model/home/ticket/ticket2/ticket_model.dart';
import 'package:midesk/utils/funtion_common.dart';

import '../../../../../bloc/ticket_bloc_cubit/ticket_seemore/ticket_seemore_cubit.dart';
import '../../../../../utils/app_string.dart';
import '../item_ticket/item_tag.dart';

class SeemoreScreen extends StatefulWidget {
  SeemoreScreen({Key? key}) : super(key: key);
  // Ticketdetail ticket;
  @override
  State<SeemoreScreen> createState() => _SeemoreScreenState();
}

class _SeemoreScreenState extends State<SeemoreScreen> {
  late final TicketSeemoreCubit cubit;
  @override
  void initState() {
    super.initState();
    cubit = BlocProvider.of<TicketSeemoreCubit>(context);
    cubit.getTagsCubit();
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
      body: SafeArea(
          child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [_buildBody()],
        ),
      )),
    );
  }

  _buildBody() {
    return BlocBuilder<TicketSeemoreCubit, TicketSeemoreState>(
      builder: (context, state) {
        if (state.status == StateStatus.loading) {
          return ItemLoading(title: AppString.textLoading);
        } else {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: kDefaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // _ItemRow(
                //     text: AppString.textCategory,
                //     widget: (state.ticketdetail.getTicketCategory != null)
                //         ? Row(
                //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //             children: [
                //               // Text(functionCommon.textCategory(
                //               //   state.ticketdetail.getTicketCategory
                //               //       .childrenLevel1.name,
                //               //   state.ticketdetail.getTicketCategory
                //               //       .childrenLevel2.name,
                //               //   state.ticketdetail.getTicketCategory
                //               //       .childrenLevel3.name,
                //               // )),
                //               IconButton(
                //                 onPressed: () {},
                //                 icon: Icon(Icons.edit),
                //                 iconSize: 15.0,
                //               )
                //             ],
                //           )
                //         : SizedBox()),
                _ItemRow(
                    text: AppString.textTag,
                    widget: state.ticketdetail.isNotEmpty
                        ? SizedBox(
                            height: 60.0,
                            width: 350.0,
                            child: ListView.builder(
                              padding: EdgeInsets.zero,
                              scrollDirection: Axis.horizontal,
                              physics: const ClampingScrollPhysics(),
                              itemBuilder: (context, index) => ItemTag(
                                  itemtag:
                                      '${state.ticketdetail[index]['name']}'),
                              itemCount: state.ticketdetail.length,
                              shrinkWrap: true,
                            ),
                          )
                        : const Text('-')),
                // _ItemRow(
                // text: AppString.textLabel,
                // widget: state.ticketdetail.getTicketLabel.name != ""
                //     ? InputChip(
                //         padding: EdgeInsets.zero,
                //         backgroundColor: k3FFF3C,
                //         onDeleted: () {},
                //         label: Text(
                //             '${state.ticketdetail.getTicketLabel.name}'))
                // : Text('-')),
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
          );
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
