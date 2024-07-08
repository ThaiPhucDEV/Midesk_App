import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:midesk/utils/accessories/style/HexColor.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/libs/item_loading.dart';
import 'package:midesk/model/home/contacts/contact.dart';

import '../../../../bloc/contact_bloc/cubit/contact_cubit.dart';
import '../../../../libs/widgets/widget_emptydata.dart';
import '../../../../model/home/contacts/activities.dart';
import '../../../../theme/image.dart';
import '../../../../utils/date_common.dart';
import '../../../navigation/Argument/agrument.dart';
import '../../../navigation/router.dart';

class ScreenActivity extends StatefulWidget {
  ScreenActivity({Key? key, required this.contact}) : super(key: key);
  Contact contact;

  @override
  State<ScreenActivity> createState() => _ScreenActivityState();
}

class _ScreenActivityState extends State<ScreenActivity> {
  late ContactsCubit cubit;

  _buildIcon(String inputIcon) {
    switch (inputIcon) {
      case "SMS":
        return 'assets/icon/icon-chat.svg';
      case "zalo":
        return 'assets/images/zalo_icon.png';
      case "youtube":
        return 'assets/icon/youtube.svg';
      case "voice":
        return 'assets/icon/icon-phone-mess.svg';
      case "zns":
        return 'assets/icon/icon-chat.svg';
      default:
        return 'assets/icon/icon-chat.svg';
    }
  }

  List<String> icons = [
    'assets/icon/icon-chat.svg',
    'assets/icon/icon-phone.svg',
    'assets/icon/icon-phone-mess.svg',
    'assets/icon/icon-chat.svg',
    'assets/icon/icon-phone.svg',
    'assets/icon/icon-phone-mess.svg',
    'assets/icon/icon-chat.svg',
    'assets/icon/icon-phone.svg',
    'assets/icon/icon-phone-mess.svg',
    'assets/icon/icon-chat.svg',
  ];
  List<String> dataActivity = [
    ' đã gửi tin nhắn SMS cho thuê bao 0303992889',
    ' Outbound campaing : Giữa tháng 9',
    ' vừa gọi ra 03032212432. Trạng thái : no answer',
    ' đã gửi tin nhắn SMS cho 0303992889',
    ' Outbound campaing : Giữa tháng 1',
    ' vừa gọi ra 03032212432. Trạng thái :  answer',
    ' đã gửi tin nhắn SMS cho 0303992889',
    ' Outbound campaing : Giữa tháng 11',
    ' vừa gọi ra 03032212432. Trạng thái : answer',
    ' đã gửi tin nhắn SMS cho 0303992889',
  ];
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    cubit = context.read<ContactsCubit>();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ContactsCubit, ContactsState>(
      builder: (context, state) {
        if (state.status == StateContact.loading) {
          return LoadingWidget(title: translation(context).loading);
        }
        return state.activities.data.isNotEmpty
            ? Column(
                children: [
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        cubit.getActivityContact(widget.contact.id);
                      },
                      child: ListView.builder(
                        padding: const EdgeInsets.all(10.0),
                        itemBuilder: (context, index) {
                          return _buildItemActivity(context, index, state);
                        },
                        itemCount: state.activities.data.length,
                        shrinkWrap: true,
                      ),
                    ),
                  ),
                ],
              )
            : EmptyData();
      },
    );
  }

  Widget _buildItemActivity(BuildContext context, int index, ContactsState state) {
    Activity dataIndex = state.activities.data[index];
    return InkWell(
        onTap: (dataIndex.ticketId != 0)
            ? () {
                Navigator.pushNamed(context, RoutePaths.screen_ticketDetail,
                    arguments: ArgDetailTicket(id: state.activities.data[index].ticketId ?? 0));
              }
            : () {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    margin: const EdgeInsets.all(50.0),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                    backgroundColor: kredAccent,
                    content: Center(child: Text(translation(context).textSearchFailNameContact)),
                    behavior: SnackBarBehavior.floating));
              },
        child: Container(
            padding: const EdgeInsets.only(left: 15.0),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Column(
                children: [
                  // for (var i in icons)
                  //   SvgPicture.asset(
                  //     i,
                  //     height: 20,
                  //     width: 20,
                  //   ),
                  Padding(
                      padding: const EdgeInsets.only(bottom: 5.0, top: 20.0),
                      child: dataIndex.channel != 'zalo'
                          ? SvgPicture.asset(
                              _buildIcon(dataIndex.channel ?? ""),
                              width: 22.0,
                              height: 22.0,
                            )
                          : Image.asset(
                              _buildIcon(dataIndex.channel ?? ""),
                              height: 20.0,
                              width: 20.0,
                            )),
                  RotatedBox(
                    quarterTurns: 1,
                    child: Container(
                        width: 40.0,
                        child: const Divider(
                          color: Colors.grey,
                          thickness: 1,
                        )),
                  )
                ],
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 16.0),
                      child: Text(
                        DateCommon.convertTimeToDMY(dataIndex.createdAt ?? 0),
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                    Container(
                      // width: MediaQuery.of(context).size.width * 0.85,
                      padding: const EdgeInsets.symmetric(vertical: 5.0),
                      child: Text(
                        dataIndex.title.toString(),
                        maxLines: 3,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      dataIndex.content ?? "",
                      style: const TextStyle(color: kThemeApp),
                    ),
                    dataIndex.ticketId != 0
                        ? Text(translation(context).clickSeeDetails, style: const TextStyle(color: Colors.blue, fontSize: 12.0))
                        : const SizedBox()
                    // Text(translation(context).emptyData,
                    //         style: TextStyle(
                    //             color: Colors.blue, fontSize: 12.0))
                  ]),
                ),
              )
            ])));
  }
}
