import 'package:flutter/material.dart';
import 'package:midesk/accessories/size/scale_size.dart';
import '../widget_item/item_custome.dart';
import '../widget_item/item_ticket.dart';
import 'Setting_screen.dart';

class CustomerScreen extends StatefulWidget {
  const CustomerScreen({Key? key}) : super(key: key);

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  @override
  Widget build(BuildContext context) {
    SizeExtension().init(context);
    return Scaffold(
      body: SafeArea(
        child: Container(
          margin: const EdgeInsets.only(top: 10.0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Padding(
              padding: EdgeInsets.only(left: 10.0, bottom: 10.0),
              child: Text(
                'Customer',
                style: TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold),
              ),
            ),
            Container(
              height: SizeExtension.safeBlockHorizontal! * 10,
              padding:
                  const EdgeInsets.only(left: 10.0, right: 10.0),
              child: 
              TextFormField(
                cursorColor: Colors.black,
                textAlign: TextAlign.justify,
                decoration: InputDecoration(
                    hintText: 'Search',
                    contentPadding:
                        const EdgeInsets.fromLTRB(20.0, 0, 0, 12.0),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50.0),
                      borderSide: BorderSide(
                        color: colors,
                        width: 2.0,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50.0),
                      borderSide: BorderSide(
                        color: colors,
                        width: 10.0,
                      ),
                    ),
                    fillColor: colors,
                    filled: true,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(50)),
                    suffixIcon: const Icon(
                      Icons.search,
                      color: Colors.black87,
                    )),
              ),
            ),
            const Divider(
              thickness: 1,
            ),
            ItemCustomer(
              title: 'DEC',
              name: 'D',
              description: 'Khách hàng Nguyễn Văn Sinh , AABBCCĐDEEFF ',
            ),
            ItemCustomer(
              title: 'SAQ',
              name: 'S',
              description: 'Khách hàng Đinh Công Minh Thạnh',
            ),
            ItemCustomer(
              title: 'VTT',
              name: 'V',
              description: 'Khách hàng Trần Thị Thanh Vy',
            )
          ]),
        ),
      ),
    );
  }

  Color colors = const Color.fromARGB(255, 223, 221, 221);
}
