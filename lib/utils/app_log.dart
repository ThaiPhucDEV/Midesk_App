class AppLog {
  static const String _DEFAULT_TAG_PREFIX = "MideskFlutter";

  static const int VERBOSE = 2;

  static const int DEBUG = 3;

  static const int INFO = 4;

  static const int WARN = 5;

  static const int ERROR = 6;

  static const int FAILURE = 7;

  static int _currentLogLevel = VERBOSE;

  static setLogLevel(int priority) {
    int newPriority = priority;
    if (newPriority <= VERBOSE) {
      newPriority = VERBOSE;
    } else if (newPriority >= FAILURE) {
      newPriority = FAILURE;
    }
    _currentLogLevel = newPriority;
  }

  static int getLogLevel() {
    AppLog.i("Current Log Level is ${_getPriorityText(_currentLogLevel)}");
    return _currentLogLevel;
  }

  static _log(int priority, String tag, String message) {
    if (_currentLogLevel <= priority) {
      print("${_getPriorityText(priority)}$tag: $message");
    }
  }

  static String _getPriorityText(int priority) {
    switch (priority) {
      case INFO:
        return "INFOⓘ|";
      case DEBUG:
        return "DEBUG|";
      case ERROR:
        return "ERROR⚠️|️";
      case WARN:
        return "WARN⚠️|";
      case FAILURE:
        return "WTF¯\\_(ツ)_/¯|";
      case VERBOSE:
      default:
        return "";
    }
  }

  ///Print general logs
  static v(String message, {String tag = _DEFAULT_TAG_PREFIX}) {
    _log(VERBOSE, tag, message);
  }

  ///Print info logs
  static i(String message, {String tag = _DEFAULT_TAG_PREFIX}) {
    _log(INFO, tag, message);
  }

  ///Print debug logs
  static d(String message, {String tag = _DEFAULT_TAG_PREFIX}) {
    _log(DEBUG, tag, message);
  }

  ///Print warning logs
  static w(String message, {String tag = _DEFAULT_TAG_PREFIX}) {
    _log(WARN, tag, message);
  }

  ///Print error logs
  static e(String message, {String tag = _DEFAULT_TAG_PREFIX}) {
    _log(ERROR, tag, message);
  }

  ///Print failure logs
  static wtf(String message, {String tag = _DEFAULT_TAG_PREFIX}) {
    _log(FAILURE, tag, message);
  }
}

// =======================
/**
 * AppLog.setLogLevel(AppLog.WARN);
 * AppLog.v("-----------------------------");
 * AppLog.d("Debug Log Will not be Visible");
 * AppLog.i("Info Log Will not be Visible");
 * AppLog.w("Warn Log Will be Visible");
 * AppLog.e("Error Log Will be Visible");
 * AppLog.wtf("Failure Log Will be Visible");
 * AppLog.v("Verbose Log  Will not be Visible");
 * AppLog.v("-----------------------------");
 */