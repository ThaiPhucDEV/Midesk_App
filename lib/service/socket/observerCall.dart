abstract class ObserverCall {
  void update(String data);
}

class SubjectCall {
  List<ObserverCall> listOb = [];

  void append(ObserverCall data) {
    listOb.add(data);
  }

  void remove(ObserverCall data) {
    listOb.remove(data);
  }

  void notify(String data) {
    for (var item in listOb) {
      item.update(data);
    }
  }
}
