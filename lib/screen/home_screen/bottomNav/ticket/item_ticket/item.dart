import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';

class Item extends StatefulWidget {
  Item({Key? key}) : super(key: key);
  @override
  State<Item> createState() => _ItemState();
}

var listData = [
  ItemTicket(
      id: '1553',
      sdt: '0375019474',
      dateTime: 'dateTime',
      description: 'Thông báo từ facebook',
      title: '123',
      status: 'status',
      name: 'A'),
  ItemTicket(
      id: '2232',
      sdt: '0375584474',
      dateTime: 'dateTime',
      description: 'Vui lòng hỗ trợ tư vấn',
      title: '231',
      status: 'status',
      name: 'B'),
  ItemTicket(
      id: '3231',
      sdt: '0325652652',
      dateTime: 'dateTime',
      description: 'Kiểm tra hệ thống',
      title: '321',
      status: 'status',
      name: 'C'),
  ItemTicket(
      id: ' 4332',
      sdt: '021462626',
      dateTime: 'dateTime',
      description: 'Cuộc gọi nhỡ từ khách hàng ',
      title: '324',
      status: 'status',
      name: 'D'),
  ItemTicket(
      id: '51313',
      sdt: '5958666',
      dateTime: 'dateTime',
      description: 'Cuộc hội thoại kết thúc',
      title: '535',
      status: 'status',
      name: 'E'),
  ItemTicket(
      id: '6321',
      sdt: '0989232312',
      dateTime: 'dateTime',
      description: 'Thông báo từ Zalo ',
      title: '462',
      status: 'status',
      name: 'F'),
  ItemTicket(
      id: '7532',
      sdt: '090923231',
      dateTime: 'dateTime',
      description: 'Yêu cầu tư vấn từ khách hàng',
      title: '4231',
      status: 'status',
      name: 'G'),
  ItemTicket(
      id: '8545',
      sdt: '09083232321',
      dateTime: 'dateTime',
      description: 'Hỗ trợ khách hàng từ telegram',
      title: '546',
      status: 'status',
      name: 'H'),
  ItemTicket(
      id: '9542',
      sdt: '09093433322',
      dateTime: 'dateTime',
      description: 'Thông báo từ Skype',
      title: '544',
      status: 'status',
      name: 'I'),
  ItemTicket(
      id: '10325',
      sdt: '0876454143',
      dateTime: 'dateTime',
      description: 'Hãy hỗ trợ tôi',
      title: '2321',
      status: 'status',
      name: 'K'),
];

class _ItemState extends State<Item> {
  @override
  Widget build(BuildContext context) {
    return SliverStickyHeader.builder(
      builder: (context, state) => Container(
        height: 60.0,
        color: (state.isPinned ? Colors.lightBlue : Colors.red)
            .withOpacity(1.0 - state.scrollPercentage),
        alignment: Alignment.centerLeft,
        child: Row(
          children: const [
            Padding(
              padding: EdgeInsets.all(5.0),
              child: Text(
                'Nhân viên phụ trách: ',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Text('Phạm văn Thông'),
          ],
        ),
      ),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
            (context, indexx) => Slidable(
                key: UniqueKey(),
                child: ItemTicket(
                  title: '${listData[indexx].id}',
                  description: '${listData[indexx].description}  ',
                  dateTime: '${DateTime.now().toString()}   ',
                  id: '${listData[indexx].title}  ',
                  status: 'Mở  ',
                  sdt: '${listData[indexx].sdt}  ',
                  name: '${listData[indexx].name}',
                ),
                endActionPane: ActionPane(
                  motion: ScrollMotion(),
                  dismissible: DismissiblePane(onDismissed: () {
                    List items = listData;
                    items.removeAt(indexx);
                    setState(() {});
                  }),
                  children: [
                    SlidableAction(
                      // An action can be bigger than the others.
                      flex: 1,
                      onPressed: null,
                      backgroundColor: Color(0xFF7BC043),
                      foregroundColor: Colors.white,
                      icon: Icons.draw_outlined,
                      label: 'Update',
                    ),
                    SlidableAction(
                      flex: 1,
                      onPressed: (context) {
                        List items = listData;
                        items.removeAt(indexx);
                        setState(() {});
                      },
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      icon: Icons.delete_forever,
                      label: 'Delete',
                    ),
                  ],
                )),
            childCount: listData.length),
      ),

      // ListView.separated(
      //   separatorBuilder: (context, index) => const Divider(
      //     thickness: 1,
      //   ),
      //   shrinkWrap: true,
      //   itemBuilder: (context, index) {
      //     return ItemTicket(
      //       title: '${datas[index].id}',
      //       description: '${datas[index].title}',
      //       dateTime: 'dateTime',
      //       id: '123',
      //       status: 'new',
      //       sdt: '01234567',
      //     );
      //   },
      //   itemCount: datas.length,
    );
  }
}
