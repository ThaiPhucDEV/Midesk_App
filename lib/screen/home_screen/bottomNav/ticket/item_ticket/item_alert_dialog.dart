import 'package:flutter/material.dart';
import 'package:midesk/appdata/HexColor.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/item_ticket/item_alert_dialogg.dart';

class ItemAlert extends StatefulWidget {
  ItemAlert({Key? key, required this.tickets, required this.textControllerr})
      : super(key: key);

  late TextEditingController textControllerr = TextEditingController();
  late List<Ticket> tickets;
  @override
  State<ItemAlert> createState() => _ItemAlertState();
}

class _ItemAlertState extends State<ItemAlert> {
  @override
  void initState() {
    super.initState();
  }

  alert(BuildContext context) {
    showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Color.fromARGB(96, 255, 255, 255),
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (BuildContext buildContext, Animation animation,
            Animation secondaryAnimation) {
          return ItemAlert2(
              tickets: dataFake, textControllerr: textController2);
        });
  }

  final dataFake = Ticket.fakeData;
  late TextEditingController textController2 =
      TextEditingController(text: 'abc');
  late TextEditingController textController =
      TextEditingController(text: 'abc');
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(15.0)),
          color: '#F4F4F4'.ConvertHextoColor(),
        ),
        width: MediaQuery.of(context).size.width - 40,
        height: MediaQuery.of(context).size.height * 0.7,
        padding: EdgeInsets.all(20),
        child: DefaultTextStyle(
            style: TextStyle(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Center(
                  child: Text(
                    'Assignee',
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: 18.0,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                Card(
                  elevation: 0,
                  color: '#F4F4F4'.ConvertHextoColor(),
                  child: Container(
                    padding: EdgeInsets.all(10.0),
                    child: TextFormField(
                      controller: textController,
                      decoration: InputDecoration(
                          hintText: 'Search',
                          suffixIcon: IconButton(
                            icon: Icon(Icons.search),
                            onPressed: () {},
                          )),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemBuilder: (context, index) => Card(
                      child: ListTile(
                        onTap: () {
                          Future.delayed(Duration.zero, () {
                            Navigator.of(context)
                                .push(MaterialPageRoute(builder: (context) {
                              return alert(context);
                            }));
                          });
                        },
                        title: Text(
                          widget.tickets[index].createby.toString(),
                          style: TextStyle(
                            color: '#69BC86'.ConvertHextoColor(),
                            fontSize: 16.0,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        leading: CircleAvatar(backgroundColor: Colors.amber),
                        subtitle: Text(
                          widget.tickets[index].title.toString(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    itemCount: widget.tickets.length,
                    shrinkWrap: true,
                  ),
                ),
                TextButton(
                    onPressed: () {},
                    child: Text(
                      'Take me',
                      style: TextStyle(color: Colors.blue),
                    ))
              ],
            )),
      ),
    );
  }
}
