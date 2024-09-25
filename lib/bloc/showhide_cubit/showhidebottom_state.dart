import 'package:equatable/equatable.dart';

enum ShowHide { init, loading, loaded, fail }

class ShowHidebottomState extends Equatable {
  final ShowHide state;
  final bool isHide;
  final String mess;
  // final currentIndex;
  const ShowHidebottomState({this.state = ShowHide.init, this.isHide = true, this.mess = ''});
  ShowHidebottomState copyWith({ShowHide? showhide, bool? isHidden, String? mess}) {
    return ShowHidebottomState(state: state, isHide: isHidden ?? isHide, mess: this.mess);
  }

  @override
  // TODO: implement props
  List<Object?> get props => [state, isHide, mess];
}
