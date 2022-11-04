import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'tickets.dart';

class ListTicket {
  final List<Tickets> data;
  ListTicket({
    required this.data,
  });

  const ListTicket.empty({this.data = const []});

  ListTicket copyWith({
    String? message,
    List<Tickets>? data,
  }) {
    return ListTicket(
      data: data ?? this.data,
    );
  }

// factorytic
  factory ListTicket.fromRawJson(Map<String, dynamic> map) {
    return ListTicket(
        data: map['data'] != null
            ? (map['data'] as List).map((e) => Tickets.fromRawJson(e)).toList()
            : []);
  }

  Map<String, dynamic> toJson() {
    Map<String, dynamic> map = Map<String, dynamic>();
    map['data'] = this.data;
    return map;
  }

  @override
  String toString() => 'ListTicket(data: $data)';
}

class Tickets {
  int id;
  String type;
  var ticketId;
  String title;
  int priority;
  String status;
  int assignAgent;
  int assignTeam;
  String channel;
  int datecreate;
  int dateupdate;
  GetTicketsAssign? getTicketsAssign;
  GetTicketsComment? getTicketsComment;
  GetTicketContact getTicketContact;
  Tickets(
      {required this.id,
      required this.type,
      required this.ticketId,
      required this.title,
      required this.priority,
      required this.status,
      required this.assignAgent,
      required this.assignTeam,
      required this.channel,
      required this.datecreate,
      required this.dateupdate,
      required this.getTicketsAssign,
      required this.getTicketsComment,
      required this.getTicketContact});

  factory Tickets.fromRawJson(Map<String, dynamic> json) {
    return Tickets(
        id: json['id'] ?? 0,
        ticketId: json['ticket_id'] ?? "",
        type: json['type'] ?? "",
        title: json['title'] ?? "",
        priority: json['priority'] ?? -1,
        status: json['status'] ?? "",
        assignAgent: json['assign_agent'] ?? 0,
        assignTeam: json['assign_team'] ?? 0,
        channel: json['channel'] ?? "",
        datecreate: json['datecreate'] ?? 0,
        dateupdate: json['dateupdate'] ?? 0,
        getTicketsAssign: (json['get_ticket_assign'] != null)
            ? GetTicketsAssign.fromJson(json['get_ticket_assign'])
            : GetTicketsAssign.emprty(),
        getTicketsComment: (json['get_tickets_comment']) != null
            ? GetTicketsComment.fromJson(json['get_tickets_comment'])
            : GetTicketsComment.emprty(),
        getTicketContact: (json['get_ticket_contact']) != null
            ? GetTicketContact.fromJson(json['get_ticket_contact'])
            : GetTicketContact.emprty());
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = this.id;
    data['type'] = this.type;
    data['ticket_id'] = this.ticketId;
    data['title'] = this.title;
    data['priority'] = this.priority;
    data['status'] = this.status;
    data['assign_agent'] = this.assignAgent;
    data['assign_team'] = this.assignTeam;
    data['channel'] = this.channel;
    data['datecreate'] = this.datecreate;
    data['dateupdate'] = this.dateupdate;

    if (this.getTicketContact != null) {
      data['get_ticket_contact'] = this.getTicketContact.toJson();
    }

    return data;
  }

  @override
  String toString() {
    return 'Tickets(id: $id, ticketId: $ticketId, title: $title, priority: $priority, status: $status, assignAgent: $assignAgent, assignTeam: $assignTeam, channel: $channel, datecreate: $datecreate, dateupdate: $dateupdate, getTicketsComment: $getTicketsComment, getTicketContact: $getTicketContact)';
  }
}

class GetTicketsAssign {
  final int id;
  final String fullname;
  GetTicketsAssign({
    required this.id,
    required this.fullname,
  });
  const GetTicketsAssign.emprty({this.id = 0, this.fullname = ""});
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = this.id;
    data['fullname'] = this.fullname;
    return data;
  }

  factory GetTicketsAssign.fromJson(Map<String, dynamic> json) {
    return GetTicketsAssign(
        id: json['id'] ?? 0, fullname: json['fullname'] ?? "");
  }
}

class GetTicketsComment {
  final int id;
  final int ticketId;
  final String title;
  final String content;
  final String contentSystem;
  final String type;
  final String fileSize;
  final String fileExtension;
  final String fileName;
  final String fileOriginal;
  final String fileMultiple;
  final int datecreate;
  final String createby;

  GetTicketsComment(
      {required this.id,
      required this.ticketId,
      required this.title,
      required this.content,
      required this.contentSystem,
      required this.type,
      required this.fileSize,
      required this.fileExtension,
      required this.fileName,
      required this.fileOriginal,
      required this.fileMultiple,
      required this.datecreate,
      required this.createby});
  const GetTicketsComment.emprty(
      {this.id = -1,
      this.ticketId = -1,
      this.title = "",
      this.content = "",
      this.contentSystem = "",
      this.type = "",
      this.fileSize = "",
      this.fileExtension = "",
      this.fileName = "",
      this.fileOriginal = "",
      this.fileMultiple = "",
      this.datecreate = -1,
      this.createby = ""});
  factory GetTicketsComment.fromJson(Map<String, dynamic> json) {
    return GetTicketsComment(
        id: json['id'] ?? 0,
        ticketId: json['ticket_id'] ?? 0,
        title: json['title'] ?? "",
        content: json['content'] ?? "",
        contentSystem: json['content_system'] ?? "",
        type: json['type'] ?? "",
        fileSize: json['file_size'] ?? "",
        fileExtension: json['file_extension'] ?? "",
        fileName: json['file_name'] ?? "",
        fileOriginal: json['file_original'] ?? "",
        fileMultiple: json['file_multiple'] ?? "",
        datecreate: json['datecreate'] ?? 0,
        createby: json['createby'] ?? "");
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['ticket_id'] = this.ticketId;
    data['title'] = this.title;
    data['content'] = this.content;
    data['content_system'] = this.contentSystem;
    data['type'] = this.type;
    data['file_size'] = this.fileSize;
    data['file_extension'] = this.fileExtension;
    data['file_name'] = this.fileName;
    data['file_original'] = this.fileOriginal;
    data['file_multiple'] = this.fileMultiple;
    data['datecreate'] = this.datecreate;
    data['createby'] = this.createby;
    return data;
  }

  @override
  String toString() {
    return 'GetTicketsComment(id: $id, ticketId: $ticketId, title: $title, content: $content, contentSystem: $contentSystem, type: $type, fileSize: $fileSize, fileExtension: $fileExtension, fileName: $fileName, fileOriginal: $fileOriginal, fileMultiple: $fileMultiple, datecreate: $datecreate, createby: $createby)';
  }
}

class GetTicketContact {
  final int id;
  final String contactId;
  final int groupid;
  final String firstname;
  final String lastname;
  final String fullname;
  final String phone;
  final String email;

  GetTicketContact(
      {required this.id,
      required this.contactId,
      required this.groupid,
      required this.firstname,
      required this.lastname,
      required this.fullname,
      required this.phone,
      required this.email});
  const GetTicketContact.emprty(
      {this.id = -1,
      this.contactId = "",
      this.groupid = 1,
      this.firstname = "",
      this.lastname = "",
      this.fullname = "Unknow",
      this.phone = "",
      this.email = ""});
  factory GetTicketContact.fromJson(Map<String, dynamic> json) {
    return GetTicketContact(
        id: json['id'] ?? 0,
        contactId: json['contact_id'] ?? "",
        groupid: json['groupid'] ?? 0,
        firstname: json['firstname'] ?? "",
        lastname: json['lastname'] ?? "",
        fullname: json['fullname'] ?? "",
        phone: json['phone'] ?? "",
        email: json['email'] ?? "");
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['contact_id'] = this.contactId;
    data['groupid'] = this.groupid;
    data['firstname'] = this.firstname;
    data['lastname'] = this.lastname;
    data['fullname'] = this.fullname;
    data['phone'] = this.phone;
    data['email'] = this.email;
    return data;
  }
}
