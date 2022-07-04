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

  Ticket.empty();
  // var data = [
  //   Ticket(
  //     id: 2,
  //     ticket_id: 3,
  //     title: 'title',
  //     priority: 21,
  //     status: 'status',
  //     category: 21,
  //     assign_agent: 21,
  //     assign_team: 21,
  //     requester: 21,
  //     groupid: 21,
  //     createby: '21',
  //     channel: 'channel',
  //     requester_type: 'requester_type',
  //     datecreate: 21,
  //     is_delete: 21,
  //     is_delete_date: DateTime.now(),
  //     is_delete_creby: DateTime.now(),
  //     getTicketsDetail: [],
  //   ),
  //   Ticket(
  //     id: 2,
  //     ticket_id: 3,
  //     title: 'title',
  //     priority: 21,
  //     status: 'status',
  //     category: 21,
  //     assign_agent: 21,
  //     assign_team: 21,
  //     requester: 21,
  //     groupid: 21,
  //     createby: '21',
  //     channel: 'channel',
  //     requester_type: 'requester_type',
  //     datecreate: 21,
  //     is_delete: 21,
  //     is_delete_date: DateTime.now(),
  //     is_delete_creby: DateTime.now(),
  //     getTicketsDetail: [],
  //   ),
  //   Ticket(
  //     id: 2,
  //     ticket_id: 3,
  //     title: 'title',
  //     priority: 21,
  //     status: 'status',
  //     category: 21,
  //     assign_agent: 21,
  //     assign_team: 21,
  //     requester: 21,
  //     groupid: 21,
  //     createby: '21',
  //     channel: 'channel',
  //     requester_type: 'requester_type',
  //     datecreate: 21,
  //     is_delete: 21,
  //     is_delete_date: DateTime.now(),
  //     is_delete_creby: DateTime.now(),
  //     getTicketsDetail: [],
  //   ),
  //   Ticket(
  //     id: 2,
  //     ticket_id: 3,
  //     title: 'title',
  //     priority: 21,
  //     status: 'status',
  //     category: 21,
  //     assign_agent: 21,
  //     assign_team: 21,
  //     requester: 21,
  //     groupid: 21,
  //     createby: '21',
  //     channel: 'channel',
  //     requester_type: 'requester_type',
  //     datecreate: 21,
  //     is_delete: 21,
  //     is_delete_date: DateTime.now(),
  //     is_delete_creby: DateTime.now(),
  //     getTicketsDetail: [],
  //   ),
  //   Ticket(
  //     id: 2,
  //     ticket_id: 3,
  //     title: 'title',
  //     priority: 21,
  //     status: 'status',
  //     category: 21,
  //     assign_agent: 21,
  //     assign_team: 21,
  //     requester: 21,
  //     groupid: 21,
  //     createby: '21',
  //     channel: 'channel',
  //     requester_type: 'requester_type',
  //     datecreate: 21,
  //     is_delete: 21,
  //     is_delete_date: DateTime.now(),
  //     is_delete_creby: DateTime.now(),
  //     getTicketsDetail: [],
  //   ),
  //   Ticket(
  //     id: 2,
  //     ticket_id: 3,
  //     title: 'title',
  //     priority: 21,
  //     status: 'status',
  //     category: 21,
  //     assign_agent: 21,
  //     assign_team: 21,
  //     requester: 21,
  //     groupid: 21,
  //     createby: '21',
  //     channel: 'channel',
  //     requester_type: 'requester_type',
  //     datecreate: 21,
  //     is_delete: 21,
  //     is_delete_date: DateTime.now(),
  //     is_delete_creby: DateTime.now(),
  //     getTicketsDetail: [],
  //   ),
  //   Ticket(
  //     id: 2,
  //     ticket_id: 3,
  //     title: 'title',
  //     priority: 21,
  //     status: 'status',
  //     category: 21,
  //     assign_agent: 21,
  //     assign_team: 21,
  //     requester: 21,
  //     groupid: 21,
  //     createby: '21',
  //     channel: 'channel',
  //     requester_type: 'requester_type',
  //     datecreate: 21,
  //     is_delete: 21,
  //     is_delete_date: DateTime.now(),
  //     is_delete_creby: DateTime.now(),
  //     getTicketsDetail: [],
  //   ),
  //   Ticket(
  //     id: 2,
  //     ticket_id: 3,
  //     title: 'title',
  //     priority: 21,
  //     status: 'status',
  //     category: 21,
  //     assign_agent: 21,
  //     assign_team: 21,
  //     requester: 21,
  //     groupid: 21,
  //     createby: '21',
  //     channel: 'channel',
  //     requester_type: 'requester_type',
  //     datecreate: 21,
  //     is_delete: 21,
  //     is_delete_date: DateTime.now(),
  //     is_delete_creby: DateTime.now(),
  //     getTicketsDetail: [],
  //   )
  // ];

  factory Ticket.fromJson(Map<String, dynamic> json) => _$TicketFromJson(json);
}
