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
  factory Ticket.fromJson(Map<String, dynamic> json) => _$TicketFromJson(json);
}
