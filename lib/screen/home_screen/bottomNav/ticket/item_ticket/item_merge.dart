import 'package:flutter/material.dart';
import 'package:midesk/accessories/style/HexColor.dart';

class ItemMerge extends StatelessWidget {
  const ItemMerge({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ValueNotifier<bool> _counter = ValueNotifier<bool>(false);
    return Container(
      margin: EdgeInsets.symmetric(vertical: 5.0),
      padding: EdgeInsets.all(10.0),
      decoration: BoxDecoration(
          border: Border.all(width: 0.5),
          borderRadius: BorderRadius.all(Radius.circular(8.0))),
      child: Container(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 5.0, vertical: 3.0),
                    color: "#C1C000".ConvertHextoColor(),
                    child: Text("New", style: TextStyle(fontSize: 12.0)),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: Text('#1941',
                        style: TextStyle(
                            fontSize: 12.0, fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
              ValueListenableBuilder(
                builder: (context, value, child) {
                  return GestureDetector(
                    onTap: () {
                      _counter.value = !_counter.value;
                    },
                    child: _counter.value == false
                        ? Icon(Icons.add_circle, color: Colors.grey)
                        : Icon(Icons.check_circle, color: Colors.green),
                  );
                },
                valueListenable: _counter,
              )
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
            child: Text("Tư vấn",
                style: TextStyle(
                    color: Colors.green, fontWeight: FontWeight.w500)),
          ),
          Text("Từ: Thảo - 23/06/2022 11:30pm",
              style: TextStyle(fontSize: 12.0, fontStyle: FontStyle.italic))
        ]),
      ),
    );
  }
}
