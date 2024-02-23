import 'package:midesk/service/service_location.dart';

import '../lang/l10n/language_constant.dart';

class TranslateError {
  static String changeLanguageError(String input) {
    var context = locator<NavigationService>().navigatorKey.currentContext!;
    switch (input) {
      case "DataExists":
        return translation(context).existsData;
      case "TimeOutException":
        return translation(context).timeoutRequest;
      case "PageNotFoundException":
        return translation(context).titlePageNotFound;
      case "Page not found":
        return translation(context).pageNotFound;
      case "Page not found":
        return translation(context).pageNotFound;
      case "ManyRequestException":
        return translation(context).manyRequestException;
      case "Many requester to server":
        return translation(context).manyRequest;
      case "Data dont exists, please check again!!":
        return translation(context).textSearchFailNameContact;
      default:
        return input;
    }
  }
}
