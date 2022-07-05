import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import 'package:midesk/accessories/style/themes.dart' as Style;
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_priority.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_status_detail.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen_seemore.dart';

import 'item_ticket/item_content_detai.dart';

class DetailTicketScreen extends StatefulWidget {
  DetailTicketScreen({Key? key, required this.itemTicket}) : super(key: key);

  Ticket itemTicket;
  @override
  State<DetailTicketScreen> createState() => _DetailTicketScreenState();
}

class _DetailTicketScreenState extends State<DetailTicketScreen> {
  late bool isVisible = false;
  Object? selectedRadioStatus;
  Object? selectedRadioPriority;
  final key = GlobalKey<ScaffoldState>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: key,
      body: SafeArea(child: _buildBody(context)),
    );
  }

  buildAppbar() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: IconButton(
              alignment: Alignment.centerLeft,
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(
                Icons.keyboard_backspace_rounded,
                color: Colors.black,
              )),
        ),
        Expanded(
          flex: 5,
          child: Text(
            '${widget.itemTicket.id}',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
          ),
        ),
        Expanded(
            flex: 1,
            child: IconButton(
                alignment: Alignment.centerRight,
                onPressed: () {},
                icon: Icon(Icons.more_vert_rounded, color: Colors.black))),
        Expanded(
          flex: 1,
          child: IconButton(
              alignment: Alignment.centerLeft,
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
    );
  }

  @override
  void initState() {
    super.initState();
    selectedRadioStatus = widget.itemTicket.status.toString();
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

  Widget _buildBody(BuildContext context) {
    return Column(
      children: [
        buildAppbar(),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const Divider(
                  thickness: 1,
                ),
                Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Row(
                    children: [
                      Text(
                        '${widget.itemTicket.title}',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '-',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${widget.itemTicket.assign_agent}',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      )
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 15.0),
                  child: Row(
                    children: [
                      const Expanded(
                        flex: 1,
                        child: CircleAvatar(
                          backgroundColor: Colors.amber,
                        ),
                      ),
                      Expanded(
                        flex: 6,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 7.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            // ignore: prefer_const_literals_to_create_immutables
                            children: [
                              Text('${widget.itemTicket.groupid}'),
                              Text(formatTime(DateTime.now()))
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 5.0),
                          child: TextButton(
                              onPressed: () {},
                              child: Text(
                                'Edit',
                                style: TextStyle(color: Colors.blue),
                              )),
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Text('Propertices',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    TextButton(
                      child: Text(
                        'See more',
                        style: TextStyle(color: Colors.blue, fontSize: 13),
                      ),
                      onPressed: () {
                        // Navigator.push(
                        //     context,
                        //     MaterialPageRoute(
                        //       builder: (context) => SeemoreScreen(
                        //           itemTicket: ItemTicket(isVisib: false,
                        //               id: 'id',
                        //               sdt: 'sdt',
                        //               dateTime: 'datetime',
                        //               description: 'description',
                        //               title: '${widget.itemTicket.title}',
                        //               urlDetail: 'urlDetail',
                        //               urlContent: 'urlContent',
                        //               status: selectedRadioStatus.toString(),
                        //               name: widget.itemTicket.name)),
                        //     ));
                      },
                    )
                  ],
                ),
                Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Column(
                        children: [
                          GestureDetector(
                              onTap: _showBottomSheetStatus,
                              child: Text('Status')),
                          ItemStatusDetail(
                              selectedRadioStatus: selectedRadioStatus)
                        ],
                      ),
                    )
                  ],
                ),
                Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(15.0),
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
                Padding(
                  padding: const EdgeInsets.only(left: 15.0, right: 15.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                              onTap: _showBottomSheetPriority,
                              child: Text('Priority')),
                          ItemPriority(
                              selectedRadioPriority: selectedRadioPriority),
                        ],
                      ),
                      // Container(
                      //   child: Text('Thấp'),
                      // )
                    ],
                  ),
                ),
                SizedBox(
                  child: Column(
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width,
                        child: ElevatedButton(
                            child: Icon(Icons.other_houses),
                            onPressed: () {
                              setState(() {
                                isVisible = !isVisible;
                              });
                            }),
                      ),
                      Visibility(
                          visible: isVisible,
                          child: SizedBox(
                            height: MediaQuery.of(context).size.height * 0.5,
                            child: Scrollbar(
                              child: ItemContentDetail(
                                  urlDetail:
                                      ' ${widget.itemTicket.assign_agent}',
                                  urlContent:
                                      '${widget.itemTicket.assign_agent!}',
                                  customer: '${widget.itemTicket.id}',
                                  createdate: formatTime(DateTime.now()),
                                  username: '${widget.itemTicket.id}'),
                              thickness: 8,
                            ),
                          )),
                    ],
                  ),
                  // height: MediaQuery.of(context).size.height * 0.5,
                  // child: Scrollbar(
                  //   child: ItemContentDetail(
                  //       urlDetail: ' ${widget.itemTicket.assign_agent}',
                  //       urlContent: '${widget.itemTicket.assign_agent!}',
                  //       customer: '${widget.itemTicket.id}',
                  //       createdate: formatTime(DateTime.now()),
                  //       username: '${widget.itemTicket.id}'),
                  //   thickness: 8,
                  // ),
                ),
                Container(
                  height: 50.0,
                  width: 50.0,
                  color: Colors.redAccent,
                )
              ],
            ),
          ),
        ),
        _buildBottom(context)
      ],
    );
  }

  _buildBottom(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Style.Colors.textMain),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 5.0),
        child: TextField(
          maxLines: 3,
          minLines: 1,
          decoration: InputDecoration(
            hintText: 'Write the answer',
            border: InputBorder.none,
            suffixIcon: IconButton(
                onPressed: () {},
                icon: SvgPicture.asset(
                  'assets/icon/thunder-icon.svg',
                  width: 17.0,
                  height: 17.0,
                )),
          ),
        ),
      ),
    );
  }

  _showBottomSheetPriority() {
    return showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.4,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: Text('Priority', style: TextStyle(fontSize: 22.0)),
                ),
                Column(
                  children: [
                    RadioListTile(
                      value: 1,
                      groupValue: selectedRadioPriority,
                      title: const Text('Low'),
                      onChanged: (vall) {
                        setSelectedRadioPriority(vall!);
                      },
                    ),
                    RadioListTile(
                      value: 2,
                      groupValue: selectedRadioPriority,
                      title: const Text('Normal'),
                      onChanged: (vall) {
                        setSelectedRadioPriority(vall!);
                      },
                    ),
                    RadioListTile(
                      value: 3,
                      groupValue: selectedRadioPriority,
                      title: const Text('High'),
                      onChanged: (vall) {
                        setSelectedRadioPriority(vall!);
                      },
                    ),
                    RadioListTile(
                      value: 4,
                      groupValue: selectedRadioPriority,
                      title: const Text('Urgent'),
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
                                title: const Text('ABC'),
                                onTap: () {},
                                subtitle: const Text('DEF'),
                                leading: const Icon(Icons.heart_broken)),
                          )),
                ),
                Expanded(
                    flex: 1,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                            onPressed: () {}, child: const Text('Giải Quyết')),
                        TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text('Hủy Bỏ'))
                      ],
                    ))
              ],
            ),
          );
        });
  }

  _showBottomSheetChallenger() {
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
                                title: const Text('ABC'),
                                onTap: () {},
                                subtitle: const Text('DEF'),
                                leading: const Icon(Icons.heart_broken)),
                          )),
                ),
                Expanded(
                    flex: 1,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                            onPressed: () {}, child: const Text('Giải Quyết')),
                        TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text('Hủy Bỏ'))
                      ],
                    ))
              ],
            ),
          );
        });
  }

  _showBottomSheetStatus() {
    return showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.35,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: Text(
                    'Status',
                    style: TextStyle(fontSize: 22.0),
                  ),
                ),
                RadioListTile(
                  value: 'New',
                  groupValue: selectedRadioStatus,
                  title: const Text('New'),
                  onChanged: (vall) {
                    setSelectedRadioTitle(vall!);
                  },
                ),
                RadioListTile(
                  value: 'Open',
                  groupValue: selectedRadioStatus,
                  title: const Text('Open'),
                  onChanged: (vall) {
                    setSelectedRadioTitle(vall!);
                  },
                ),
                RadioListTile(
                  value: 'Wait',
                  groupValue: selectedRadioStatus,
                  title: const Text('Wait'),
                  onChanged: (vall) {
                    setSelectedRadioTitle(vall!);
                  },
                ),
                RadioListTile(
                  value: 'Done',
                  groupValue: selectedRadioStatus,
                  title: const Text('Done'),
                  onChanged: (vall) {
                    setSelectedRadioTitle(vall!);
                  },
                ),
              ],
            ),
          );
        });
  }

  String formatTime(DateTime? time) {
    if (time != null) {
      String dateString = DateFormat('d/M/y').format(time);
      return dateString;
    }
    return 'n/a';
  }
}
