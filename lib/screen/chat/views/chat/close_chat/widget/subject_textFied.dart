import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/utils/lang/l10n/language_constant.dart';

import '../../../../../../utils/accessories/style/HexColor.dart';
import '../../../../../../bloc/close_chat/close_chat_cubit.dart';
import '../../../../../../utils/app_string.dart';

class DialogSubject extends StatefulWidget {
  DialogSubject({super.key, required this.data});
  String data;

  @override
  State<DialogSubject> createState() => _DialogSubjectState();
}

class _DialogSubjectState extends State<DialogSubject> {
  late CloseChatCubit cubit;
  @override
  void initState() {
    super.initState();
    cubit = context.read<CloseChatCubit>();
  }

  @override
  Widget build(BuildContext context) {
    TextEditingController controller = TextEditingController(text: widget.data);
    return AlertDialog(
        backgroundColor: kF4F4F4,
        contentPadding: const EdgeInsets.only(top: 10, left: 20, right: 20),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(25.0))),
        title: Text(
          translation(context).textWriteSubject,
          style: TextStyle(fontSize: 20.0),
        ),
        actions: [
          TextButton(
              onPressed: () {
                // cubit.changeDatSubject(controller.text);
                Navigator.of(context).pop();
              },
              child: Text(translation(context).submit)),
          TextButton(
              onPressed: () {
                cubit.updateSubjectFirst();
                Navigator.of(context).pop();
              },
              child: Text(translation(context).cancel))
        ],
        content: TextFormField(
            controller: controller,
            onChanged: (value) {
              cubit.changeSubject(value);
            },
            maxLines: 3,
            decoration: const InputDecoration(
                hintText: AppString.textWriteSubject,
                hintStyle: TextStyle(fontStyle: FontStyle.italic),
                border: InputBorder.none,
                fillColor: kWhiteColor,
                filled: true)));
  }
}
