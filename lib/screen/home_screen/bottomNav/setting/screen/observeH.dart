abstract class Observer {
  void update(String state);
}

/////////////////

class Subject {
  List<Observer> _observers = [];
  String _state = "Initial State";

  String get state => _state;

  void addObserver(Observer observer) {
    _observers.add(observer);
  }

  void removeObserver(Observer observer) {
    _observers.remove(observer);
  }

  void notifyObservers() {
    for (Observer observer in _observers) {
      observer.update(_state);
    }
  }

  void changeState(String newState) {
    _state = newState;
    notifyObservers();
  }
}

class StateObserverH implements Observer {
  @override
  void update(String state) {
    print("Received state: $state");
  }
  //
  // @override
  // void update(String state) {
  //   print("Received state: $state");
  // }
}
