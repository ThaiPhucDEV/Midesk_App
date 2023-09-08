abstract class AudioState {}

class InitState extends AudioState {}

class NewPositionState extends AudioState {
  final Duration newPosition;
  final int togglePlay;

  NewPositionState(this.newPosition, this.togglePlay);
}

class CompleteAudioState extends AudioState {}

class CallTypeState extends AudioState {
  String selfExt;

  CallTypeState(this.selfExt);
}

class GetStringAudioState extends AudioState {
  String audio;

  GetStringAudioState(this.audio);
}
