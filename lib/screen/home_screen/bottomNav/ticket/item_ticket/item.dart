import 'package:flutter/material.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';

class Item extends StatelessWidget {
  const Item({Key? key, required this.index}) : super(key: key);
  final int index;
  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);
    return SliverStickyHeader.builder(
      builder: (context, state) => Container(
        height: SizeExtension.safeBlockHorizontal! * 10,
        //state.isPinned ? Colors.pink : Colors.lightBlue
        color: (Colors.blue)
            .withOpacity(1.0 - state.scrollPercentage),
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            const Padding(
              padding: EdgeInsets.all(5.0),
              child: Text(
                'Nhân viên phụ trách: ',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Text('Pham Van A $index'),
          ],
        ),
      ),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
            (context, index) => ItemTicket(
                  title: 'id #$index',
                  description: 'title#$index',
                  dateTime: 'dateTime#$index',
                  id: '123#$index',
                  status: 'new#$index',
                  sdt: '01234567#$index',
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
