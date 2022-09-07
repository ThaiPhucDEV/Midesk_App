// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_ticket_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ListTickets _$ListTicketFromJson(Map<String, dynamic> json) => ListTickets(
      message: json['message'] as String?,
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => Tickets.fromRawJson(e))
          .toList(),
    );

Map<String, dynamic> _$ListTicketToJson(ListTickets instance) =>
    <String, dynamic>{
      'message': instance.message,
      'data': instance.data,
    };
