import 'dart:async';
import 'dart:io';
import 'package:html/parser.dart' as htmlparser;
import 'package:html/dom.dart' as dom;
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:midesk/appdata/HexColor.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen_Webview.dart';
import 'package:webview_flutter/webview_flutter.dart';

class ItemContentDetail extends StatefulWidget {
  ItemContentDetail({Key? key, required this.ticket}) : super(key: key);
  Ticket ticket;
  @override
  State<ItemContentDetail> createState() => _ItemContentDetailState();
}

/// sanitize or query document here

class _ItemContentDetailState extends State<ItemContentDetail> {
  late List<XFile> _image = [];
  List<XFile>? imageFileList = [];
  final Completer<WebViewController> _controllerWebView =
      Completer<WebViewController>();
  final ImagePicker imagePicker = ImagePicker();

  getImageFromGallery(BuildContext context) async {
    final List<XFile>? selectedImages = await imagePicker.pickMultiImage();
    if (selectedImages!.isNotEmpty) {
      imageFileList!.addAll(selectedImages);
    }
    print("Image List Length:" + imageFileList!.length.toString());
    setState(() {
      _image = imageFileList!;
    });
  }

  @override
  void initState() {
    super.initState();

    if (Platform.isAndroid) WebView.platform = AndroidWebView();

    // _image = widget.ticket.list!;
    // // _files = widget.itemTicket.files!;
    // imageFileList = widget.ticket.list!;
  }

  convertHtmlToString(dynamic value) {
    var unescape = HtmlUnescape();
    var text = unescape.convert(value);
    return text;
  }

  dynamic link;

  String link2 =
      '/data/user/0/com.example.midesk/cache/image_picker65738497834519593.jpg';
  var txt1 =
      '''<header class="detail__header"><h1 class="detail__title">Thủ tướng Phạm Minh Chính: Bám sát thực tiễn để xử lý vấn đề đất đai</h1>
            <div class="detail__time"><span class="detail__author"><i class="fal fa-user me-1"></i>Việt An </span>
                <time><i class="fal fa-clock me-1"></i>13:53 21/07/2022</time></div>

            <div class="detail__tools"><span>Chia sẻ</span>
        <a href="https://www.facebook.com/sharer/sharer.php?u=https://kinhtedothi.vn/thu-tuong-pham-minh-chinh-bam-sat-thuc-tien-de-xu-ly-van-de-dat-dai.html" onclick="popupCenter({url:this.href,title:'Share on facebook', w:530,h:300}); return false;" target="_blank" title="Share on Facebook" class="item item-facebook"><i class="fab fa-facebook-f"></i></a>
        <a href="https://twitter.com/share?url=https://kinhtedothi.vn/thu-tuong-pham-minh-chinh-bam-sat-thuc-tien-de-xu-ly-van-de-dat-dai.html&amp;via=TWITTER_HANDLE&amp;text=Thủ tướng Phạm Minh Chính: Bám sát thực tiễn để xử lý vấn đề đất đai" class="item item-twitter" onclick="popupCenter({url:this.href,title:'Share on twitter', w:530,h:300}); return false;"><i class="fab fa-twitter"></i></a>
        <div class="item item-zalo" title="Chia sẻ qua Zalo" style="cursor:pointer" data-href="https://kinhtedothi.vn/thu-tuong-pham-minh-chinh-bam-sat-thuc-tien-de-xu-ly-van-de-dat-dai.html" data-oaid="1618642738292299116" data-layout="4" data-color="white" data-customize="true"><img src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABAAAAAUCAYAAACEYr13AAAACXBIWXMAAAsTAAALEwEAmpwYAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAEdSURBVHgBnVTtDYIwED2M/2WEOoGMoBu4gTgBcQJlAtwAnYA4AWwAToBOAE5Q38UjIU2h4EsebS9998UBEaC1jsBcT0MDZqBirYdNiDUFY7ACWxqHD+7BA7hjBzk2L8/zjjQDnW6BxxtU9B8+nEGATSaGoRKeyPDai66w1MQl9Axc18YQBsIdHBRyl3tQgsVo2ewUrMGLYU/F7tMY5FJu2CJ5lcolPosDZWTUmBnZxKFE2VoyylxiaxScEzOjIQe2uruMApc4Gai7nlN34MrIxFIiJmCMwah64jP9Rry1OOF7Dx4uHmX+Erc4rI3oPLqrgcCKNeCJpOshzQT3hbULObv+ATYUoL/E4w4m0otqopibHYG3fjqlno5aNP4X0QRio12c6d4AAAAASUVORK5CYII=" alt="" class="img-fluid"></div>
        <a href="mailto:?&amp;subject=Thủ tướng Phạm Minh Chính: Bám sát thực tiễn để xử lý vấn đề đất đai" rel="nofollow" class="item item-envelope" title="Chia sẻ qua email"><i class="fal fa-envelope"></i></a></div><div class="detail__googlenews mt-2"><a class="px-3 py-1 rounded-pill bg-light d-inline-block" href="https://news.google.com/s/CBIw_7m63yc?sceid=VN:vi&amp;sceid=VN:vi&amp;r=0&amp;oc=1" title="Theo dõi báo Kinh tế đô thị trên Google news"><span class="mr-1">Theo dõi Kinh tế đô thị trên</span>
            <img src="data:image/png;base64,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" alt="Kinh tế đô thị trên Google news" class="img-fluid"></a></div>
            <h2 class="detail__summary">Kinhtedothi – &nbsp;Theo Thủ tướng Chính phủ Phạm Minh Chính, xây dựng, hoàn thiện thể chế về đất đai là vấn đề khó, phức tạp nên đòi hỏi phải nghiên cứu kỹ, song không cầu toàn, không nóng vội, bám sát và lấy thực tiễn làm thước đo để thực hiện.</h2><figure class="detail__avatar"><img src="https://static.kinhtedothi.vn/w900/images/upload/2022/07/21/img7583-16583694535051084026339.jpg" alt="Thủ tướng Chính phủ Phạm Minh Chính truyền đạt chuyên đề về &quot;Tiếp tục đổi mới, hoàn thiện thể chế, chính sách, nâng cao hiệu lực, hiệu quả quản lý và sử dụng đất, tạo động lực đưa nước ta trở thành nước phát triển có thu nhập cao&quot;. Ảnh: VGP" class="img-fluid"><figcaption>Thủ tướng Chính phủ Phạm Minh Chính truyền đạt chuyên đề về "Tiếp tục đổi mới, hoàn thiện thể chế, chính sách, nâng cao hiệu lực, hiệu quả quản lý và sử dụng đất, tạo động lực đưa nước ta trở thành nước phát triển có thu nhập cao". Ảnh: VGP</figcaption></figure></header>''';
  var txt2 =
      '''<a href="https://www.w3schools.com">Visit W3Schools</a></br><div class="item item-zalo" title="Chia sẻ qua Zalo" style="cursor:pointer" data-href="https://kinhtedothi.vn/thu-tuong-pham-minh-chinh-bam-sat-thuc-tien-de-xu-ly-van-de-dat-dai.html" data-oaid="1618642738292299116" data-layout="4" data-color="white" data-customize="true"><img src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABAAAAAUCAYAAACEYr13AAAACXBIWXMAAAsTAAALEwEAmpwYAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAEdSURBVHgBnVTtDYIwED2M/2WEOoGMoBu4gTgBcQJlAtwAnYA4AWwAToBOAE5Q38UjIU2h4EsebS9998UBEaC1jsBcT0MDZqBirYdNiDUFY7ACWxqHD+7BA7hjBzk2L8/zjjQDnW6BxxtU9B8+nEGATSaGoRKeyPDai66w1MQl9Axc18YQBsIdHBRyl3tQgsVo2ewUrMGLYU/F7tMY5FJu2CJ5lcolPosDZWTUmBnZxKFE2VoyylxiaxScEzOjIQe2uruMApc4Gai7nlN34MrIxFIiJmCMwah64jP9Rry1OOF7Dx4uHmX+Erc4rI3oPLqrgcCKNeCJpOshzQT3hbULObv+ATYUoL/E4w4m0otqopibHYG3fjqlno5aNP4X0QRio12c6d4AAAAASUVORK5CYII=" alt="" class="img-fluid"></div>
  <a href="https://g.page/congnghesaigon?share">Locator Sai gon technology university</a>''';
  var txt =
      '''<h3>Giá tiêu thay đổi </h3><p>Kinhtedothi - Giá tiêu hôm nay 28/7 trong khoảng 70.000 - 73.500 đồng/kg. So với đầu tháng giá tiêu trong nước đang cao hơn 1.000 - 1.500 đồng/kg. Cùng với đó giá tiêu đen và tiêu trắng xuất khẩu của Việt Nam tăng 100 USD/tấn.</p><a href="https://r-log.dable.io/s/kinhtedothi.vn/u/47160486.1655263175218/click_redirect?source=637873556336262985&amp;pick=637945644139650011&amp;rm=50.1.1&amp;cm=50.1.1&amp;channel=Side_bar.group1&amp;reco_type=hot-items&amp;cid=47160486.1655263175218&amp;widget_id=G7Z0KnXW&amp;request_id=lRply4X84fOXzqYO&amp;reco_list_lz=NobwRAlgJmBcYDYDMB2AnAFgKwIxgjEmglgAyn75gA0YAtgKYAuAFgPYzxkB0%2BvYAX2rhocRKkw4sADkxJSAJiSoUNes3acwPPlSEitydBiT4U%2BUkhxFiCNY1YcxO-vsiGJ2KwrTLKSEwx7DScuUl5XYXcxI18FfBN8TBRpQgQ7WgdNZ3DdQSjReFjsFCwUBBRTZFIsIMyQrRc9Ao9jDGkFUgRSdAUsZSxgx0bcyIMYzzLSDG7pSoQ0WqHssIjm8aLJhRSUzHaMFDr1YZy1-I3xYywE8uuCGYVpZdDtUb0AXSA&amp;url=https%3A%2F%2Fkinhtedothi.vn%2Fgia-tieu-hom-nay-28-7-hoi-phuc-truoc-cuoc-hop-tang-lai-suat-usd-cua-fed.html&amp;body_length=29345&amp;ua=Mozilla%2F5.0%20(Windows%20NT%2010.0%3B%20Win64%3B%20x64)%20AppleWebKit%2F537.36%20(KHTML%2C%20like%20Gecko)%20Chrome%2F103.0.5060.134%20Safari%2F537.36&amp;ref=" target="_top" class="item-link"><div class="thumbnail-wrap wh-ratio-16by10"><img alt="" src="https://images.dable.io/thumbnail/static.kinhtedothi.vn/250X157/d80/5b15a8ae015217f57aa1d801ce65185903905.jpeg" onerror="this.setAttribute('err', '1');" class="thumbnail"></div><div data-item_id="637945644139650011" class="name">Giá tiêu hôm nay 28/7: Hồi phục trước cuộc họp tăng lãi suất USD của Fed</div></a>''';
  String formatTime(DateTime? time) {
    if (time != null) {
      String dateString = DateFormat('dd/MM/yyyy').format(time);
      return dateString;
    }
    return 'n/a';
  }

  String formatTimeShort(DateTime? time) {
    if (time != null) {
      String dateString = DateFormat.Hm().format(time);
      return dateString;
    }
    return 'n/a';
  }

  ScrollController _controller = ScrollController();
  //late WebViewController _controllerwebview;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      controller: _controller,
      itemCount: 1,
      itemBuilder: (context, index) => SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.only(top: 12.0),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(10.0, 00.0, 10.0, 00.0),
                child: _buildMessageAssignee(context),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(10.0, 12.0, 10.0, 00.0),
                child: _buildMessageContact(context),
              )
            ],
          ),
        ),
      ),
    );
  }

  _buildMessageAssignee(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
          border: Border.all(
            width: 0.2,
            color: ColorHex.borderMessage.ConvertHextoColor(),
          ),
          color: ColorHex.backgroundNote.ConvertHextoColor(),
          borderRadius: BorderRadius.all(Radius.circular(17.0))),
      child: Column(
        children: [
          Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundImage:
                        AssetImage('${widget.ticket.requester_type}'),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 13.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: MediaQuery.of(context).size.width * 0.5,
                          padding: const EdgeInsets.only(bottom: 5.0),
                          child: Text('${widget.ticket.createby} ',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: ColorHex.name.ConvertHextoColor(),
                                fontSize: 16.0,
                              )),
                        ),
                        Text(
                            '${formatTime(DateTime.now()) + '-' + formatTimeShort(DateTime.now())}',
                            style: TextStyle(
                              fontSize: 13.0,
                              color: '#9E9E9E'.ConvertHextoColor(),
                            ))
                      ],
                    ),
                  )
                ],
              ),
              Container(
                padding: const EdgeInsets.only(top: 10.0),
                child: widget.ticket.channel == null
                    ? Container()
                    : buildDetailHTML(context, widget.ticket.channel),
              ),
            ],
          ),
        ],
      ),
    );
  }

  _buildMessageContact(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
          border: Border.all(
            width: 0.3,
            color: ColorHex.borderMessage.ConvertHextoColor(),
          ),
          borderRadius: BorderRadius.all(Radius.circular(17.0))),
      child: Column(
        children: [
          Container(
            child: Row(children: [
              CircleAvatar(
                backgroundImage: AssetImage(widget.ticket.status.toString()),
              ),
              Container(
                width: MediaQuery.of(context).size.width * 0.5,
                padding: const EdgeInsets.only(left: 13.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5.0),
                      child: Text('Trương Chấn Danh',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: '#69BC86'.ConvertHextoColor(),
                            fontSize: 16.0,
                          )),
                    ),
                    Text(
                        '${formatTime(DateTime.now()) + '-' + formatTimeShort(DateTime.now())}',
                        style: TextStyle(
                          fontSize: 13.0,
                          color: '#9E9E9E'.ConvertHextoColor(),
                        ))
                  ],
                ),
              )
            ]),
          ),
          Container(
              padding: const EdgeInsets.only(top: 10.0),
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  widget.ticket.channel == null
                      ? Container()
                      : Column(
                          children: [
                            buildDetailHTML(context, txt),
                            // Row(
                            //   children: [
                            //     buildItemImage(
                            //         context, link2, 'assets/images/a.png'),
                            //     buildItemImage(
                            //         context, link2, 'assets/images/kh1.png'),
                            //     // Image.file(
                            //     //   File(_image[0].path.toString()),
                            //     //   width:
                            //     //       MediaQuery.of(context).size.width * 0.2,
                            //     //   height:
                            //     //       MediaQuery.of(context).size.height * 0.15,
                            //     // ),
                            //   ],
                            // )
                          ],
                        )
                ],
              )),
        ],
      ),
    );
  }

//  Widget html = Html(
//   document: document ,
// );
  Widget buildDetailHTML(BuildContext context, String? value) {
    return Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Column(
          children: [
            Html(
              data: convertHtmlToString(value!),
              onLinkTap: (url, _, __, ___) {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => ScreenWebView(
                              url: url!,
                            )));
              },
            ),
          ],
        )
        //Text('Detail HTML'),
        );
  }

  buildItemImage(BuildContext context, dynamic url, dynamic image) {
    return Container(
      padding: EdgeInsets.all(5.0),
      alignment: Alignment.centerLeft,
      child: Column(
        children: [
          SizedBox(
              child:
                  //  Image.file(
                  //     File(_image[0].path.toString()),
                  //     width: MediaQuery.of(context).size.width * 0.2,
                  //     height: MediaQuery.of(context).size.height * 0.15,
                  //   ),
                  Image.asset(
            image,
            width: MediaQuery.of(context).size.width * 0.2,
            height: MediaQuery.of(context).size.height * 0.15,
          )),
          Container(
            width: MediaQuery.of(context).size.height * 0.1,
            child: Text(
              '${url.substring(38)}',
              style: TextStyle(fontSize: 8.0),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          )
        ],
      ),
    );
  }
}
