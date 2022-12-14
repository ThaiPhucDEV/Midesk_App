import 'package:midesk/network/app_exception.dart';

import '../libs/api_provider/ticket_api.dart';

class SeemoreRepository {
  TicketAPI api = TicketAPI();

  Future getLabels() async {
    try {
      var data = await api.getLables();
      return data['data']['data'];
    } on AppException catch (e) {
      Future.error(e.toString());
    }
  }

  Future getCategorys() async {
    try {
      var data = await api.getCategorys();
      return data['data']['data'];
    } on AppException catch (e) {
      Future.error(e.toString());
    }
  }
}
