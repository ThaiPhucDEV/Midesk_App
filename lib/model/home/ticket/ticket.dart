import 'package:json_annotation/json_annotation.dart';
import 'detail_ticket.dart';

part 'ticket.g.dart';

@JsonSerializable()
class Ticket {
  int? id;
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
  DateTime? is_delete_date;
  DateTime? is_delete_creby;

  List<GetTicketDetail>? getTicketsDetail;

  Ticket(
      {required this.id,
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
      required this.getTicketsDetail});

  Map<String, dynamic> toJson() => _$TicketToJson(this);
  static List<Ticket> fakeData = [
    Ticket(
      id: 2224,
      ticket_id: 3,
      title: 'Thông báo từ Vexere',
      priority: 211,
      status: 'Open',
      category: 212,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: '21',
      channel: 'channel',
      requester_type: 'requester_type',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: null,
      is_delete_creby: null,
      getTicketsDetail: null,
    ),
    Ticket(
      id: 1122,
      ticket_id: 3,
      title: 'Tôi cần tư vấn ',
      priority: 21,
      status: 'Done',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: '21',
      channel: 'channel',
      requester_type: 'requester_type',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: null,
      is_delete_creby: null,
      getTicketsDetail: null,
    ),
    Ticket(
      id: 4421,
      ticket_id: 3,
      title: 'Đã trả lời vấn đáp của Khách',
      priority: 21,
      status: 'Done',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: '21',
      channel: 'channel',
      requester_type: 'requester_type',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: null,
      is_delete_creby: null,
      getTicketsDetail: null,
    ),
    Ticket(
      id: 2245,
      ticket_id: 3,
      title: 'Thông báo từ Zalo ',
      priority: 21,
      status: 'Wait',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: '21',
      channel: 'channel',
      requester_type: 'requester_type',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: null,
      is_delete_creby: null,
      getTicketsDetail: null,
    ),
    Ticket(
      id: 332,
      ticket_id: 3,
      title: 'Chỉnh sửa lỗi hệ thống',
      priority: 21,
      status: 'Done',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: '21',
      channel: 'channel',
      requester_type: 'requester_type',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: null,
      is_delete_creby: null,
      getTicketsDetail: null,
    ),
    Ticket(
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
      createby: '21',
      channel: 'channel',
      requester_type: 'requester_type',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: null,
      is_delete_creby: null,
      getTicketsDetail: null,
    ),
    Ticket(
      id: 2444,
      ticket_id: 3,
      title: 'Tin nhắn từ facebook',
      priority: 21,
      status: 'Done',
      category: 21,
      assign_agent: 21,
      assign_team: 21,
      requester: 21,
      groupid: 21,
      createby: '21',
      channel: 'channel',
      requester_type: 'requester_type',
      datecreate: 21,
      is_delete: 21,
      is_delete_date: null,
      is_delete_creby: null,
      getTicketsDetail: null,
    )
  ];
  factory Ticket.fromJson(Map<String, dynamic> json) => _$TicketFromJson(json);
}
