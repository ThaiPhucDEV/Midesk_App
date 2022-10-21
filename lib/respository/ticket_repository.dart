import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/tickets_bloc.dart/cubit/tickets_cubit.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/libs/api_provider/ticket_api.dart';
import 'package:midesk/model/home/contacts/ticket_contact.dart';
import 'package:midesk/model/home/ticket/ticket2/ticket_model.dart';
import 'package:midesk/model/home/ticket/ticket2/tickets.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/utils/preference_utils.dart';

import '../network/rest_api.dart';

class TicketRepository {
  TicketAPI api = TicketAPI();
  DioHttpProvider _apiDioHttpProvider = DioHttpProvider();

  Future<ListTicket> fetchTickets(
      {required int limit, TicketsFilter? filter, required int id}) async {
    try {
      // var result = await api.filterTicketAPI(filter!, limit);
      ListTicket data;
      // return ListTicket(data: data.data);
      switch (filter) {
        case TicketsFilter.yourUnresolved:
          var result = await api.filterUnresolved(filter!, limit, id);
          data = ListTicket.fromRawJson(result['data']);
          break;
        case TicketsFilter.unresolvedDepartment:
          var result = await api.filterUnassignedTeam(filter!, limit, id);
          data = ListTicket.fromRawJson(result['data']);
          break;
        case TicketsFilter.unassigned:
          var result = await api.filterUnassigned(filter!, limit);
          data = ListTicket.fromRawJson(result['data']);
          break;
        case TicketsFilter.pending:
          var result = await api.filterPending(filter!, limit);
          data = ListTicket.fromRawJson(result['data']);
          break;
        case TicketsFilter.processed:
          var result = await api.filterProcessed(filter!, limit, id);
          data = ListTicket.fromRawJson(result['data']);
          break;
        // case TicketsFilter.expired:
        //   var result = await api.filterExpired(filter!, limit);
        //   data = ListTicket.fromRawJson(result['data']);
        //   break;
        case TicketsFilter.follow:
          var result = await api.filterFollow(filter!, limit, id);
          data = ListTicket.fromRawJson(result['data']);
          break;
        case TicketsFilter.created:
          var result = await api.filterCreated(filter!, limit, id);
          data = ListTicket.fromRawJson(result['data']);
          break;
        case TicketsFilter.closed:
          var result = await api.filterClosed(filter!, limit, id);
          data = ListTicket.fromRawJson(result['data']);
          break;
        case TicketsFilter.deleted:
          var result = await api.filterDeleted(filter!, limit);
          data = ListTicket.fromRawJson(result['data']);
          break;
        default:
          var result = await api.filterTicketAPI(filter!, limit);
          data = ListTicket.fromRawJson(result['data']);
          break;
      }
      return ListTicket(data: data.data);
    } catch (e) {
      Exception(e.toString());
    }
    return ListTicket.empty();
  }

  Future fetchTicketDetail(String id) async {
    try {
      var rs = await api.getTicketDetail(id);
      var data = TicketDetail.fromJson(rs).data; //.data!;
      print('bodyyfetchTicketDetail');
      print(data.toString());
      return data;
    } on Exception catch (e) {
      return Future.error(e);
    }
  }

  Future fetchTicketContacts({required int id}) async {
    var rs = await api.getListTicketsContacts(id: id);
    print('dâta rs');
    print(rs.toString());
    var data = TicketsContact.fromJson(rs);
    print('data contacs');
    print(data);
    return data;
  }
}
