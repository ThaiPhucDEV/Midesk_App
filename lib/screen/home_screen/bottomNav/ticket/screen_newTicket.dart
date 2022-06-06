import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class NewTicketScreen extends StatefulWidget {
  const NewTicketScreen({Key? key}) : super(key: key);

  @override
  State<NewTicketScreen> createState() => _NewTicketScreenState();
}

enum SingingCharacter { moi, mo, cho, xong }
SingingCharacter? _character = SingingCharacter.moi;

class _NewTicketScreenState extends State<NewTicketScreen> {
  TextEditingController textPro = TextEditingController();

  Object? selectedRadioTitle;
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
              child: Column(
                children: [
                  Row(
                    children: const [
                      Padding(
                        padding: EdgeInsets.all(15.0),
                        child: Text(
                          'Title',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      )
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(15.0),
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
                      Padding(
                        padding: EdgeInsets.all(15.0),
                        child: Text('Propertices',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      TextButton(
                        child: Text(
                          'See more',
                          style: TextStyle(color: Colors.blue, fontSize: 13),
                        ),
                        onPressed: () {},
                      )
                    ],
                  ),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          showDialog(
                              context: context, builder: _alertDialogStatus);
                        },
                        child: Padding(
                          padding: EdgeInsets.all(15.0),
                          child: Column(
                            children: [
                              Text('Status'),
                              Container(
                                child: const Padding(
                                  padding:
                                      EdgeInsets.only(left: 5.0, right: 5.0),
                                  child: Text('open'),
                                ),
                                color: Colors.red,
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [Text('Assignee'), Text('Name')],
                        ),
                      )
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 15.0, right: 15.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Priority'),
                        Container(
                          child: Text('Thấp'),
                        )
                      ],
                    ),
                  )
                ],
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

  Widget _alertDialogStatus(BuildContext context) {
    return AlertDialog(
      actions: [
        TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text('Hủy Bỏ'))
      ],
      title: Text('Status'),
      content: Column(
        children: [
          RadioListTile(
            value: 1,
            groupValue: selectedRadioTitle,
            title: Text('Mới'),
            onChanged: (vall) {
              setSelectedRadioTitle(vall!);
            },
          ),
          RadioListTile(
            value: 2,
            groupValue: selectedRadioTitle,
            title: Text('Mở'),
            onChanged: (vall) {
              setSelectedRadioTitle(vall!);
            },
          ),
          RadioListTile(
            value: 3,
            groupValue: selectedRadioTitle,
            title: Text('Chờ'),
            onChanged: (vall) {
              setSelectedRadioTitle(vall!);
            },
          ),
          RadioListTile(
            value: 4,
            groupValue: selectedRadioTitle,
            title: Text('Xong'),
            onChanged: (vall) {
              setSelectedRadioTitle(vall!);
            },
          ),
        ],
      ),
    );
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
}
