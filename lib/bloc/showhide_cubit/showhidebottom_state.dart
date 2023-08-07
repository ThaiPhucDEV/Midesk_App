enum ShowHide { init, loading, loaded, fail }

class ShowHidebottomState {
  final ShowHide state;
  final bool isHide;
  ShowHidebottomState({this.state = ShowHide.init, this.isHide = true});
  ShowHidebottomState copyWith({ShowHide? showhide, bool? isHidden}) {
    return ShowHidebottomState(
        state: state ?? this.state, isHide: isHidden ?? this.isHide);
  }
}
