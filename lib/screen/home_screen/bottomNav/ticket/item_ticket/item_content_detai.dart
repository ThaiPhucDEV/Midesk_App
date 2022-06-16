import 'dart:async';
import 'dart:io';
import 'package:html/parser.dart' as htmlparser;
import 'package:html/dom.dart' as dom;
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:webview_flutter/webview_flutter.dart';

class ItemContentDetail extends StatefulWidget {
  const ItemContentDetail({Key? key}) : super(key: key);

  @override
  State<ItemContentDetail> createState() => _ItemContentDetailState();
}

String htmlData2 = """<div class="s_rbox">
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
String htmlData = """ <!DOCTYPE html>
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

/// sanitize or query document here

class _ItemContentDetailState extends State<ItemContentDetail> {
  @override
  void initState() {
    super.initState();
    if (Platform.isAndroid) WebView.platform = AndroidWebView();
  }

  convertHtmlToString(String value) {
    var unescape = HtmlUnescape();
    var text = unescape.convert(value);
    return text;
  }

  ScrollController _controller = ScrollController();
  //late WebViewController _controllerwebview;
  final Completer<WebViewController> _controllerwebview =
      Completer<WebViewController>();
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: AlwaysScrollableScrollPhysics(),
      controller: _controller,
      itemCount: 1,
      itemBuilder: (context, index) => SingleChildScrollView(
        child: Column(
          children: [
            Divider(
              thickness: 1,
            ),
            Container(
              padding: EdgeInsets.only(left: 15.0, top: 20.0, bottom: 20.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0, top: 2.0),
                        child: Text('Comment'),
                      )
                    ],
                  ),
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.amber,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 10.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [Text('Username'), Text('create data')],
                        ),
                      )
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.only(left: 15.0, bottom: 10.0),
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Detail Content'),
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0, top: 5.0),
                          child: Text(
                            'This is example of Detail content Midesk 2022',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 5.0),
                          child: Text(
                            'Detail HTML',
                            style: TextStyle(
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                  htmlData.isEmpty
                      ? Container()
                      : buildDetailHTML(context, htmlData),
                  // Visibility(
                  //   visible: _isVisible,
                  //   child: SizedBox(
                  //     height: 600.0,
                  //     child: Center(
                  //       child: WebView(
                  //         javascriptMode: JavascriptMode.unrestricted,
                  //         initialUrl:
                  //             'https://fb.com', //webview để show , js để lấy thẻ div để  show webview
                  //       ),
                  //     ),
                  //   ),
                  // )
                ],
              ),
            ),
            Divider(
              thickness: 1,
            ),
            Container(
              padding: const EdgeInsets.all(15.0),
              child: Row(children: [
                CircleAvatar(
                  backgroundColor: Colors.red,
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text('Username'), Text('create date')],
                  ),
                )
              ]),
            ),
            Container(
                padding: const EdgeInsets.all(15.0),
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5.0),
                      child: Text('Detail Content'),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0, top: 5.0),
                      child: Text(
                        'This is example of Detail content Midesk 2022',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                    Text(
                      'Detail HTML',
                      style: TextStyle(
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    htmlData2.isEmpty
                        ? Container()
                        : buildDetailHTML(context, htmlData2)
                  ],
                )),
          ],
        ),
      ),
    );
  }

//  Widget html = Html(
//   document: document ,
// );
  Widget buildDetailHTML(BuildContext context, String value) {
    return Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Html(
          data: convertHtmlToString(value),
        )
        //Text('Detail HTML'),
        );
  }
}
