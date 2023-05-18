import 'package:midesk/network/app_exception.dart';

import '../bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import '../libs/api_provider/ticket_api.dart';

// bool checkAction = false;

class SeemoreRepository {
  TicketAPI api = TicketAPI();

  Future getLabels({int parent = 0}) async {
    try {
      var data = await api.getLables(idParent: parent);
      if (data['status'] == false) {
        return Future.error(data.toString());
      } else {
        return data['data']['data'];
      }
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  Future searchLabelsRepo(String value, int level, int parent) async {
    try {
      var data = await api.searchLablesAPI(value, level, parent);
      return data['data']['data'];
    } on AppException catch (e) {
      return Future.error(e.toString());
    }
  }

  Future searchTagRepo(String value) async {
    try {
      var data = await api.searchTagAPI(value);
      return data['data']['data'];
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  // Future getCategorys({int idParent = 0, TicketDetailState? state}) async {
  //   try {
  //     var data = await api.getCategorys(idParent: idParent);
  //     if (data['status'] == false) {
  //       // state?.checkAction = false;
  //       return Future.error(data.toString());
  //     } else {
  //       // state?.checkAction = true;
  //       return data['data']['data'];
  //     }
  //   } on AppException catch (e) {
  //     return Future.error(e.toString());
  //   }
  // }

  //delete label

  //update tag
  Future updateTagRepo({required int idTicket, required int idTag}) async {
    try {
      return await api.updateTags(idTag: idTag, idTicket: idTicket);
    } on AppException catch (e) {
      return Future.error(e);
    }
  }

  //delete tag
  Future deleteTagRepo({required int idTicket, required int idTag}) async {
    try {
      return await api.deleteTag(idTicket: idTicket, idTag: idTag);
    } on AppException catch (e) {
      return Future.error(e);
    }
  }
}
