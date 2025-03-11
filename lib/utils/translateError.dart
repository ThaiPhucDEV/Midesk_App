import 'package:midesk/service/service_singleton.dart';

import '../lang/l10n/language_constant.dart';

class TranslateError {
  static String changeLanguageError(String input) {
    var context = locator<NavigationService>().navigatorKey.currentContext!;
    switch (input) {
      case "DisconnectZalo":
        return 'Not found token page';
      case "Reconnect OA":
        return 'Please reconnect OA';
      case "ExistMess":
        return translation(context).existMessPin;
      case "ExpiredTokenPage":
        return translation(context).alertExpiredPage; //The page has expired, please check again
      case "DataExists":
        return translation(context).existsData;
      case "offlineNetwork":
        return translation(context).offlineNetwork;
      case "NoInternet":
        return translation(context).noNetwork;
      case "noInternet":
        return translation(context).noNetwork;
      // case "UnauthorisedExceptionChanePassWord":
      //   return translation(context).alertUpdatePassFailLikeTheOld;
      case "PageNotFoundChangePassWord":
        return translation(context).alertUpdatePassFailLikeTheOld;
      case "TimeOutException":
        return translation(context).timeoutRequest;
      case "PageNotFoundException":
        return translation(context).titlePageNotFound;
      case "Page not found":
        return translation(context).pageNotFound;
      case "WrongOldPass":
        return translation(context).wrongOldPassword;
      case "ManyRequestException":
        return translation(context).manyRequestException;
      case "Many requester to server":
        return translation(context).manyRequest;
      case "BadRequestException":
        return translation(context).badRequest;
      case "Data dont exists, please check again!!":
        return translation(context).textSearchFailNameContact;
      case "Contact don't exists":
        return translation(context).contactDontExists;
      case "NoPermission":
        return translation(context).noPermission;
      case "Create Failed":
        return translation(context).alertCreateTicketFail;
      default:
        return input;
    }
  }
}
