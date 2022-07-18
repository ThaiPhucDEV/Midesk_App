import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_type.dart';

class SeemoreScreen extends StatefulWidget {
  SeemoreScreen({Key? key, required this.itemTicket}) : super(key: key);
  ItemTicket itemTicket;
  @override
  State<SeemoreScreen> createState() => _SeemoreScreenState();
}

class _SeemoreScreenState extends State<SeemoreScreen> {
  Object? selectedRadioPriority;
  Object? selectedRadioStatus;
  Object? selectedRadioType;
  TextEditingController txtControlerSubject = TextEditingController();
  TextEditingController txtControlerNgayGoi = TextEditingController();
  TextEditingController txtControlerResult = TextEditingController();
  TextEditingController txtControlerMau = TextEditingController();
  TextEditingController txtControlerAssignee = TextEditingController();
  TextEditingController txtControlerSonhan = TextEditingController();
  TextEditingController txtControlerGhiam = TextEditingController();
  TextEditingController txtControlerDodai = TextEditingController();
  TextEditingController txtControlerThoigiantraloi = TextEditingController();
  TextEditingController txtControlerLoaicuocgoi = TextEditingController();
  TextEditingController txtControlerSogoi = TextEditingController();
  TextEditingController txtControlerIdcuocgoi = TextEditingController();
  TextEditingController txtControlerThoigiancho = TextEditingController();
  TextEditingController txtControlerbookmarks = TextEditingController();

  @override
  void initState() {
    super.initState();
    txtControlerSubject.text = widget.itemTicket.ticket.title.toString();
    selectedRadioStatus = 0;
    selectedRadioType = 0;
    selectedRadioPriority = 0;
  }

  setSelectedRadio(Object val) {
    setState(() {
      selectedRadioStatus = val;
      Navigator.pop(context);
    });
  }

  setSelectedRadioPriority(Object val) {
    setState(() {
      selectedRadioPriority = val;
      Navigator.pop(context);
    });
  }

  setSelectedRadioType(Object val) {
    setState(() {
      selectedRadioType = val;
      Navigator.pop(context);
    });
  }

  Widget _itemStatus() {
    return Column(children: [
      if (selectedRadioStatus == 0) ...[
        Container(
          padding: const EdgeInsets.all(3.0),
          child: Text(widget.itemTicket.ticket.status.toString()),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.cyan,
          ),
        )
      ] else if (selectedRadioStatus == 1) ...[
        Container(
          child: Text('New'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.cyan,
          ),
        )
      ] else if (selectedRadioStatus == 2) ...[
        Container(
          child: Text('Open'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.greenAccent,
          ),
        )
      ] else if (selectedRadioStatus == 3) ...[
        Container(
          child: Text('Pending'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.blueAccent,
          ),
        )
      ] else if (selectedRadioStatus == 4) ...[
        Container(
          child: Text('Done'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.pinkAccent,
          ),
        )
      ]
    ]);
  }

  _showBottomSheetRadio(String title, String txt1, String txt2, String txt3,
      String txt4, Object? selected) {
    return showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.35,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    title,
                    style: TextStyle(fontSize: 22.0),
                  ),
                ),
                RadioListTile(
                  value: 1,
                  groupValue: selected,
                  title: Text(txt1),
                  onChanged: (vall) {
                    if (selected == selectedRadioStatus) {
                      setSelectedRadio(vall!);
                    } else if (selected == selectedRadioPriority) {
                      setSelectedRadioPriority(vall!);
                    } else if (selected == selectedRadioType) {
                      setSelectedRadioType(vall!);
                    }
                  },
                ),
                RadioListTile(
                  value: 2,
                  groupValue: selected,
                  title: Text(txt2),
                  onChanged: (vall) {
                    if (selected == selectedRadioStatus) {
                      setSelectedRadio(vall!);
                    } else if (selected == selectedRadioPriority) {
                      setSelectedRadioPriority(vall!);
                    } else if (selected == selectedRadioType) {
                      setSelectedRadioType(vall!);
                    }
                  },
                ),
                RadioListTile(
                  value: 3,
                  groupValue: selected,
                  title: Text(txt3),
                  onChanged: (vall) {
                    if (selected == selectedRadioStatus) {
                      setSelectedRadio(vall!);
                    } else if (selected == selectedRadioPriority) {
                      setSelectedRadioPriority(vall!);
                    } else if (selected == selectedRadioType) {
                      setSelectedRadioType(vall!);
                    }
                  },
                ),
                RadioListTile(
                  value: 4,
                  groupValue: selected,
                  title: Text(txt4),
                  onChanged: (vall) {
                    if (selected == selectedRadioStatus) {
                      setSelectedRadio(vall!);
                    } else if (selected == selectedRadioPriority) {
                      setSelectedRadioPriority(vall!);
                    } else if (selected == selectedRadioType) {
                      setSelectedRadioType(vall!);
                    }
                  },
                ),
              ],
            ),
          );
        });
  }

  Widget _itemPriority() {
    return Column(children: [
      if (selectedRadioPriority == 0) ...[
        Container(
          padding: const EdgeInsets.all(3.0),
          child: Text('Low'),
        )
      ] else if (selectedRadioPriority == 1) ...[
        Text('Low')
      ] else if (selectedRadioPriority == 2) ...[
        Text('Normal')
      ] else if (selectedRadioPriority == 3) ...[
        Text('High')
      ] else if (selectedRadioPriority == 4) ...[
        Text('Urgent')
      ]
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
          child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height * 0.06,
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: IconButton(
                      onPressed: () {
                        Navigator.maybePop(context);
                      },
                      icon: Icon(Icons.keyboard_backspace_rounded),
                    ),
                  ),
                  const Expanded(
                    flex: 4,
                    child: Align(
                      alignment: Alignment.center,
                      child: Text(
                        'See more',
                        style: TextStyle(
                            fontSize: 22.0, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: IconButton(
                        alignment: Alignment.centerRight,
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: SvgPicture.asset(
                          'assets/icon/send_icon.svg',
                          height: 20.0,
                          width: 20.0,
                        )),
                  )
                ],
              ),
            ),
            Divider(
              thickness: 1,
            ),
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildItemRow(
                      context: context,
                      txt: 'Subject',
                      txt2: TextFormField(
                        controller: txtControlerSubject,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18.0),
                        decoration: InputDecoration(
                            border: InputBorder.none, hintText: '-'),
                      ),
                      onTap: () {
                        _customizeTextFieldAlertDialog(
                                'Subject', txtControlerSubject)
                            .then((value) {
                          if (value) setState(() {});
                        });
                      }),
                  _buildItemRow(
                      context: context,
                      txt: 'Status',
                      txt2: _itemStatus(),
                      onTap: () {
                        _showBottomSheetRadio('Status', 'Mới', 'Mở', 'Chờ',
                            'Xong', selectedRadioStatus);
                        print('selectedRadio+++++++++++++++');
                        print('selectedRadio++++++++++++++++r');
                        print(selectedRadioStatus);
                      }),
                  _buildItemRow(
                      context: context,
                      txt: 'Người yêu cầu',
                      txt2: Text(''),
                      onTap: _showBottomSheetChallenger),
                  _buildItemRow(
                      context: context,
                      txt: 'Assignee',
                      txt2: TextFormField(
                        controller: txtControlerAssignee,
                        decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Chưa phân công'),
                      ),
                      onTap: _showBottomSheetAssignee),
                  Divider(
                    thickness: 1,
                  ),
                  _buildItemRow(
                      context: context,
                      txt: 'Mẫu',
                      txt2: TextFormField(
                        readOnly: true,
                        controller: txtControlerMau,
                        decoration: InputDecoration(
                            border: InputBorder.none, hintText: '-'),
                      ),
                      onTap: () {
                        _customizeTextFieldAlertDialog('Mẫu', txtControlerMau);
                      }),
                  _buildItemRow(
                      context: context,
                      txt: 'Type',
                      txt2: ItemType(selectedRadioType: selectedRadioType),
                      onTap: () {
                        setState(() {
                          _showBottomSheetRadio('Type', 'Question', 'Incident',
                              'Problem', 'Task', selectedRadioType);
                        });
                      }),
                  _buildItemRow(
                      context: context,
                      txt: 'Priority',
                      txt2: _itemPriority(),
                      onTap: () {
                        setState(() {
                          _showBottomSheetRadio('Priority', 'Low', 'Normal',
                              'High', 'Urgent', selectedRadioPriority);
                        });
                      }),
                  _buildItemRow(
                      context: context,
                      txt: 'Thẻ đánh dấu',
                      txt2: Text('Không có'),
                      onTap: () {
                        _showBottomSheetAddbookmarks(context);
                      }),
                  _buildItemRow(
                      context: context,
                      txt: 'Ngày gọi',
                      txt2: TextFormField(
                        readOnly: true,
                        controller: txtControlerNgayGoi,
                        decoration: InputDecoration(
                            border: InputBorder.none, hintText: '-'),
                      ),
                      onTap: () {
                        _customizeTextFieldAlertDialog(
                            'Ngày gọi', txtControlerNgayGoi);
                      }),
                  _buildItemRow(
                      context: context,
                      txt: 'Số nhận',
                      txt2: TextFormField(
                        readOnly: true,
                        controller: txtControlerSonhan,
                        decoration: InputDecoration(
                            border: InputBorder.none, hintText: '-'),
                      ),
                      onTap: () {
                        _customizeTextFieldAlertDialog(
                            'Số nhận', txtControlerSonhan);
                      }),
                  _buildItemRow(
                      context: context,
                      txt: 'Ghi âm',
                      txt2: TextFormField(
                        readOnly: true,
                        controller: txtControlerGhiam,
                        decoration: InputDecoration(
                            border: InputBorder.none, hintText: '-'),
                      ),
                      onTap: () {
                        _customizeTextFieldAlertDialog(
                            'Ghi âm', txtControlerGhiam);
                      }),
                  _buildItemRow(
                      context: context,
                      txt: 'Độ dài',
                      txt2: TextFormField(
                        readOnly: true,
                        controller: txtControlerDodai,
                        decoration: InputDecoration(
                            border: InputBorder.none, hintText: '-'),
                      ),
                      onTap: () {
                        _customizeTextFieldAlertDialog(
                            'Độ dài', txtControlerDodai);
                      }),
                  _buildItemRow(
                      context: context,
                      txt: 'Thời gian trả lời',
                      txt2: TextFormField(
                        readOnly: true,
                        controller: txtControlerThoigiantraloi,
                        decoration: InputDecoration(
                            border: InputBorder.none, hintText: '-'),
                      ),
                      onTap: () {
                        _customizeTextFieldAlertDialog(
                            'Thời gian trả lời', txtControlerThoigiantraloi);
                      }),
                  _buildItemRow(
                      context: context,
                      txt: 'Loại cuộc gọi',
                      txt2: TextFormField(
                        readOnly: true,
                        controller: txtControlerLoaicuocgoi,
                        decoration: InputDecoration(
                            border: InputBorder.none, hintText: '-'),
                      ),
                      onTap: () {
                        _customizeTextFieldAlertDialog(
                            'Loại cuộc gọi', txtControlerLoaicuocgoi);
                      }),
                  _buildItemRow(
                      context: context,
                      txt: 'Số gọi',
                      txt2: TextFormField(
                        readOnly: true,
                        controller: txtControlerSogoi,
                        decoration: InputDecoration(
                            border: InputBorder.none, hintText: '-'),
                      ),
                      onTap: () {
                        _customizeTextFieldAlertDialog(
                            'Số gọi', txtControlerSogoi);
                      }),
                  _buildItemRow(
                      context: context,
                      txt: 'Id cuộc gọi',
                      txt2: TextFormField(
                        readOnly: true,
                        controller: txtControlerIdcuocgoi,
                        decoration: InputDecoration(
                            border: InputBorder.none, hintText: '-'),
                      ),
                      onTap: () {
                        _customizeTextFieldAlertDialog(
                            'Id cuộc gọi', txtControlerIdcuocgoi);
                      }),
                  _buildItemRow(
                      context: context,
                      txt: 'Thời gian chờ',
                      txt2: TextFormField(
                        readOnly: true,
                        controller: txtControlerThoigiancho,
                        decoration: InputDecoration(
                            border: InputBorder.none, hintText: '-'),
                      ),
                      onTap: () {
                        _customizeTextFieldAlertDialog(
                            'Thời gian chờ', txtControlerThoigiancho);
                      }),
                ],
              ),
            )
          ],
        ),
      )),
    );
  }

  _customizeTextFieldAlertDialog(
      String title, TextEditingController txtControler) {
    String text = '';

    return showDialog(
        context: context,
        builder: (BuildContext context) => AlertDialog(
              actions: [
                TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text('Hủy Bỏ')),
                TextButton(
                    onPressed: () {
                      txtControler.text = text;
                      Navigator.pop<bool>(context, true);
                    },
                    child: Text('OK'))
              ],
              title: Text(title),
              content: TextFormField(
                initialValue: txtControler.text,
                // controller: currentController,
                onChanged: (value) {
                  text = value;
                },
                maxLength: 10,
                inputFormatters: [LengthLimitingTextInputFormatter(100)],
                decoration: InputDecoration(isDense: true),
              ),
            ));
  }

  Widget _buildItemRow(
      {required String txt,
      required Widget txt2,
      required VoidCallback onTap,
      required BuildContext context}) {
    return GestureDetector(
        onTap: onTap,
        child: Padding(
            padding: const EdgeInsets.only(top: 7.0, bottom: 7.0),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(txt), txt2])));
  }

  _showBottomSheetChallenger() {
    //show bottom nguoi yeu cau
    return showModalBottomSheet(
        backgroundColor: Colors.grey[300],
        context: context,
        builder: (BuildContext context) {
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Expanded(
                  flex: 1,
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width - 80.0,
                    child: TextFormField(
                      decoration: InputDecoration(
                          hintText: 'Search by the employee in charge',
                          suffixIcon: const Icon(Icons.search),
                          border: InputBorder.none,
                          focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25.0)),
                          enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25.0))),
                    ),
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: ListView.builder(
                      itemCount: 14,
                      shrinkWrap: true,
                      itemBuilder: (context, index) => Card(
                            child: ListTile(
                                title: Text('Nguyễn thành đạt'),
                                subtitle: Text('Mitek'),
                                leading: Icon(Icons.people)),
                          )),
                ),
                Expanded(
                    flex: 1,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(onPressed: () {}, child: Text('Giải Quyết')),
                        TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: Text('Hủy Bỏ'))
                      ],
                    ))
              ],
            ),
          );
        });
  }

  _showBottomSheetAddbookmarks(BuildContext context) {
    //show bottom nguoi yeu cau
    return showModalBottomSheet(
        backgroundColor: Colors.grey[300],
        context: context,
        builder: (BuildContext context) {
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: SizedBox(
              height: MediaQuery.of(context).size.width -
                  MediaQuery.of(context).size.width * 0.1,
              child: Column(
                children: [
                  Expanded(
                    flex: 1,
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width - 80.0,
                      child: TextFormField(
                        controller: txtControlerbookmarks,
                        decoration: InputDecoration(
                            hintText: 'Search bookmarks ',
                            suffixIcon: const Icon(Icons.search),
                            border: InputBorder.none,
                            focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(25.0)),
                            enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(25.0))),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 5,
                    child: ListView.builder(
                        itemCount: 1,
                        shrinkWrap: true,
                        itemBuilder: (context, index) => Card(
                              child: SizedBox(
                                height: 35.0,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                      '   add ${txtControlerbookmarks.text} at list'),
                                ),
                              ),
                            )),
                  ),
                  Expanded(
                      flex: 1,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(onPressed: () {}, child: Text('OK')),
                          TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                txtControlerbookmarks.clear();
                              },
                              child: Text('Hủy Bỏ'))
                        ],
                      ))
                ],
              ),
            ),
          );
        });
  }

  _showBottomSheetAssignee() {
    return showModalBottomSheet(
        backgroundColor: Colors.grey[300],
        context: context,
        builder: (BuildContext context) {
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Expanded(
                  flex: 1,
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width - 80.0,
                    child: TextFormField(
                      decoration: InputDecoration(
                          hintText: 'Search by the employee Assignee',
                          suffixIcon: const Icon(Icons.search),
                          border: InputBorder.none,
                          focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25.0)),
                          enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25.0))),
                    ),
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: ListView.builder(
                      itemCount: 14,
                      shrinkWrap: true,
                      itemBuilder: (context, index) => Card(
                            child: ListTile(
                                title: Text('Đình Nam'),
                                subtitle: Text('Mitek'),
                                leading: Icon(Icons.message)),
                          )),
                ),
                Expanded(
                    flex: 1,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(onPressed: () {}, child: Text('Giải Quyết')),
                        TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: Text('Hủy Bỏ'))
                      ],
                    ))
              ],
            ),
          );
        });
  }
}
