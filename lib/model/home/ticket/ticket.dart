import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:midesk/libs/src/ua.dart';

part 'ticket.g.dart';

@JsonSerializable()
class Ticket {
  final int id;
  int? ticket_id;
  String? title;
  int? priority;
  String? status;
  int? category;
  int? assign_agent;
  int? assign_team;
  int? requester;
  int? groupid;
  String? createby;
  String? channel;
  String? requester_type;
  int? datecreate;
  int? is_delete;
  String? is_delete_date;
  DateTime? is_delete_creby;

  List<XFile>? list;
  List<File>? files;

  Ticket({
    required this.id,
    required this.list,
    this.files,
    required this.ticket_id,
    required this.title,
    required this.priority,
    required this.status,
    required this.category,
    required this.assign_agent,
    required this.assign_team,
    required this.requester,
    required this.groupid,
    required this.createby,
    required this.channel,
    required this.requester_type,
    required this.datecreate,
    required this.is_delete,
    required this.is_delete_date,
    required this.is_delete_creby,
  });
  dynamic get values {
    return createby;
  }

  Map<String, dynamic> toJson() => _$TicketToJson(this);
  static List<Ticket> fakeDataAssignee = [
    Ticket(
      list: [],
      id: 2224,
      files: [],
      ticket_id: 3,
      title: '10 Member',
      priority: 211,
      status: 'Open',
      category: 212,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: 'R & D',
      channel: 'Normal',
      requester_type: 'assets/images/user_3.png',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: 'Tạ Xuân Nam',
      is_delete_creby: null,
    ),
    Ticket(
      list: [],
      id: 2224,
      files: [],
      ticket_id: 3,
      title: '5 Member',
      priority: 211,
      status: 'Open',
      category: 212,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: 'Tester',
      channel: 'Normal',
      requester_type: 'assets/images/user_3.png',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: 'Tạ Xuân Nam',
      is_delete_creby: null,
    ),
    Ticket(
      list: [],
      id: 2224,
      files: [],
      ticket_id: 3,
      title: '3 Member',
      priority: 211,
      status: 'Open',
      category: 212,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: 'Sale',
      channel: 'Normal',
      requester_type: 'assets/images/user_3.png',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: 'Tạ Xuân Nam',
      is_delete_creby: null,
    ),
    Ticket(
      list: [],
      id: 2224,
      files: [],
      ticket_id: 3,
      title: '2 Member',
      priority: 211,
      status: 'Open',
      category: 212,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: 'System',
      channel: 'Normal',
      requester_type: 'assets/images/user_3.png',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: 'Tạ Xuân Nam',
      is_delete_creby: null,
    ),
  ];
  static List<Ticket> fakeData = [
    Ticket(
      list: [],
      id: 2224,
      files: [],
      ticket_id: 3,
      title:
          'Giải pháp điện toán đám mây và các công nghệ mới hiện hành, các doanh nghiệp sẽ phải tốn thời gian công sức để lựa chọn các giải pháp phù hợp',
      priority: 211,
      status: 'Open',
      category: 212,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: 'Nguyễn Thành Tâm',
      channel: 'Normal',
      requester_type: 'assets/images/user_3.png',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: 'Tạ Xuân Nam',
      is_delete_creby: null,
    ),
    Ticket(
      list: [],
      files: [],
      id: 1122,
      ticket_id: 3,
      title:
          'Công nghệ mang đến cho các doanh nghiệp nhiều cơ hội lớn để phát triển và cạnh tranh. Nó có thể thúc đẩy sự đổi mới và giúp cải tiến các sản phẩm và dịch vụ được cung cấp',
      priority: 21,
      status: 'Solved',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: 'Lưu Chí Diễn',
      channel: 'High',
      requester_type: 'assets/images/user_5.png',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: 'Lê Văn Chí',
      is_delete_creby: null,
    ),
    Ticket(
      list: [],
      files: [],
      id: 4421,
      ticket_id: 3,
      title: 'Đã trả lời vấn đáp của Khách',
      priority: 21,
      status: 'New',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: 'Phùng Thanh Khang',
      channel: 'Urgent',
      requester_type: 'assets/images/user_2.png',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: 'Đào Văn Tính',
      is_delete_creby: null,
    ),
    Ticket(
      list: [],
      files: [],
      id: 2245,
      ticket_id: 3,
      title:
          'Đội ngũ Tư vấn và Giải pháp Công nghệ của chúng tôi sẽ làm việc cùng khách hàng để thiết kế, thực hiện và tối ưu hóa các chiến lược chuyển đổi và ',
      priority: 21,
      status: 'Pending',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: 'Lý Nhật Tài',
      channel: 'Normal',
      requester_type: 'assets/images/user_3.png',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: 'Lưu Mạnh Hải',
      is_delete_creby: null,
    ),
    Ticket(
      list: [],
      files: [],
      id: 332,
      ticket_id: 3,
      title: 'Chỉnh sửa lỗi hệ thống',
      priority: 21,
      status: 'Solved',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: 'Trần Gia Hùng',
      channel: 'Low',
      requester_type: 'assets/images/user_5.png',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: 'Lý Chính Hảo',
      is_delete_creby: null,
    ),
    Ticket(
      list: [],
      files: [],
      id: 257,
      ticket_id: 3,
      title: 'Cập nhật dữ liệu thành công',
      priority: 21,
      status: 'New',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: 'Đào Minh Quân',
      channel: 'Low',
      requester_type: 'assets/images/user_4.png',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: 'Nguyễn Bá Hậu',
      is_delete_creby: null,
    ),
    Ticket(
      list: [],
      files: [],
      id: 2444,
      ticket_id: 3,
      title: 'Tin nhắn từ facebook',
      priority: 21,
      status: 'Solved',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: 'Trần Thanh Tú',
      channel: 'Normal',
      requester_type: 'assets/images/user_2.png',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: 'Trần Mạnh Khánh',
      is_delete_creby: null,
    )
  ];
  factory Ticket.fromJson(Map<String, dynamic> json) => _$TicketFromJson(json);
}
