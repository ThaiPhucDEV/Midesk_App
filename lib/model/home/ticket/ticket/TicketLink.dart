//
// @embedded
// class TicketLink {
//   TicketLink({this.getListTicketLink = const []});
//   final List<GetListTicketLink> getListTicketLink;
//   const TicketLink.empty({this.getListTicketLink = const []});
//   factory TicketLink.fromJson(Map<String, dynamic> json) {
//     return TicketLink(
//         getListTicketLink: (json['get_list_ticket_link'] is List)
//             ? (json['get_list_ticket_link'] as List)
//                 .map((e) => GetListTicketLink.fromJson(e))
//                 .toList()
//             : []);
//   }
//
//   TicketLink copyWith({
//     List<GetListTicketLink>? getListTicketLink,
//   }) =>
//       TicketLink(
//         getListTicketLink: getListTicketLink ?? this.getListTicketLink,
//       );
// }
//
// @embedded
// class GetListTicketLink {
//   final int id;
//   final String ticketId;
//   final String title;
//   final String status;
//   final int assignAgent;
//   final int datecreate;
//   const GetListTicketLink.empty({
//     this.id = 0,
//     this.ticketId = '',
//     this.title = '',
//     this.status = '',
//     this.assignAgent = 0,
//     this.datecreate = 0,
//   });
//   GetListTicketLink({
//     this.id = 0,
//     this.ticketId = '',
//     this.title = '',
//     this.status = '',
//     this.assignAgent = 0,
//     this.datecreate = 0,
//   });
//
//   factory GetListTicketLink.fromJson(dynamic json) {
//     return GetListTicketLink(
//         id: json['id'],
//         ticketId: json['ticket_id'],
//         title: json['title'],
//         status: json['status'],
//         assignAgent: json['assign_agent'],
//         datecreate: json['datecreate']);
//   }
//
//   GetListTicketLink copyWith({
//     int? id,
//     String? ticketId,
//     String? title,
//     String? status,
//     int? assignAgent,
//     int? datecreate,
//   }) =>
//       GetListTicketLink(
//         id: id ?? this.id,
//         ticketId: ticketId ?? this.ticketId,
//         title: title ?? this.title,
//         status: status ?? this.status,
//         assignAgent: assignAgent ?? this.assignAgent,
//         datecreate: datecreate ?? this.datecreate,
//       );
// }
