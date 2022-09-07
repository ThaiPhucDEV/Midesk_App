import 'package:json_annotation/json_annotation.dart';

import 'ticket.dart';
import 'ticket2/tickets.dart';

part 'list_ticket_model.g.dart';

@JsonSerializable()
class ListTickets {
  String? message;
  List<Tickets>? data;
  ListTickets({required this.message, required this.data});

  Map<String, dynamic> toJson() => _$ListTicketToJson(this);

  factory ListTickets.fromJson(Map<String, dynamic> json) =>
      _$ListTicketFromJson(json);
  @override
  toString() => 'namee  $data';
}
