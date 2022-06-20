import 'package:flutter/material.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';

class Item3 extends StatelessWidget {
  const Item3({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SliverStickyHeader.builder(
      builder: (context, state) => Container(
        height: 60.0,
        color: (state.isPinned ? Colors.lightBlue : Colors.red)
            .withOpacity(1.0 - state.scrollPercentage),
        padding: EdgeInsets.symmetric(horizontal: 16.0),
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
            Text('Nguyễn Hoài Ân'),
          ],
        ),
      ),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
            (context, index) => ItemTicket(
                  name: 'B',
                  title: 'id  $index',
                  description: 'title  ',
                  dateTime: 'dateTime   ',
                  id: '123  ',
                  status: 'mở  ',
                  sdt: '01234567  ',
                ),
            childCount: 14),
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
