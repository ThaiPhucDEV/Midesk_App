import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:midesk/screen/home_screen/ticket/screen_details_ticket.dart';

class NewTicketScreen extends StatefulWidget {
  const NewTicketScreen({Key? key}) : super(key: key);

  @override
  State<NewTicketScreen> createState() => _NewTicketScreenState();
}

class _NewTicketScreenState extends State<NewTicketScreen> {
  TextEditingController textPro = TextEditingController();

  get onChanged => null;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.only(top: 15.0),
              child: Row(
                children: [
                  BackButton(onPressed: () {
                    Navigator.maybePop(context);
                  }),
                  const Text(
                    'Phiếu mới',
                    style: TextStyle(fontSize: 20.0),
                  ),
                  Expanded(
                    child: IconButton(
                        padding: const EdgeInsets.only(right: 15.0),
                        alignment: Alignment.centerRight,
                        onPressed: () {},
                        icon: const Icon(
                          Icons.send,
                          color: Color(0xFF847E7E),
                        )),
                  )
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.only(left: 15.0, right: 15.0),
              child: TextFormField(
                controller: textPro,
                decoration: InputDecoration(hintText: 'Tiêu đề'),
              ),
            ),
            Container(
              padding: const EdgeInsets.only(left: 15.0, top: 20.0),
              child: Row(children: [
                Expanded(
                  flex: 3,
                  child: InkWell(
                    onTap: () {
                      //dialog(context);
                    },
                    child: Container(
                      child: Row(children: const [
                        Icon(
                          Icons.add_circle,
                          color: Colors.blue,
                        ),
                        SizedBox(
                          width: 15.0,
                        ),
                        Text('Người yêu cầu')
                      ]),
                    ),
                  ),
                ),
                Expanded(
                    flex: 2,
                    child: ElevatedButton(
                        onPressed: () {}, child: Text('CHỈ ĐỊNH'))),
                SizedBox(
                  width: 15.0,
                )
              ]),
            ),
            const SizedBox(
              height: 10.0,
            ),
            const Divider(
              thickness: 1.0,
            ),
            // buildPriority(context),
            // buildStatus(context)
          ],
        ),
      ),
    );
  }

  Widget _buildBottom(BuildContext context) {
    return Container(
      height: 120.0,
      width: MediaQuery.of(context).size.width,
      child: Column(
        children: [
          Divider(
            thickness: 1,
          ),
          Expanded(
            flex: 1,
            child: TextFormField(
              maxLines: 100,
              decoration: InputDecoration(
                  hintText: 'Write the answer',
                  border: InputBorder.none,
                  suffixIcon: IconButton(
                      onPressed: () {},
                      icon: SvgPicture.asset(
                        'assets/icon/thunder-icon.svg',
                        width: 17.0,
                        height: 17.0,
                      ))),
            ),
          ),
          Expanded(
              flex: 1,
              child: Row(
                children: [
                  IconButton(
                      onPressed: () {},
                      icon: SvgPicture.asset(
                        'assets/icon/image-icon.svg',
                        width: 22.0,
                        height: 22.0,
                      )),
                  IconButton(
                      onPressed: () {},
                      icon: SvgPicture.asset(
                        'assets/icon/camera-icon.svg',
                        width: 22.0,
                        height: 22.0,
                      )),
                  IconButton(
                      onPressed: () {},
                      icon: SvgPicture.asset(
                        'assets/icon/file-icon.svg',
                        width: 22.0,
                        height: 22.0,
                      ))
                ],
              ))
        ],
      ),
    );
  }
}
