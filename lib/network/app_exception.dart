class AppException implements Exception {
  final message;
  final errorCode;
  final prefix;

  AppException([this.errorCode, this.message, this.prefix]);

  String toString() {
    return "$errorCode  $prefix   $message";
  }
}

class FetchDataException extends AppException {
  FetchDataException({int? errorCode, String? message})
      : super(errorCode, message, "Error During Communication: ");
}

class BadRequestException extends AppException {
  BadRequestException({int? errorCode, String? message})
      : super(errorCode, message, "Invalid Request: ");
}

class UnauthorisedException extends AppException {
  UnauthorisedException({int? errorCode, message})
      : super(errorCode, message, "Unauthorised: ");
}

class PageNotFoundException extends AppException {
  PageNotFoundException({int? errorCode, String? message})
      : super(errorCode ?? 404, message ?? "Page not found", "");
}

class NoPermissionException extends AppException {
  NoPermissionException({int? errorCode, String? message})
      : super(errorCode ?? 403, message ?? "You dont have pemission",
            "No permission");
}

class InvalidInputException extends AppException {
  InvalidInputException({int? errorCode, String? message})
      : super(errorCode, message, "Invalid Input: ");
}

class SyntaxRequestException extends AppException {
  SyntaxRequestException({int? errorCode, String? message})
      : super(errorCode, message, "Exists data : ");
}

class ManyRequestException extends AppException {
  ManyRequestException({int? errorCode, String? message})
      : super(errorCode ?? 429, message, "Too Many Request: ");
}

class TimeOutException extends AppException {
  TimeOutException({int errorCode = 0, String message = ''})
      : super(errorCode, message, 'Connection');
}

class ExistsException extends AppException {
  ExistsException({int errorCode = 409, String message = ''})
      : super(errorCode, message, 'Duplicate data');
}

class ErrorServer extends AppException {
  ErrorServer({int errorCode = 500, String message = ''})
      : super(errorCode, message, 'Duplicate data');
}
class ErrorServer2 extends AppException {
  ErrorServer2({int errorCode = 406, String message = ''})
      : super(errorCode, message, 'Duplicate data');
}

