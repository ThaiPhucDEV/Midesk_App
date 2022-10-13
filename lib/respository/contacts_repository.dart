import 'package:midesk/libs/api_provider/contacts_api.dart';
import 'package:midesk/network/rest_api.dart';

import '../model/home/contact/contacts.dart';

class CustomersRepo {
  ContactAPI api = ContactAPI();
  DioHttpProvider _apiDioHttpProvider = DioHttpProvider();

  Future<Contacts> fetchContacts() async {
    try {
      var rs = await api.getRawFetchcontacts();
      var data = Contacts.fromJson(rs['data']); //.data!;
      print('data get from api Contacts');
      print(data.toString());
      return Contacts(data: data.data);
    } on Exception catch (e) {
      return Future.error(e);
    }
  }
}
