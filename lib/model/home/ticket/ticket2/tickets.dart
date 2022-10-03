import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'tickets.dart';

class ListTicket {
  List<Tickets>? data;
  ListTicket({
    required this.data,
  });

  ListTicket copyWith({
    String? message,
    List<Tickets>? data,
  }) {
    return ListTicket(
      data: data ?? this.data,
    );
  }

// factory
  ListTicket.fromRawJson(Map<String, dynamic> map) {
    //case1
    map['data'] != null
        ? data =
            (map['data'] as List).map((e) => Tickets.fromRawJson(e)).toList()
        : null;
//case 2 : unlock factory (have return result)
    // return ListTicket(
    //     data: (map['data'] as List<dynamic>)
    //         .map((e) => Tickets.fromRawJson(e))
    //         .toList());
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
  int? id;
  String? type;
  String? ticketId;
  String? title;
  int? priority;
  String? status;
  int? assignAgent;
  int? assignTeam;
  String? channel;
  int? datecreate;
  int? dateupdate;
  List<GetTicketsComment>? getTicketsComment;
  GetTicketContact? getTicketContact;
  Tickets(
      {this.id,
      this.type,
      this.ticketId,
      this.title,
      this.priority,
      this.status,
      this.assignAgent,
      this.assignTeam,
      this.channel,
      this.datecreate,
      this.dateupdate,
      this.getTicketsComment,
      this.getTicketContact});

  Tickets.fromRawJson(Map<String, dynamic> json) {
    id = json['id'];
    ticketId = json['ticket_id'];
    type = json['type'];
    title = json['title'] ?? "";
    priority = json['priority'] ?? "";
    status = json['status'];
    assignAgent = json['assign_agent'];
    assignTeam = json['assign_team'];
    channel = json['channel'];
    datecreate = json['datecreate'];
    dateupdate = json['dateupdate'];
    if (json['get_tickets_comment'] != null) {
      getTicketsComment = <GetTicketsComment>[];
      (json['get_tickets_comment'] as List).map((v) {
        getTicketsComment!.add(GetTicketsComment.fromJson(v));
      }).toList();
    }
    getTicketContact = json['get_ticket_contact'] != null
        ? GetTicketContact.fromJson(json['get_ticket_contact'])
        : null;

    Map<String, dynamic> toJson() {
      final Map<String, dynamic> data = new Map<String, dynamic>();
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
      if (this.getTicketsComment != null) {
        data['get_tickets_comment'] =
            this.getTicketsComment!.map((v) => v.toJson()).toList();
      }
      if (this.getTicketContact != null) {
        data['get_ticket_contact'] = this.getTicketContact!.toJson();
      }

      return data;
    }
  }

  @override
  String toString() {
    return 'Tickets(id: $id, ticketId: $ticketId, title: $title, priority: $priority, status: $status, assignAgent: $assignAgent, assignTeam: $assignTeam, channel: $channel, datecreate: $datecreate, dateupdate: $dateupdate, getTicketsComment: $getTicketsComment, getTicketContact: $getTicketContact)';
  }
}

class GetTicketsComment {
  int? id;
  int? ticketId;
  String? title;
  String? content;
  String? contentSystem;
  String? type;
  String? fileSize;
  String? fileExtension;
  String? fileName;
  String? fileOriginal;
  String? fileMultiple;
  int? datecreate;
  String? createby;

  GetTicketsComment(
      {this.id,
      this.ticketId,
      this.title,
      this.content,
      this.contentSystem,
      this.type,
      this.fileSize,
      this.fileExtension,
      this.fileName,
      this.fileOriginal,
      this.fileMultiple,
      this.datecreate,
      this.createby});

  GetTicketsComment.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    ticketId = json['ticket_id'];
    title = json['title'];
    content = json['content'];
    contentSystem = json['content_system'];
    type = json['type'];
    fileSize = json['file_size'];
    fileExtension = json['file_extension'];
    fileName = json['file_name'];
    fileOriginal = json['file_original'];
    fileMultiple = json['file_multiple'];
    datecreate = json['datecreate'];
    createby = json['createby'];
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
  int? id;
  String? contactId;
  int? groupid;
  String? firstname;
  String? lastname;
  String? fullname;
  String? phone;
  String? email;

  GetTicketContact(
      {this.id,
      this.contactId,
      this.groupid,
      this.firstname,
      this.lastname,
      this.fullname,
      this.phone,
      this.email});

  GetTicketContact.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    contactId = json['contact_id'];
    groupid = json['groupid'];
    firstname = json['firstname'];
    lastname = json['lastname'];
    fullname = json['fullname'];
    phone = json['phone'];
    email = json['email'];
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
