import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/tickets_bloc.dart/cubit/tickets_cubit.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/libs/api_provider/ticket_api.dart';
import 'package:midesk/model/home/ticket/ticket2/ticket_model.dart';
import 'package:midesk/model/home/ticket/ticket2/tickets.dart';
import 'package:midesk/model/user/User.dart';
import 'package:midesk/respository/user_repository.dart';
import 'package:midesk/util/preference_utils.dart';

import '../network/rest_api.dart';

class TicketRepository {
  TicketAPI api = TicketAPI();
  DioHttpProvider _apiDioHttpProvider = DioHttpProvider();

  Future<ListTicket> fetchTickets(
      {required int limit, TicketsFilter? filter}) async {
    try {
      var result = await api.filterTicketAPI(filter!, limit);
      var data = ListTicket(data: []);
      //  = ListTicket.fromRawJson(result['data']);
      // return ListTicket(data: data.data);
      switch (filter) {
        case TicketsFilter.all:
          var result = await api.filterTicketAPI(filter, limit);
          data = ListTicket.fromRawJson(result['data']);
          break;
        case TicketsFilter.unassign:
          var result =
              await api.getRawFetchTicket(filter: filter, limit: limit);
          data = ListTicket.fromRawJson(result['data']);
          break;
        case TicketsFilter.pending:
          var result = await api.filterTicketAPI(filter, limit);
          data = ListTicket.fromRawJson(result['data']);
          break;
        case TicketsFilter.recentlySovled:
          var result = await api.filterTicketAPI(filter, limit);
          data = ListTicket.fromRawJson(result['data']);
          break;
        case TicketsFilter.yourUnsovled:
          var result = await api.filterTicketAPI(filter, limit);
          data = ListTicket.fromRawJson(result['data']);
          break;
        default:
          var result = await api.filterTicketAPI(filter, limit);
          data = ListTicket.fromRawJson(result['data']);
          break;
      }
      return ListTicket(data: data.data);

      /// var result = await api.getRawFetchTicket(limit: limit, filter: filter);
      // print('bodyyfetchTickets');
      // print(result.toString());
      //return data.copyWith(data: data.data);

    } catch (e) {
      Exception(e.toString());
    }
    return ListTicket.empty();
  }

  Future<Data> fetchTicketDetail(String id) async {
    try {
      var rs = await api.getTicketDetail(id);
      var data = TicketDetail.fromJson(rs).data!; //.data!;
      print('bodyyfetchTicketDetail');
      print(data.toString());
      return data;
    } on Exception catch (e) {
      return Future.error(e);
    }
  }
}
