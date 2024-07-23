//Đối tượng nhận thông báo khi trạng thái của subject thay đổi.
abstract class ObserverCalls {
  void update(String data);
}

//Subject: Đối tượng mà các observers đăng ký để nhận thông báo
class SubjectCall {
  List<ObserverCalls> listOb = [];

  void append(ObserverCalls data) {
    listOb.add(data);
  }

  void remove(ObserverCalls data) {
    listOb.remove(data);
  }

  void notify(String data) {
    for (var item in listOb) {
      item.update(data);
    }
  }
}
