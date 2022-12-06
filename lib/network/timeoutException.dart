import 'package:midesk/network/app_exception.dart';

class TimeOutException extends AppException {
  TimeOutException({int errorCode = 0, String message = ''})
      : super(errorCode, message, 'Connection');
}
