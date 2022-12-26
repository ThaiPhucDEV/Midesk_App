import 'package:flutter/material.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/accessories/size/size.dart';

class ItemChannelDetail extends StatefulWidget {
  ItemChannelDetail({Key? key, required this.selectedRadioChannel})
      : super(key: key);
  dynamic selectedRadioChannel;
  @override
  State<ItemChannelDetail> createState() => _ItemChannelDetailState();
}

class _ItemChannelDetailState extends State<ItemChannelDetail> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    widget.selectedRadioChannel;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.selectedRadioChannel == '-') {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 3.0),
        child: Text(
          '-',
        ),
      );
    } else if (widget.selectedRadioChannel == 'facebook') {
      return item(value: 'FB', color: Kfacebook);
    } else if (widget.selectedRadioChannel == 'voice') {
      return item(value: 'Voice', color: KVoice);
    } else if (widget.selectedRadioChannel == 'zalo') {
      return item(value: 'Zalo', color: KZalo);
    } else if (widget.selectedRadioChannel == 'web') {
      return item(value: 'Web', color: KWeb);
    } else if (widget.selectedRadioChannel == 'api') {
      return item(value: 'API', color: KAPI);
    } else if (widget.selectedRadioChannel == 'email') {
      return item(value: 'Email', color: KEmail);
    } else {
      return item(value: widget.selectedRadioChannel.toString(), color: KOther);
    }
  }

  Widget item({required String value, required Color color}) {
    return Container(
      decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.all(Radius.circular(15.0))),
      child: Text(
        value.toString(),
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white, fontSize: textMiniSmall),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
    );
  }
}
