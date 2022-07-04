import 'package:json_annotation/json_annotation.dart';
part 'detail_ticket.g.dart';

@JsonSerializable()
class GetTicketDetail {

  num id;
  String? title;
  String? content;
  String? contentSystem;
  num ticket_Id;
  String? status;
  String? type;
  num private;
  String? fileName;

  GetTicketDetail(
      {required this.id,
      required this.title,
      required this.content,
      required this.contentSystem,
      required this.ticket_Id,
      required this.status,
      required this.type,
      required this.private,
      required this.fileName});
  Map<String, dynamic> toJson() => _$GetTicketDetailToJson(this);

  factory GetTicketDetail.fromJson(Map<String, dynamic> json) =>
      _$GetTicketDetailFromJson(json);

  @override
  String toString() =>
      'GetTicketDetail(id: $id, title: $title, content: $content)';
}
