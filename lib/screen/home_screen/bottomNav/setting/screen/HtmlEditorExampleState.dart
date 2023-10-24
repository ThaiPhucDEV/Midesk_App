// ignore_for_file: prefer_interpolation_to_compose_strings, avoid_print, sort_child_properties_last, unnecessary_string_interpolations

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:html_editor_enhanced/html_editor.dart';
import 'package:file_picker/file_picker.dart';

class HtmlEditorExample extends StatefulWidget {
  HtmlEditorExample({Key? key, required this.title}) : super(key: key);

  final String title;

  @override
  HtmlEditorExampleState createState() => HtmlEditorExampleState();
}

class HtmlEditorExampleState extends State<HtmlEditorExample> {
  String result = '';
  final HtmlEditorController controller = HtmlEditorController();
  static String dataFake = ('''<p>&nbsp;</p>
        
        <table align="center" border="0" cellpadding="1" cellspacing="1" style="width:1000px">
          <tbody>
            <tr>
              <td style="background-color:#ffffff; text-align:center"><img alt="" src="https://midesk.vn/public/images/upload/1632988442_33333.png" style="height:129px; width:1000px" /></td>
            </tr>
            <tr>
            </tr>
          </tbody>
          <tbody>
            <tr>
              <td style="background-color:#ffffff; text-align:center">&nbsp;</td>
            </tr>
            <tr>
              <td colspan="2">
              <table border="0" style="background:#ffffff; line-height:20.8px; width:1000px">
                <tbody>
                  <tr>
                    <td colspan="4
                    
                    &lt;h1 style=">
                    <p style="text-align:center"><span style="font-size:12pt"><strong><span style="font-size:16.0pt"><span style="color:black">BẢNG B&Aacute;O GI&Aacute;</span></span></strong></span></p>
        
                    <table border="0" cellpadding="1" cellspacing="1" style="width:1000px">
                      <tbody>
                        <tr>
                          <td><span style="font-size:10pt"><span style="font-family:Arial,sans-serif">K&iacute;nh gửi</span></span></td>
                          <td><strong>:[HO_TEN_KH]</strong></td>
                          <td>&nbsp;</td>
                          <td>&nbsp;</td>
                          <td>&nbsp;</td>
                          <td>
                          <p style="margin-left:440px"><span style="font-size:10pt"><span style="font-family:Arial,sans-serif">Ng&agrave;y:16/9/2021</span></span></p>
                          </td>
                        </tr>
                        <tr>
                          <td><span style="font-size:10pt"><span style="font-family:Arial,sans-serif">Người nhận&nbsp;&nbsp;</span></span></td>
                          <td><strong>:[HO_TEN_LH]</strong></td>
                          <td>&nbsp;</td>
                          <td>&nbsp;</td>
                          <td>&nbsp;</td>
                          <td>
                          <p style="margin-left:440px"><span style="font-size:10pt"><span style="font-family:Arial,sans-serif">Số:&nbsp; &hellip;&hellip;/2021/BG/MSM-&hellip;&hellip;</span></span></p>
                          </td>
                        </tr>
                        <tr>
                          <td><span style="font-size:10pt"><span style="font-family:Arial,sans-serif">Điện thoại&nbsp;&nbsp;</span></span></td>
                          <td><strong>:[SO_DIEN_THOAI_LH]</strong></td>
                          <td>&nbsp;</td>
                          <td>&nbsp;</td>
                          <td>&nbsp;</td>
                          <td>
                          <p style="margin-left:440px"><span style="font-size:10pt"><span style="font-family:Arial,sans-serif">Trang:01</span></span></p>
                          </td>
                        </tr>
                        <tr>
                          <td><span style="font-size:10pt"><span style="font-family:Arial,sans-serif">Email</span></span></td>
                          <td><strong>:[EMAIL_LH]</strong></td>
                          <td>&nbsp;</td>
                          <td>&nbsp;</td>
                          <td>&nbsp;</td>
                          <td>
                          <p style="margin-left:440px"><span style="font-size:10pt"><span style="font-family:Arial,sans-serif">Rev:01</span></span></p>
                          </td>
                        </tr>
                      </tbody>
                    </table>
        
                    <p><span style="font-size:10pt"><span style="font-family:Arial,sans-serif"><span style="color:black">Ch&uacute;ng t&ocirc;i tr&acirc;n trọng gởi đến Qu&yacute; Kh&aacute;ch bảng b&aacute;o gi&aacute; như sau:</span></span></span></p>
        
                    <p>[CHI_TIET_DH]</p>
        
                    <table cellspacing="0" style="border-collapse:collapse; border:none; width:701pt">
                      <tbody>
                        <tr>
                          <td colspan="3" style="height:22.5pt; vertical-align:middle; white-space:nowrap; width:292pt"><span style="font-size:10pt"><strong><u><span style="font-family:Arial,sans-serif"><span style="color:black">C&Aacute;C ĐIỀU KHOẢN KH&Aacute;C:</span></span></u></strong></span></td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap; width:58pt">&nbsp;</td>
                          <td style="height:22.5pt; text-align:center; vertical-align:middle; white-space:nowrap; width:50pt">&nbsp;</td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap; width:34pt">&nbsp;</td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap; width:88pt">&nbsp;</td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap; width:88pt">&nbsp;</td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap; width:91pt">&nbsp;</td>
                        </tr>
                        <tr>
                          <td style="height:22.5pt; text-align:center; vertical-align:middle; white-space:nowrap"><span style="font-size:10pt"><strong><span style="font-family:Arial,sans-serif"><span style="color:black">1./</span></span></strong></span></td>
                          <td colspan="5" style="height:22.5pt; vertical-align:middle; white-space:nowrap"><span style="font-size:10pt"><span style="font-family:Arial,sans-serif"><span style="color:black">Thời gian giao h&agrave;ng: Trong v&ograve;ng 30 ng&agrave;y kể từ ng&agrave;y ký hợp đ&ocirc;̀ng v&agrave; nhận thanh to&aacute;n đợt 1.&nbsp;</span></span></span></td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                        </tr>
                        <tr>
                          <td style="height:22.5pt; text-align:center; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td colspan="2" style="height:22.5pt; vertical-align:middle; white-space:nowrap"><span style="font-size:10pt"><span style="font-family:Arial,sans-serif"><span style="color:black">Địa điểm giao h&agrave;ng: Tại địa điểm b&ecirc;n Mua y&ecirc;u cầu.</span></span></span></td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td style="height:22.5pt; text-align:center; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                        </tr>
                        <tr>
                          <td style="height:22.5pt; text-align:center; vertical-align:middle; white-space:nowrap"><span style="font-size:10pt"><strong><span style="font-family:Arial,sans-serif"><span style="color:black">2./</span></span></strong></span></td>
                          <td colspan="2" style="height:22.5pt; vertical-align:middle; white-space:nowrap"><span style="font-size:10pt"><span style="font-family:Arial,sans-serif"><span style="color:black">Ti&ecirc;u chuẩn chất lượng: H&agrave;ng mới 100%.</span></span></span></td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td style="height:22.5pt; text-align:center; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                        </tr>
                        <tr>
                          <td style="height:44.25pt; text-align:center; vertical-align:middle; white-space:nowrap"><span style="font-size:10pt"><strong><span style="font-family:Arial,sans-serif"><span style="color:black">3./</span></span></strong></span></td>
                          <td colspan="8" style="height:44.25pt; text-align:left; vertical-align:middle; white-space:normal; width:675pt"><span style="font-size:10pt"><span style="font-family:Arial,sans-serif"><span style="color:black">H&igrave;nh thức thanh to&aacute;n: Lần 1: Thanh toán 50% ngay sau khi k&yacute; hợp đồng. Lần 2:&nbsp; Thanh toán 30% khi c&oacute; th&ocirc;ng b&aacute;o giao h&agrave;ng&nbsp; v&agrave; Lần 3:&nbsp; 20% ngay sau khi nhận b&agrave;n giao thiết bị</span></span></span></td>
                        </tr>
                        <tr>
                          <td style="height:19.5pt; text-align:center; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td colspan="3" style="height:19.5pt; text-align:left; vertical-align:middle; white-space:nowrap"><span style="font-size:10pt"><em><span style="font-family:Arial,sans-serif"><span style="color:black"><span style="font-size:10pt"><span style="color:black"><em><span style="font-family:Arial,sans-serif">Đơn vị thụ hưởng: </span></em></span></span><span style="font-size:10pt"><span style="color:black"><strong><em><span style="font-family:Arial,sans-serif">C&ocirc;ng ty Cổ phần C&ocirc;ng nghệ Th&ocirc;ng Minh MiSmart</span></em></strong></span></span></span></span></em></span></td>
                          <td style="height:19.5pt; text-align:center; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td style="height:19.5pt; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td style="height:19.5pt; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td style="height:19.5pt; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td style="height:19.5pt; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                        </tr>
                        <tr>
                          <td style="height:22.5pt; text-align:center; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td colspan="5" style="height:22.5pt; text-align:left; vertical-align:middle; white-space:nowrap"><span style="font-size:10pt"><em><span style="font-family:Arial,sans-serif"><span style="color:black"><span style="font-size:10pt"><span style="color:black"><em><span style="font-family:Arial,sans-serif">Số t&agrave;i khoản:</span></em></span></span><span style="font-size:10pt"><span style="color:black"><strong><em><span style="font-family:Arial,sans-serif"> 81286868</span></em></strong></span></span><span style="font-size:10pt"><span style="color:black"><em><span style="font-family:Arial,sans-serif"> tại ng&acirc;n h&agrave;ng Thương Mại &Aacute; Ch&acirc;u </span></em></span></span><span style="font-size:10pt"><span style="color:black"><strong><em><span style="font-family:Arial,sans-serif">ACB &ndash; CN S&agrave;i G&ograve;n</span></em></strong></span></span><span style="font-size:10pt"><span style="color:black"><em><span style="font-family:Arial,sans-serif"> - TP.HCM&nbsp;</span></em></span></span></span></span></em></span></td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td style="height:22.5pt; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                        </tr>
                        <tr>
                          <td style="height:19.5pt; text-align:center; vertical-align:middle; white-space:nowrap"><span style="font-size:10pt"><strong><span style="font-family:Arial,sans-serif"><span style="color:black">4./</span></span></strong></span></td>
                          <td colspan="6" style="height:19.5pt; text-align:left; vertical-align:middle; white-space:nowrap"><span style="font-size:10pt"><span style="font-family:Arial,sans-serif"><span style="color:black">Bảo h&agrave;nh Mainboard v&agrave; c&aacute;c thiết bị (12 th&aacute;ng). Bảo h&agrave;nh pin l&agrave; 500 lần sạc. Bảo h&agrave;nh bộ sạc 6 th&aacute;ng.</span></span></span></td>
                          <td style="height:19.5pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                          <td style="height:19.5pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                        </tr>
                        <tr>
                          <td style="height:19.5pt; text-align:center; vertical-align:middle; white-space:nowrap"><span style="font-size:10pt"><strong><span style="font-family:Arial,sans-serif"><span style="color:black">5./&nbsp;</span></span></strong></span></td>
                          <td colspan="2" style="height:19.5pt; text-align:left; vertical-align:middle; white-space:nowrap"><span style="font-size:10pt"><span style="font-family:Arial,sans-serif"><span style="color:black">Ch&iacute;nh s&aacute;ch hỗ trợ tập huấn đ&agrave;o tạo điều khiển UAV:</span></span></span></td>
                          <td style="height:19.5pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                          <td style="height:19.5pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                          <td style="height:19.5pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                          <td style="height:19.5pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                          <td style="height:19.5pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                          <td style="height:19.5pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                        </tr>
                        <tr>
                          <td style="height:19.5pt; text-align:center; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td colspan="3" style="height:19.5pt; text-align:left; vertical-align:middle; white-space:nowrap"><span style="font-size:10pt"><span style="font-family:Arial,sans-serif"><span style="color:black">a. Thời gian đ&agrave;o tạo mỗi kh&oacute;a l&agrave; 12 ng&agrave;y bao gồm l&yacute; thuyết v&agrave; thực h&agrave;nh.</span></span></span></td>
                          <td style="height:19.5pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                          <td style="height:19.5pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                          <td style="height:19.5pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                          <td style="height:19.5pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                          <td style="height:19.5pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                        </tr>
                        <tr>
                          <td style="height:19.5pt; text-align:center; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td colspan="4" style="height:19.5pt; text-align:left; vertical-align:middle; white-space:nowrap"><span style="font-size:10pt"><span style="font-family:Arial,sans-serif"><span style="color:black">b. Ph&iacute; đ&agrave;o tạo cho mỗi học vi&ecirc;n l&agrave; 10.000.000 đồng (Miễn ph&iacute; 1 m&aacute;y 2 học vi&ecirc;n).&nbsp;</span></span></span></td>
                          <td style="height:19.5pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                          <td style="height:19.5pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                          <td style="height:19.5pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                          <td style="height:19.5pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                        </tr>
                        <tr>
                          <td style="height:19.5pt; text-align:center; vertical-align:middle; white-space:nowrap">&nbsp;</td>
                          <td colspan="5" style="height:19.5pt; text-align:left; vertical-align:middle; white-space:nowrap"><span style="font-size:10pt"><span style="font-family:Arial,sans-serif"><span style="color:black">c. Sau đ&agrave;o tạo sẽ cấp chứng chỉ đạt y&ecirc;u cầu vận h&agrave;nh thiết bị MiSmart Demeter VS20</span></span></span></td>
                          <td style="height:19.5pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                          <td style="height:19.5pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                          <td style="height:19.5pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                        </tr>
                        <tr>
                          <td style="height:45.75pt; text-align:center; vertical-align:middle; white-space:nowrap"><span style="font-size:10pt"><strong><span style="font-family:Arial,sans-serif"><span style="color:black">6./</span></span></strong></span></td>
                          <td colspan="8" style="height:45.75pt; text-align:left; vertical-align:middle; white-space:normal; width:675pt"><span style="font-size:10pt"><span style="font-family:Arial,sans-serif"><span style="color:black">Ch&iacute;nh s&aacute;ch hỗ trợ cấp ph&eacute;p bay: Hỗ trợ xin giấp ph&eacute;p bay cho 2 địa điểm trong 6 th&aacute;ng đầu ti&ecirc;n miễn ph&iacute;. Nếu b&ecirc;n mua c&oacute; nhu cầu mở rộng địa b&agrave;n khai th&aacute;c, hoặc gia hạn giấy ph&eacute;p bay b&ecirc;n b&aacute;n sẽ hỗ trợ thủ tục xin giấy ph&eacute;p (chi ph&iacute; do b&ecirc;n mua chịu)&nbsp;</span></span></span></td>
                        </tr>
                        <tr>
                          <td style="height:26.25pt; text-align:center; vertical-align:middle; white-space:nowrap"><span style="font-size:10pt"><strong><span style="font-family:Arial,sans-serif"><span style="color:black">5./</span></span></strong></span></td>
                          <td colspan="2" style="height:26.25pt; vertical-align:middle; white-space:nowrap"><span style="font-size:10pt"><span style="font-family:Arial,sans-serif"><span style="color:black">Bảng gi&aacute; n&agrave;y c&oacute; gi&aacute; trị trong v&ograve;ng 1 th&aacute;ng.</span></span></span></td>
                          <td style="height:26.25pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                          <td style="height:26.25pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                          <td style="height:26.25pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                          <td style="height:26.25pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                          <td style="height:26.25pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                          <td style="height:26.25pt; vertical-align:bottom; white-space:nowrap">&nbsp;</td>
                        </tr>
                      </tbody>
                    </table>
        
                    <p style="margin-left:80px"><strong>Ph&ograve;ng kinh doanh - Tel:0827667979&nbsp; </strong>&nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp;&nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp; &nbsp;(K&yacute; t&ecirc;n / Đ&oacute;ng dấu)</p>
        
                    <p style="margin-left:120px">Mail :info@mismart.ai</p>
        
                    <p style="margin-left:40px; text-align:center"><strong>MiSmart tr&acirc;n trọng cảm ơn qu&yacute; kh&aacute;ch đ&atilde; quan t&acirc;m!</strong></p>
                    </td>
                  </tr>
                  <tr>
                    <td colspan="4
                    
                    &lt;h1 style=">&nbsp;</td>
                  </tr>
                </tbody>
              </table>
              </td>
            </tr>
          </tbody>
          <tbody>
            <tr>
              <td colspan="1">
              <p style="margin-left:40px"><span style="font-size:14px"><strong>C&Ocirc;NG TY CỔ PHẦN C&Ocirc;NG NGHỆ TH&Ocirc;NG MINH MISMART</strong></span><span style="font-size:18px"><strong>&nbsp;<img alt="" src="https://midesk.vn/public/images/upload/1632989121_55555.png" style="height:9px; width:550px" /></strong></span></p>
        
              <table cellpadding="1" cellspacing="1" style="width:1000px">
                <tbody>
                  <tr>
                    <td>
                    <p style="margin-left:40px"><img alt="" src="https://midesk.vn/public/images/upload/1632993906_map1.png" style="float:left; height:20px; width:20px" />Trụ sở: <strong>68 Nguyễn Huệ, Phường Bến Ngh&eacute;, </strong></p>
                    </td>
                    <td>&nbsp;</td>
                    <td>
                    <p style="margin-left:40px"><img alt="" src="https://midesk.vn/public/images/upload/1632994119_drone.png" style="float:left; height:18px; width:20px" />Xưởng sản xuất Drone Test Lab:</p>
                    </td>
                  </tr>
                  <tr>
                    <td>
                    <p style="margin-left:40px"><strong>Quận 1, TP.HCM</strong></p>
                    </td>
                    <td>&nbsp;</td>
                    <td>
                    <p style="margin-left:40px"><strong>850&nbsp;Xa Lộ H&agrave; Nội, Phường Hiệp Ph&uacute;,&nbsp;Th&agrave;nh phố Thủ Đức</strong></p>
                    </td>
                  </tr>
                </tbody>
              </table>
        
              <table cellpadding="1" cellspacing="1" style="width:1000px">
                <tbody>
                  <tr>
                    <td>
                    <p style="margin-left:40px"><strong><img alt="" src="https://midesk.vn/public/images/upload/1632993996_phone_x.png" style="float:left; height:20px; width:20px" />1800282859</strong></p>
                    </td>
                    <td>
                    <p style="margin-left:40px"><strong><img alt="" src="https://midesk.vn/public/images/upload/1632994425_internetx.png" style="float:left; height:20px; width:20px" />https://mismart.ai</strong></p>
                    </td>
                    <td>&nbsp; &nbsp; &nbsp; &nbsp;&nbsp;</td>
                    <td>
                    <p style="margin-left:40px"><img alt="" src="https://midesk.vn/public/images/upload/1632994735_t.png" style="float:left; height:20px; width:20px" />M&atilde; số thuế:</p>
                    </td>
                    <td>
                    <p style="margin-left:40px"><img alt="" src="https://midesk.vn/public/images/upload/1632994837_dollars.png" style="float:left; height:20px; width:20px" />Số t&agrave;i khoản ng&acirc;n h&agrave;ng:<strong> </strong></p>
                    </td>
                  </tr>
                  <tr>
                    <td>
                    <p style="margin-left:40px"><strong><img alt="" src="https://midesk.vn/public/images/upload/1632993996_phone_x.png" style="float:left; height:20px; width:20px" />02877775928</strong></p>
                    </td>
                    <td>
                    <p style="margin-left:40px"><strong><img alt="" src="https://midesk.vn/public/images/upload/1632994425_internetx.png" style="float:left; height:20px; width:20px" />info@mismart.ai</strong></p>
                    </td>
                    <td>&nbsp;</td>
                    <td>
                    <p style="margin-left:40px"><img alt="" src="https://midesk.vn/public/images/upload/1632994735_t.png" style="float:left; height:20px; width:20px" /><strong>031654643</strong></p>
                    </td>
                    <td>
                    <p style="margin-left:40px"><img alt="" src="https://th.bing.com/th/id/R.df52ebfe129ea448eef2ddb549248f5a?rik=3gEHp7u%2fupyWmw&riu=http%3a%2f%2fparade.com%2fwp-content%2fuploads%2f2014%2f05%2fPikachu.jpg&ehk=so6hSHx35jAYgFY7vQ3YY3nfGwIMw1m5Ll2vw6zZOjA%3d&risl=&pid=ImgRaw&r=0" style="float:left; height:20px; width:20px" /><strong>81286868 - Ng&acirc;n h&agrave;ng&nbsp;ACB CN HCM</strong></p>
                    </td>
                  </tr>
                </tbody>
              </table>
              </td>
            </tr>
          </tbody>
        </table>
        
        <p>&nbsp;</p>''');
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (!kIsWeb) {
          controller.clearFocus();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          elevation: 0,
          actions: [
            IconButton(
                icon: Icon(Icons.refresh),
                onPressed: () {
                  if (kIsWeb) {
                    controller.reloadWeb();
                  } else {
                    controller.editorController!.reload();
                  }
                })
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            controller.toggleCodeView();
          },
          child: Text(r'<\>',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        body: Container(
          width: MediaQuery.of(context).size.width,
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                HtmlEditor(
                  controller: controller,
                  htmlEditorOptions: HtmlEditorOptions(
                    hint: 'Your text here...',
                    shouldEnsureVisible: true,
                    initialText: dataFake,
                  ),
                  htmlToolbarOptions: HtmlToolbarOptions(
                    toolbarItemHeight: 20,
                    toolbarPosition: ToolbarPosition.aboveEditor, //by default
                    toolbarType: ToolbarType.nativeScrollable, //by default
                    onButtonPressed: (ButtonType type, bool? status,
                        Function? updateStatus) {
                      print(
                          "button '${describeEnum(type)}' pressed, the current selected status is $status");
                      return true;
                    },
                    onDropdownChanged: (DropdownType type, dynamic changed,
                        Function(dynamic)? updateSelectedItem) {
                      print(
                          "dropdown '${describeEnum(type)}' changed to $changed");
                      return true;
                    },
                    mediaLinkInsertInterceptor:
                        (String url, InsertFileType type) {
                      print(url);
                      return true;
                    },
                    mediaUploadInterceptor:
                        (PlatformFile file, InsertFileType type) async {
                      print(file.name); //filename
                      print(file.size); //size in bytes
                      print(file.extension); //file extension (eg jpeg or mp4)
                      return true;
                    },
                  ),
                  otherOptions: OtherOptions(height: 350),
                  callbacks: Callbacks(onBeforeCommand: (String? currentHtml) {
                    print('html before change is $currentHtml');
                  }, onChangeContent: (String? changed) {
                    print('content changed to $changed');
                  }, onChangeCodeview: (String? changed) {
                    print('code changed to $changed');
                  }, onChangeSelection: (EditorSettings settings) {
                    print('parent element is ${settings.parentElement}');
                    print('font name is ${settings.fontName}');
                  }, onDialogShown: () {
                    print('dialog shown');
                  }, onEnter: () {
                    print('enter/return pressed');
                  }, onFocus: () {
                    print('editor focused');
                  }, onBlur: () {
                    print('editor unfocused');
                  }, onBlurCodeview: () {
                    print('codeview either focused or unfocused');
                  }, onInit: () {
                    print('init');
                  },
                      //this is commented because it overrides the default Summernote handlers
                      /*onImageLinkInsert: (String? url) {
                      print(url ?? "unknown url");
                    },
                    onImageUpload: (FileUpload file) async {
                      print(file.name);
                      print(file.size);
                      print(file.type);
                      print(file.base64);
                    },*/
                      onImageUploadError: (FileUpload? file, String? base64Str,
                          UploadError error) {
                    print(describeEnum(error));
                    print(base64Str ?? '');
                    if (file != null) {
                      print(file.name);
                      print(file.size);
                      print(file.type);
                    }
                  }, onKeyDown: (int? keyCode) {
                    print('$keyCode key downed');
                    print(
                        'current character count: ${controller.characterCount}');
                  }, onKeyUp: (int? keyCode) {
                    print('$keyCode key released');
                  }, onMouseDown: () {
                    print('mouse downed');
                  }, onMouseUp: () {
                    print('mouse released');
                  }, onNavigationRequestMobile: (String url) {
                    print(url);
                    return NavigationActionPolicy.ALLOW;
                  }, onPaste: () {
                    print('pasted into editor');
                  }, onScroll: () {
                    print('editor scrolled');
                  }),
                  plugins: [
                    SummernoteAtMention(
                        getSuggestionsMobile: (String value) {
                          var mentions = <String>['test1', 'test2', 'test3'];
                          return mentions
                              .where((element) => element.contains(value))
                              .toList();
                        },
                        mentionsWeb: ['test1', 'test2', 'test3'],
                        onSelect: (String value) {
                          print(value);
                        }),
                  ],
                ),
                TextButton(
                  style: TextButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.secondary),
                  onPressed: () {
                    controller.insertHtml(dataFake);
                  },
                  child: Text('Insert HTML',
                      style: TextStyle(color: Colors.white)),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      TextButton(
                        style: TextButton.styleFrom(
                            backgroundColor: Colors.blueGrey),
                        onPressed: () {
                          controller.undo();
                        },
                        child:
                            Text('Undo', style: TextStyle(color: Colors.white)),
                      ),
                      SizedBox(
                        width: 16,
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                            backgroundColor: Colors.blueGrey),
                        onPressed: () {
                          controller.clear();
                        },
                        child: Text('Reset',
                            style: TextStyle(color: Colors.white)),
                      ),
                      SizedBox(
                        width: 16,
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).colorScheme.secondary),
                        onPressed: () async {
                          var txt = await controller.getText();
                          // if (txt.contains('src=\"data:')) {
                          //   txt =
                          //       '<text removed due to base-64 data, displaying the text could cause the app to crash>';
                          // }
                          setState(() {
                            result = txt;
                          });
                        },
                        child: Text(
                          'Submit',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      SizedBox(
                        width: 16,
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).colorScheme.secondary),
                        onPressed: () {
                          controller.redo();
                        },
                        child: Text(
                          'Redo',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(result),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      TextButton(
                        style: TextButton.styleFrom(
                            backgroundColor: Colors.blueGrey),
                        onPressed: () {
                          controller.disable();
                        },
                        child: Text('Disable',
                            style: TextStyle(color: Colors.white)),
                      ),
                      SizedBox(
                        width: 16,
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).colorScheme.secondary),
                        onPressed: () async {
                          controller.enable();
                        },
                        child: Text(
                          'Enable',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      TextButton(
                        style: TextButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).colorScheme.secondary),
                        onPressed: () {
                          controller.insertText('Google');
                        },
                        child: Text('Insert Text',
                            style: TextStyle(color: Colors.white)),
                      ),
                      SizedBox(
                        width: 16,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      TextButton(
                        style: TextButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).colorScheme.secondary),
                        onPressed: () async {
                          controller.insertLink(
                              'Google linked', 'https://google.com', true);
                        },
                        child: Text(
                          'Insert Link',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      SizedBox(
                        width: 16,
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).colorScheme.secondary),
                        onPressed: () {
                          controller.insertNetworkImage(
                              'https://www.google.com/images/branding/googlelogo/2x/googlelogo_color_92x30dp.png',
                              filename: 'Google network image');
                        },
                        child: Text(
                          'Insert network image',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      TextButton(
                        style: TextButton.styleFrom(
                            backgroundColor: Colors.blueGrey),
                        onPressed: () {
                          controller.addNotification(
                              'Info notification', NotificationType.info);
                        },
                        child:
                            Text('Info', style: TextStyle(color: Colors.white)),
                      ),
                      SizedBox(
                        width: 16,
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                            backgroundColor: Colors.blueGrey),
                        onPressed: () {
                          controller.addNotification(
                              'Warning notification', NotificationType.warning);
                        },
                        child: Text('Warning',
                            style: TextStyle(color: Colors.white)),
                      ),
                      SizedBox(
                        width: 16,
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).colorScheme.secondary),
                        onPressed: () async {
                          controller.addNotification(
                              'Success notification', NotificationType.success);
                        },
                        child: Text(
                          'Success',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      SizedBox(
                        width: 16,
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).colorScheme.secondary),
                        onPressed: () {
                          controller.addNotification(
                              'Danger notification', NotificationType.danger);
                        },
                        child: Text(
                          'Danger',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      TextButton(
                        style: TextButton.styleFrom(
                            backgroundColor: Colors.blueGrey),
                        onPressed: () {
                          controller.addNotification('Plaintext notification',
                              NotificationType.plaintext);
                        },
                        child: Text('Plaintext',
                            style: TextStyle(color: Colors.white)),
                      ),
                      SizedBox(
                        width: 16,
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).colorScheme.secondary),
                        onPressed: () async {
                          controller.removeNotification();
                        },
                        child: Text(
                          'Remove',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
