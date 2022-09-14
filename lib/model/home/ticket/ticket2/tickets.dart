import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'tickets.dart';

class ListTicket {
  String? message;
  List<Tickets>? data;
  ListTicket({
    this.message,
    required this.data,
  });

  ListTicket copyWith({
    String? message,
    List<Tickets>? data,
  }) {
    return ListTicket(
      message: message ?? this.message,
      data: data ?? this.data,
    );
  }

  factory ListTicket.fromRawJson(Map<String, dynamic> map) {
    return ListTicket(
        message: map['message'],
        // data: map['data'] == null ? '' : (map['data']));
        data: (map['data'] as List<dynamic>)
            .map((e) => Tickets.fromRawJson(e))
            .toList());
  }

  Map<String, dynamic> toJson() {
    Map<String, dynamic> map = Map<String, dynamic>();
    map['message'] = this.message;
    map['data'] = this.data;
    return map;
  }

  @override
  String toString() => 'Tickets(message: $message, data: $data)';
}

class Tickets {
  int? id;
  String? ticketId;
  String? title;
  int? priority;
  String? status;
  int? assignAgent;
  int? assignTeam;
  // String? tag;
  // String? label;
  String? channel;
  int? datecreate;
  int? dateupdate;

  Tickets(
      {this.id,
      this.ticketId,
      this.title,
      this.priority,
      this.status,
      this.assignAgent,
      this.assignTeam,
      // this.tag,
      // this.label,
      this.channel,
      this.datecreate,
      this.dateupdate});

  Tickets.fromRawJson(Map<String, dynamic> json) {
    id = json['id'] as int?;
    ticketId = json['ticket_id'] as String?;
    title = json['title'] as String?;
    priority = json['priority'] as int?;
    status = json['status'] as String?;
    assignAgent = json['assign_agent'] as int?;
    assignTeam = json['assign_team'] as int?;
    // tag = json['tag'] as String?;
    // label = json['label'] as String?;
    channel = json['channel'] as String?;
    datecreate = json['datecreate'] as int?;
    dateupdate = json['dateupdate'] as int?;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['ticket_id'] = this.ticketId;
    data['title'] = this.title;
    data['priority'] = this.priority;
    data['status'] = this.status;
    data['assign_agent'] = this.assignAgent;
    data['assign_team'] = this.assignTeam;
    // data['tag'] = this.tag;
    // data['label'] = this.label;
    data['channel'] = this.channel;
    data['datecreate'] = this.datecreate;
    data['dateupdate'] = this.dateupdate;
    return data;
  }

  @override
  toString() => 'title:: $title , status:: $status';
}
