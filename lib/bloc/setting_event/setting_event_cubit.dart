import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'setting_event_state.dart';

class SettingEventCubit extends Cubit<SettingEventState> {
  SettingEventCubit() : super(SettingEventInitial());
}
