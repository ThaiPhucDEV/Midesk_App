import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';

import '../screen_details_ticket.dart';

class Item extends StatefulWidget {
  Item({Key? key, required this.title}) : super(key: key);
  final String title;
  @override
  State<Item> createState() => _ItemState();
}

// dynamic getListMap(List<dynamic> items) {
//   if (items == null) {
//     return null;
//   }
//   List<Map<String, dynamic>> dayItems = [];
//   listData.forEach((element) {
//     dayItems.add(element.toJson());
//   });
//   return dayItems;
// }

//var listOfMap = getListMap(listData);
String? valueDetail = """ <!DOCTYPE html>
<html>
<style>
table, th, td {
  border:1px solid black;
}
</style>
<body>

<h2>A basic DETAIL HTML FROM CUSTOEMR</h2>
 
<p>To undestand the example better, we have added borders to the table.</p>

 &lt;p&gt;&lt;img alt=&quot;????&quot; src=&quot;https://static.xx.fbcdn.net/images/emoji.php/v9/t5b/1.5/16/1f60d.png&quot; 
 style=&quot;height:16px; width:16px&quot; /&gt; C&amp;aacute;c si&amp;ecirc;u nh&amp;iacute; Mathnasium đ&amp;atilde; sẵn s&amp;agrave;ng để quay lại trường lớp c&amp;ugrave;ng thầy c&amp;ocirc; v&amp;agrave; c&amp;aacute;c bạn chưa?&lt;/p&gt;\n\n&lt;p&gt;&lt;img alt=&quot;
 ❗&quot; src=&quot;https://static.xx.fbcdn.net/images/emoji.php/v9/td7/1.5/16/2757.png&quot; style=&quot;height:16px; width:16px&quot; /&gt; Theo c&amp;ocirc;ng bố mới 
 nhất th&amp;igrave; từ ng&amp;agrave;y 1/3 tại khu vực TP.HCM v&amp;agrave; tỉnh Đồng Nai - ng&amp;agrave;y 2/3 tại H&amp;agrave; Nội, c&amp;aacute;c lớp học sẽ bắt đầu hoạt động trở lại.&lt;/p&gt;\n\n&lt;p&gt;&lt;img alt=&quot;????&quot; src=&quot;https://static.xx.fbcdn.net/images/emoji.php/v9/tfd/1.5/16/1f392.png&quot; style=&quot;height:16px; width:16px&quot; /&gt; Ba Mẹ h&amp;atilde;y c&amp;ugrave;ng b&amp;eacute; chuẩn bị s&amp;aacute;ch vở, sẵn s&amp;agrave;ng với Mathnasium &amp;quot;chinh phục&amp;quot; Học k&amp;igrave; 2 c&amp;ugrave;ng nhiều qu&amp;agrave; tặng hấp dẫn cho ng&amp;agrave;y nhập học nh&amp;eacute;.&lt;/p&gt;\n\n&lt;p&gt;&lt;img alt=&quot;????&quot; src=&quot;https://static.xx.fbcdn.net/images/emoji.php/v9/taa/1.5/16/1f449.png&quot; style=&quot;height:16px; width:16px&quot; /&gt; Đăng k&amp;yacute; để được tư vấn chương tr&amp;igrave;nh To&amp;aacute;n tư duy Hoa Kỳ: &lt;a href=&quot;https://l.facebook.com/l.php?u=https%3A%2F%2Fbit.ly%2F3qU0F7s%3Ffbclid%3DIwAR084pUcm0q5lqYYHQnjmJZY9sLfX5lVNf2wEcOtZacBGinV2GDJfYAg8oc&amp;amp;h=AT2hakh3zze0HhbOLbeZ9Ma7x1fd4Yo6gw4ITAA87erXoHPrKUoydzyNBhVYvAdq-pXR9DVl5nr7a5r1PPT4E922RdZK3UJdSSHUNwSYuhwa9lvtZh2eVUoVLouWr9cJIOb8&amp;amp;__tn__=-UK-R&amp;amp;c[0]=AT0-pz5LKqr0pxZPE-RokazMRg6sZn1uTPS1wBikkWTH-_GdZyZkAVTKpbMinJoRPWYZkYpv7ig6K2ubRhljMq3KngZKAdbuTN0UUn2mCjOkcM_tea8pMlChILeILS0wUBaqqKYRYfgOpedeQT_6g06f00CCtYJQwmSFHjM3VbAyM14&quot; rel=&quot;nofollow noopener&quot; tabindex=&quot;0&quot; target=&quot;_blank&quot;&gt;http://bit.ly/3qU0F7s&lt;/a&gt;&lt;/p&gt;\n\n&lt;p&gt;--------&lt;/p&gt;\n\n&lt;p&gt;MATHNASIUM - HỆ THỐNG TRUNG T&amp;Acirc;M TO&amp;Aacute;N TƯ DUY H&amp;Agrave;NG ĐẦU HOA KỲ D&amp;Agrave;NH CHO TRẺ TỪ 3-15 TUỔI&lt;/p&gt;\n\n&lt;p&gt;&lt;img alt=&quot;☎&quot; src=&quot;https://static.xx.fbcdn.net/images/emoji.php/v9/ta9/1.5/16/260e.png&quot; style=&quot;height:16px; width:16px&quot; /&gt; Hotline: (028) 7301 1080 &amp;ndash; (024) 7301 1080&lt;/p&gt;\n\n&lt;p&gt;&lt;a href=&quot;https://www.facebook.com/hashtag/mathnasiumathome?__eep__=6&amp;amp;__cft__[0]=AZVwQknQ721pd6uP9kSm_wmIcFplyHtE03_A4UISzjnjeTCwcEDOTP4-cKG-B-nWu_yjiJzCuBMZLrmr0DuKnwgMqh_WwaYIJ1eFQJW_XK06gKm8RER8XwN9yNgUJtCrq6UG4BhLfIhzQkMs036QiLZ8&amp;amp;__tn__=*NK-R&quot; tabindex=&quot;0&quot;&gt;#mathnasiumathome&lt;/a&gt; &lt;a href=&quot;https://www.facebook.com/hashtag/hoctoantructuyen?__eep__=6&amp;amp;__cft__[0]=AZVwQknQ721pd6uP9kSm_wmIcFplyHtE03_A4UISzjnjeTCwcEDOTP4-cKG-B-nWu_yjiJzCuBMZLrmr0DuKnwgMqh_WwaYIJ1eFQJW_XK06gKm8RER8XwN9yNgUJtCrq6UG4BhLfIhzQkMs036QiLZ8&amp;amp;__tn__=*NK-R&quot; tabindex=&quot;0&quot;&gt;#hoctoantructuyen&lt;/a&gt; &lt;a href=&quot;https://www.facebook.com/hashtag/mathnasium?__eep__=6&amp;amp;__cft__[0]=AZVwQknQ721pd6uP9kSm_wmIcFplyHtE03_A4UISzjnjeTCwcEDOTP4-cKG-B-nWu_yjiJzCuBMZLrmr0DuKnwgMqh_WwaYIJ1eFQJW_XK06gKm8RER8XwN9yNgUJtCrq6UG4BhLfIhzQkMs036QiLZ8&amp;amp;__tn__=*NK-R&quot; tabindex=&quot;0&quot;&gt;#mathnasium&lt;/a&gt; &lt;a href=&quot;https://www.facebook.com/hashtag/mathnasiumvietnam?__eep__=6&amp;amp;__cft__[0]=AZVwQknQ721pd6uP9kSm_wmIcFplyHtE03_A4UISzjnjeTCwcEDOTP4-cKG-B-nWu_yjiJzCuBMZLrmr0DuKnwgMqh_WwaYIJ1eFQJW_XK06gKm8RER8XwN9yNgUJtCrq6UG4BhLfIhzQkMs036QiLZ8&amp;amp;__tn__=*NK-R&quot; tabindex=&quot;0&quot;&gt;#mathnasiumvietnam&lt;/a&gt; &lt;a href=&quot;https://www.facebook.com/hashtag/toantuduyhoaky?__eep__=6&amp;amp;__cft__[0]=AZVwQknQ721pd6uP9kSm_wmIcFplyHtE03_A4UISzjnjeTCwcEDOTP4-cKG-B-nWu_yjiJzCuBMZLrmr0DuKnwgMqh_WwaYIJ1eFQJW_XK06gKm8RER8XwN9yNgUJtCrq6UG4BhLfIhzQkMs036QiLZ8&amp;amp;__tn__=*NK-R&quot; tabindex=&quot;0&quot;&gt;#toantuduyHoaKy&lt;/a&gt; &lt;a href=&quot;https://www.facebook.com/hashtag/toantuduy?__eep__=6&amp;amp;__cft__[0]=AZVwQknQ721pd6uP9kSm_wmIcFplyHtE03_A4UISzjnjeTCwcEDOTP4-cKG-B-nWu_yjiJzCuBMZLrmr0DuKnwgMqh_WwaYIJ1eFQJW_XK06gKm8RER8XwN9yNgUJtCrq6UG4BhLfIhzQkMs036QiLZ8&amp;amp;__tn__=*NK-R&quot; tabindex=&quot;0&quot;&gt;#toantuduy&lt;/a&gt;&lt;/p&gt
</body>
</html>
""";
String? valueContent = """<div class="s_rbox">
            <div class="title">Thiết kế website theo yêu cầu</div>
            <div class="s-headline-4"><div class="note">Để làm Marketing Online hiệu quả cao</div></div>
            <div class="desc">Tại sao website đối thủ chạy quảng cáo luôn có nhiều khách liên hệ, SEO từ khóa nhanh lên và luôn ở Top đầu, còn website mình quảng cáo càng lỗ và SEO càng tụt hạng? Nếu bạn đi sau nhưng không có lợi thế về nền tảng kỹ thuật cao hơn đối thủ sẽ không bao giờ thắng được. Nếu bạn đi trước nhưng không có sự thay đổi về công nghệ sẽ bị các đối thủ có nền tảng tốt hơn vượt qua dễ dàng. Saigon Hitech không chỉ mang đến một nền tảng công nghệ web vượt trội, mà còn tư vấn giải pháp và hỗ trợ khách hàng ứng dụng công nghệ để làm marketing online chốt đơn hàng đạt mức lợi nhuận lý tưởng.</div>
            <div class="list">
                <div>
                    <p><a href="https://saigonhitech.vn/website-doanh-nghiep-28-22.html">Thiết kế Website doanh nghiệp</a></p><p><a href="https://saigonhitech.vn/website-ban-hang-29-22.html">Thiết kế Website bán hàng</a></p><p><a href="https://saigonhitech.vn/website-thuong-mai-dien-tu-30-22.html">Thiết kế Website thương mại điện tử</a></p><p><a href="https://saigonhitech.vn/web-mau-2-22.html">Thiết kế Website mẫu</a></p>                </div>
                <div class="line-arrow">&nbsp;</div>
                <div>
                    <p><a href="javascript:;" data-index="1">Layout Creative</a></p><p><a href="javascript:;" data-index="2">Google PageSpeed</a></p><p><a href="javascript:;" data-index="3">SEO Google</a></p><p><a href="javascript:;" data-index="4">Site Audit</a></p>                </div>
            </div>
        </div>""";

var listData = [
  ItemTicket(
      urlDetail: valueDetail!,
      id: '1553',
      urlContent: valueContent!,
      sdt: '0375019474',
      dateTime: 'dateTime',
      description: 'Thông báo từ facebook',
      title: 'It first worth adding (as this answer is still popular 6 years after I initially wrote it...)',
      status: 'Mới',
      name: 'Nguyễn Công Duy'),
  ItemTicket(
      urlDetail: valueDetail,
      urlContent: valueContent,
      id: '2232',
      sdt: '0375584474',
      dateTime: 'dateTime',
      description: 'Vui lòng hỗ trợ tư vấn',
      title: 'For AFNetworking 2.0 (and also using the new NSDictionary syntax):',
      status: 'Mở',
      name: 'Tạ Quang Thắng'),
  ItemTicket(
      urlDetail: valueDetail,
      urlContent: valueContent,
      id: '3231',
      sdt: '0325652652',
      dateTime: 'dateTime',
      description: 'Kiểm tra hệ thống',
      title: 'f you are stuck using AFNetworking 1.0, you need to do it this way:',
      status: 'Xong',
      name: 'Dương Đình Quang'),
  ItemTicket(
      urlDetail: valueDetail,
      id: ' 4332',
      urlContent: valueContent,
      sdt: '021462626',
      dateTime: 'dateTime',
      description: 'Cuộc gọi nhỡ từ khách hàng ',
      title: 'Thank you very much Joseph it worked very well. I just had a question after I alloc the httpClient I release it after creating the request, I dont seem to have any crashes and seems to work well.',
      status: 'Chờ',
      name: '09094453412'),
  ItemTicket(
      urlDetail: valueDetail,
      urlContent: valueContent,
      id: '51313',
      sdt: '5958666',
      dateTime: 'dateTime',
      description: 'Cuộc hội thoại kết thúc',
      title: 'AFNetworking doc, wkiki, ref, etc, I learned a lot by following',
      status: 'Mới',
      name: 'Nguyễn Trần Thị Loan'),
  ItemTicket(
      urlDetail: valueDetail,
      id: '6321',
      sdt: '0989232312',
      urlContent: valueContent,
      dateTime: 'dateTime',
      description: 'Thông báo từ Zalo ',
      title: 'For anyone interested to implement a DropDown of custom class',
      status: 'Mở',
      name: 'Vũ Đình Giáp'),
  ItemTicket(
      urlDetail: valueDetail,
      urlContent: valueContent,
      id: '7532',
      sdt: '090923231',
      dateTime: 'dateTime',
      description: 'Yêu cầu tư vấn từ khách hàng',
      title: 'Anywhere you want to implement a DropDown you can import the Language class first use it as follow',
      status: 'Mở',
      name: '0375019477'),
  ItemTicket(
      urlDetail: valueDetail,
      urlContent: valueContent,
      id: '8545',
      sdt: '09083232321',
      dateTime: 'dateTime',
      description: 'Hỗ trợ khách hàng từ telegram',
      title: 'Place the value inside the items.then it will work',
      status: 'Mở',
      name: 'Trương Quốc Hùng'),
  ItemTicket(
      id: '9542',
      urlDetail: valueDetail,
      sdt: '09093433322',
      urlContent: valueContent,
      dateTime: 'dateTime',
      description: 'Thông báo từ Skype',
      title: 'A RenderFlex overflowed by 35 pixels on the right',
      status: 'Xong',
      name: 'Phùng Châu Đào'),
  ItemTicket(
      urlDetail: valueDetail,
      urlContent: valueContent,
      id: '10325',
      sdt: '0876454143',
      dateTime: 'dateTime',
      description: 'Hãy hỗ trợ tôi',
      title: 'Phiếu 10',
      status: 'Xong',
      name: 'Lương Văn Mạnh'),
];
var map = {};
var kq = listData.forEach((ItemTicket) {
  map[ItemTicket.id] = ItemTicket.name;
}); 
class _ItemState extends State<Item> {
  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);
    return SliverStickyHeader.builder(
      builder: (context, state) => Container(
        padding: const EdgeInsets.all(5.0),
        height: SizeExtension.safeBlockVertical! * 5,
        color: (Colors.white)
            .withOpacity(1.0 - state.scrollPercentage),
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            const Padding(
              padding: EdgeInsets.all(5.0),
              child: Text(
                'Nhân Viên Phụ Trách:',
                style: TextStyle(fontWeight: FontWeight.bold, color: Color.fromARGB(255, 64, 64, 64)),
              ),
            ),
            Text('${widget.title}', style: const TextStyle(fontSize: 15),),
          ],
        ),
      ),
      sliver: SliverList(
        key: UniqueKey(),
        delegate: SliverChildBuilderDelegate(
            (context, indexx) => Slidable(
                key: UniqueKey(),
                child: GestureDetector(
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => DetailTicketScreen(
                                itemTicket: listData[indexx],
                              ))),
                              // Check data params
                  child: ItemTicket(
                    key: UniqueKey(),
                    title: listData[indexx].title,
                    urlDetail: listData[indexx].urlDetail,
                    urlContent: listData[indexx].urlContent,
                    description: '${listData[indexx].description}  ',
                    dateTime: '${DateTime.now().toString()}   ',
                    id: '${listData[indexx].id}  ',
                    status: '${listData[indexx].status}  ',
                    sdt: '${listData[indexx].sdt}  ',
                    name: listData[indexx].name,
                  ),
                ),
                endActionPane: ActionPane(
                  motion: const ScrollMotion(),
                  dismissible: DismissiblePane(
                      key: UniqueKey(),
                      onDismissed: () async {
                        return await showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: const Text('Delete Ticket'),
                                content: SingleChildScrollView(
                                  child: ListBody(children: const [
                                    Text('You deleted this Ticket!'),
                                  ]),
                                ),
                                actions: [
                                  ElevatedButton(
                                    style: ButtonStyle(
                                      backgroundColor:
                                          MaterialStateProperty.resolveWith(
                                              (states) {
                                        // If the button is pressed, return green, otherwise blue
                                        if (states
                                            .contains(MaterialState.pressed)) {
                                          return Colors.green;
                                        }
                                        return Colors.grey[200];
                                      }),
                                    ),
                                    child: const Text(
                                      'Ok',
                                      style: TextStyle(color: Colors.black),
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        List items = listData;
                                        items.removeAt(indexx);
                                      });
                                      Navigator.pop(context);
                                    },
                                  ),
                                ],
                              );
                            });
                      }),
                  children: [
                    SlidableAction(
                      key: UniqueKey(),
                      // An action can be bigger than the others.
                      flex: 1,
                      onPressed: null,
                      backgroundColor: const Color(0xFF7BC043),
                      foregroundColor: Colors.white,
                      icon: Icons.draw_outlined,
                      label: 'Update',
                    ),
                    SlidableAction(
                      key: UniqueKey(),
                      flex: 1,
                      onPressed: (context) async {
                        return await showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: const Text('Delete Ticket?'),
                                content: SingleChildScrollView(
                                  child: ListBody(children: const [
                                    Text('Do you want to delete this ticket?'),
                                  ]),
                                ),
                                actions: [
                                  ElevatedButton(
                                    style: ButtonStyle(
                                      backgroundColor:
                                          MaterialStateProperty.resolveWith(
                                              (states) {
                                        // If the button is pressed, return green, otherwise blue
                                        if (states
                                            .contains(MaterialState.pressed)) {
                                          return Colors.green;
                                        }
                                        return Colors.grey[200];
                                      }),
                                    ),
                                    child: const Text(
                                      'Ok',
                                      style: TextStyle(color: Colors.black),
                                    ),
                                    onPressed: () {
                                      List items = listData;
                                      items.removeAt(indexx);
                                      setState(() {});
                                      Navigator.pop(context);
                                    },
                                  ),
                                  ElevatedButton(
                                    style: ButtonStyle(
                                      backgroundColor:
                                          MaterialStateProperty.resolveWith(
                                              (states) {
                                        // If the button is pressed, return green, otherwise blue
                                        if (states
                                            .contains(MaterialState.pressed)) {
                                          return Colors.green;
                                        }
                                        return Colors.grey[200];
                                      }),
                                    ),
                                    child: const Text(
                                      'Canel',
                                      style: TextStyle(color: Colors.black),
                                    ),
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                  ),
                                ],
                              );
                            });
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
