import 'package:midesk/service/service_location.dart';

import '../lang/l10n/language_constant.dart';

class TranslateError {
  static String changeLanguageError(String input) {
    var context = locator<NavigationService>().navigatorKey.currentContext!;
    switch (input) {
      case "Data already exists!":
        return translation(context).duplicates;
      case "Page not found":
        return translation(context).pageNotFound;
      case "Many requester to server":
        return translation(context).manyRequest;
      case "Many requester to server":
        return translation(context).manyRequest;
      case "Data dont exists, please check again!!":
        return translation(context).textSearchFailNameContact;
      default:
        return input;
    }
  }
}
