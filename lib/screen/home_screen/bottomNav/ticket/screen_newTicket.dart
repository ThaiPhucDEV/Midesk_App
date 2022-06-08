import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen_seemore.dart';

class NewTicketScreen extends StatefulWidget {
  const NewTicketScreen({Key? key}) : super(key: key);

  @override
  State<NewTicketScreen> createState() => _NewTicketScreenState();
}

class _NewTicketScreenState extends State<NewTicketScreen> {
  TextEditingController textPro = TextEditingController();

  Object? selectedRadioStatus;
  Object? selectedRadioPriority;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    selectedRadioStatus = 0;
    selectedRadioPriority = 0;
  }

  setSelectedRadioTitle(Object val) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        //_buildBottom(context),
        body: SafeArea(
      child: SingleChildScrollView(
        child: SizedBox(
          height: MediaQuery.of(context).size.height,
          child: Column(children: [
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
                    flex: 5,
                    child: Align(
                      alignment: Alignment.center,
                      child: Text(
                        'Created',
                        style: TextStyle(
                            fontSize: 24.0, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: IconButton(
                        padding: const EdgeInsets.all(10.0),
                        alignment: Alignment.centerRight,
                        onPressed: () {},
                        icon: SvgPicture.asset(
                          'assets/icon/send_icon.svg',
                          height: 20.0,
                          width: 20.0,
                        )),
                  )
                ],
              ),
            ),
            const Divider(
              thickness: 1,
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.only(left: 10.0, right: 10.0),
                child: Column(
                  children: [
                    Row(
                      children: const [
                        Padding(
                          padding: EdgeInsets.all(5.0),
                          child: Text(
                            'Title',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        )
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(5.0),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.amber,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Customer',
                                  style: TextStyle(fontSize: 15.0),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 2.0),
                                  child: Text(
                                    'create date',
                                    style: TextStyle(fontSize: 13.0),
                                  ),
                                )
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(5.0),
                          child: Text('Propertices',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        TextButton(
                          child: const Text(
                            'See more',
                            style: TextStyle(color: Colors.blue, fontSize: 13),
                          ),
                          onPressed: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SeemoreScreen(),
                                ));
                          },
                        )
                      ],
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: _showBottomSheetStatus,
                          child: Padding(
                            padding: const EdgeInsets.all(5.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Status'),
                                _itemStatus(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                  onTap: _showBottomSheetAssignee,
                                  child: Text('Assignee')),
                              Text('Name')
                            ],
                          ),
                        )
                      ],
                    ),
                    Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: GestureDetector(
                            onTap: _showBottomSheetPriority,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [Text('Priority'), _itemPriority()],
                            ),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: SizedBox(
                child: _buildBottom(context),
                height: MediaQuery.of(context).size.height * 0.15,
              ),
            )
          ]),
        ),
      ),
    ));
  }

  Widget _itemStatus() {
    return Column(children: [
      if (selectedRadioStatus == 0) ...[
        Container(
          padding: const EdgeInsets.all(3.0),
          child: Text('Mới'),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.cyan,
          ),
        )
      ] else if (selectedRadioStatus == 1) ...[
        Container(
          child: Text('Mới'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.cyan,
          ),
        )
      ] else if (selectedRadioStatus == 2) ...[
        Container(
          child: Text('Mở'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.greenAccent,
          ),
        )
      ] else if (selectedRadioStatus == 3) ...[
        Container(
          child: Text('Chờ'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.blueAccent,
          ),
        )
      ] else if (selectedRadioStatus == 4) ...[
        Container(
          child: Text('Xong'),
          padding: const EdgeInsets.all(3.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: Colors.pinkAccent,
          ),
        )
      ]
    ]);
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
        Text('Hight')
      ] else if (selectedRadioPriority == 4) ...[
        Text('Urgent')
      ]
    ]);
  }

  _showBottomSheetStatus() {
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
                    'Status',
                    style: TextStyle(fontSize: 22.0),
                  ),
                ),
                RadioListTile(
                  value: 1,
                  groupValue: selectedRadioStatus,
                  title: Text('Mới'),
                  onChanged: (vall) {
                    setSelectedRadioTitle(vall!);
                  },
                ),
                RadioListTile(
                  value: 2,
                  groupValue: selectedRadioStatus,
                  title: Text('Mở'),
                  onChanged: (vall) {
                    setSelectedRadioTitle(vall!);
                  },
                ),
                RadioListTile(
                  value: 3,
                  groupValue: selectedRadioStatus,
                  title: Text('Chờ'),
                  onChanged: (vall) {
                    setSelectedRadioTitle(vall!);
                  },
                ),
                RadioListTile(
                  value: 4,
                  groupValue: selectedRadioStatus,
                  title: Text('Xong'),
                  onChanged: (vall) {
                    setSelectedRadioTitle(vall!);
                  },
                ),
              ],
            ),
          );
        });
  }

  _showBottomSheetPriority() {
    return showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.4,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text('Priority', style: TextStyle(fontSize: 22.0)),
                ),
                Column(
                  children: [
                    RadioListTile(
                      value: 1,
                      groupValue: selectedRadioPriority,
                      title: Text('Low'),
                      onChanged: (vall) {
                        setSelectedRadioPriority(vall!);
                      },
                    ),
                    RadioListTile(
                      value: 2,
                      groupValue: selectedRadioPriority,
                      title: Text('Normal'),
                      onChanged: (vall) {
                        setSelectedRadioPriority(vall!);
                      },
                    ),
                    RadioListTile(
                      value: 3,
                      groupValue: selectedRadioPriority,
                      title: Text('High'),
                      onChanged: (vall) {
                        setSelectedRadioPriority(vall!);
                      },
                    ),
                    RadioListTile(
                      value: 4,
                      groupValue: selectedRadioPriority,
                      title: Text('Urgent'),
                      onChanged: (vall) {
                        setSelectedRadioPriority(vall!);
                      },
                    ),
                  ],
                ),
              ],
            ),
          );
        });
  }

  Widget _buildBottom(BuildContext context) {
    return Column(
      children: [
        const Divider(
          thickness: 1,
        ),
        Container(
          height: MediaQuery.of(context).size.height * 0.06,
          padding: const EdgeInsets.only(left: 5.0),
          child: TextFormField(
            maxLines: null,
            decoration: InputDecoration(
                hintText: 'Write the answer',
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                suffixIcon: IconButton(
                    onPressed: () {},
                    icon: SvgPicture.asset(
                      'assets/icon/thunder-icon.svg',
                      width: 17.0,
                      height: 17.0,
                    ))),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            IconButton(
                onPressed: () {},
                icon: SvgPicture.asset(
                  'assets/icon/image-icon.svg',
                  width: 20.0,
                  height: 20.0,
                )),
            IconButton(
                onPressed: () {},
                icon: SvgPicture.asset(
                  'assets/icon/camera-icon.svg',
                  width: 20.0,
                  height: 20.0,
                )),
            IconButton(
                onPressed: () {},
                icon: SvgPicture.asset(
                  'assets/icon/file-icon.svg',
                  width: 20.0,
                  height: 20.0,
                ))
          ],
        )
      ],
    );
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
                                title: Text('ABC'),
                                subtitle: Text('DEF'),
                                leading: Icon(Icons.heart_broken)),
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
