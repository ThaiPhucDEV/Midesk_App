import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/components/text_customize.dart';

import '../../../../../../bloc/close_chat/close_chat_cubit.dart';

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
        return Dialog(
          child: Container(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 12.0, bottom: 20.0),
                  child: Text(
                    'Nhập tiêu đề',
                    style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 18),
                  ),
                ),
                TextFormField(
                  controller: controller,
                  maxLines: 3,
                  minLines: 1,
                  decoration: const InputDecoration(
                      hintText: 'write a subject...',
                      hintStyle: TextStyle(fontStyle: FontStyle.italic)),
                ),
                ButtonBar(
                  children: [
                    TextButton(
                        onPressed: () {
                          cubit.changeDatSubject(controller.text);
                          Navigator.of(context).pop();
                        },
                        child: Text('OK')),
                    TextButton(onPressed: () {}, child: Text('CANCEL'))
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
