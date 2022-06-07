import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SeemoreScreen extends StatefulWidget {
  const SeemoreScreen({Key? key}) : super(key: key);

  @override
  State<SeemoreScreen> createState() => _SeemoreScreenState();
}

class _SeemoreScreenState extends State<SeemoreScreen> {
  Object? selectedRadioTitle;
  TextEditingController txtControler = TextEditingController();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    selectedRadioTitle = 0;
  }

  setSelectedRadioTitle(Object val) {
    setState(() {
      selectedRadioTitle = val;
      Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
          child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
                padding: EdgeInsets.only(left: 10.0, top: 10.0, bottom: 10.0),
                child: Text(
                  'Seemore',
                  style: TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold),
                )),
            Divider(
              thickness: 1,
            ),
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildItemRow(
                      txt: 'Subject',
                      txt2: Text('-'),
                      onTap: _customizeTextFieldAlertDialog('Subject')),
                  _buildItemRow(
                      txt: 'Status',
                      txt2: Text('Open'),
                      onTap: _customizeBottomSheet),
                  _buildItemRow(
                      txt: 'Người yêu cầu', txt2: Text(''), onTap: () {}),
                  _buildItemRow(
                      txt: 'Assignee',
                      txt2: Text('Chưa phân công'),
                      onTap: () {}),
                  Divider(
                    thickness: 1,
                  ),
                  _buildItemRow(
                      txt: 'Mẫu',
                      txt2: Text('-'),
                      onTap: _customizeTextFieldAlertDialog('Mẫu')),
                  _buildItemRow(
                      txt: 'Type',
                      txt2: Text('-'),
                      onTap: _customizeBottomSheet()),
                  _buildItemRow(
                      txt: 'Priority',
                      txt2: Text('-'),
                      onTap: _customizeBottomSheet()),
                  _buildItemRow(
                      txt: 'Thẻ đánh dấu',
                      txt2: Text('Không có'),
                      onTap: () {}),
                  _buildItemRow(
                      txt: 'Ngày gọi',
                      txt2: Text('-'),
                      onTap: _customizeTextFieldAlertDialog('Ngày gọi')),
                  _buildItemRow(
                      txt: 'Số nhận',
                      txt2: Text('-'),
                      onTap: _customizeTextFieldAlertDialog('Số nhận')),
                  _buildItemRow(
                      txt: 'Ghi âm',
                      txt2: Text('-'),
                      onTap: _customizeTextFieldAlertDialog('Ghi âm')),
                  _buildItemRow(
                      txt: 'Độ dài',
                      txt2: Text('-'),
                      onTap: _customizeTextFieldAlertDialog('Độ dài')),
                  _buildItemRow(
                      txt: 'Thời gian trả lời',
                      txt2: Text('-'),
                      onTap:
                          _customizeTextFieldAlertDialog('Thời gian trả lời')),
                  _buildItemRow(
                      txt: 'Loại cuộc gọi',
                      txt2: Text('-'),
                      onTap: _customizeTextFieldAlertDialog('Loại cuộc gọi')),
                  _buildItemRow(
                      txt: 'Số gọi',
                      txt2: Text('-'),
                      onTap: _customizeTextFieldAlertDialog('Số gọi')),
                  _buildItemRow(
                      txt: 'Id cuộc gọi',
                      txt2: Text('-'),
                      onTap: _customizeTextFieldAlertDialog('Id cuộc gọi')),
                  _buildItemRow(
                      txt: 'Thời gian chờ',
                      txt2: Text('-'),
                      onTap: _customizeTextFieldAlertDialog('Thời gian chờ')),
                ],
              ),
            )
          ],
        ),
      )),
    );
  }

  _customizeBottomSheet() {
    return showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: 250.0,
          color: Colors.grey[300],
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  Text(
                    'Status',
                    style: TextStyle(fontSize: 24.0),
                  ),
                  RadioListTile(
                    value: 1,
                    title: Text(
                      'Mới',
                    ),
                    groupValue: selectedRadioTitle,
                    onChanged: (vall) {
                      setSelectedRadioTitle(vall!);
                    },
                  ),
                  RadioListTile(
                      value: 2,
                      title: Text(
                        'Mở',
                      ),
                      groupValue: selectedRadioTitle,
                      onChanged: (vall) {
                        setSelectedRadioTitle(vall!);
                      }),
                  RadioListTile(
                      value: 3,
                      title: Text(
                        'Chờ',
                      ),
                      groupValue: selectedRadioTitle,
                      onChanged: (vall) {
                        setSelectedRadioTitle(vall!);
                      }),
                  RadioListTile(
                      value: 4,
                      title: Text(
                        'Xong',
                      ),
                      groupValue: selectedRadioTitle,
                      onChanged: (vall) {
                        setSelectedRadioTitle(vall!);
                      }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  _customizeTextFieldAlertDialog(String title) {
    return showDialog(
        context: context,
        builder: (BuildContext context) => AlertDialog(
              actions: [
                TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      setState(() {
                        txtControler.text = '';
                      });
                    },
                    child: Text('Hủy Bỏ')),
                TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text('OK'))
              ],
              title: Text('Warning!'),
              content: TextFormField(
                controller: txtControler,
                maxLength: 10,
                inputFormatters: [LengthLimitingTextInputFormatter(100)],
                decoration: InputDecoration(isDense: true),
              ),
            ));
  }

  Widget _buildItemRow(
      {required String txt,
      required Widget txt2,
      required VoidCallback onTap}) {
    return GestureDetector(
        onTap: onTap,
        child: Padding(
            padding: const EdgeInsets.only(top: 7.0, bottom: 7.0),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(txt), txt2])));
  }
}
