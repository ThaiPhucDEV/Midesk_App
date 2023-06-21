import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../accessories/style/HexColor.dart';
import '../../../../../../bloc/close_chat/close_chat_cubit.dart';
import '../../../../../../utils/app_string.dart';

class dialogSubject extends StatelessWidget {
  dialogSubject({super.key, required this.data});
  String data;

  late CloseChatCubit cubit;
  @override
  Widget build(BuildContext context) {
    cubit = BlocProvider.of<CloseChatCubit>(context);

    TextEditingController controller = TextEditingController(text: data);
    return BlocBuilder<CloseChatCubit, CloseChatState>(
      builder: (context, state) {
        return AlertDialog(
          backgroundColor: kF4F4F4,
          contentPadding: const EdgeInsets.only(top: 10, left: 20, right: 20),
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(25.0))),
          title: const Text(
            'Enter Subject',
            style: TextStyle(fontSize: 20.0),
          ),
          actions: [
            TextButton(
                onPressed: () {
                  cubit.changeDatSubject(controller.text);
                  Navigator.of(context).pop();
                },
                child: const Text(AppString.textOk)),
            TextButton(
                onPressed: () {}, child: const Text(AppString.textCancel))
          ],
          content: TextFormField(
            controller: controller,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: AppString.textWriteSubject,
              hintStyle: TextStyle(fontStyle: FontStyle.italic),
              border: InputBorder.none,
              fillColor: kWhiteColor,
              filled: true,
            ),
          ),
        );
      },
    );
  }
}
