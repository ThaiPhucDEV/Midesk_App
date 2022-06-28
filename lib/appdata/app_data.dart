import 'package:get_it/get_it.dart';

class StartScreen {
  bool? isValue;
  final locator = GetIt.I;
  initLocator() {
    bool? isValue = true;
    locator.registerSingleton<StartScreen>(StartScreen());
  }
}
