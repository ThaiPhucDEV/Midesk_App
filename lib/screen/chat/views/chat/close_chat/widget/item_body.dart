import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import 'package:midesk/screen/chat/views/chat/close_chat/widget/subject_textFied.dart';

import '../../../../../../accessories/style/HexColor.dart';
import '../../../../../../action/actionDialogAssignee.dart';
import '../../../../../../bloc/close_chat/close_chat_cubit.dart';
import '../../../../../../utils/app_string.dart';

class BodyCloseChat extends StatefulWidget {
  BodyCloseChat({super.key});

  @override
  State<BodyCloseChat> createState() => _BodyCloseChatState();
}

TextEditingController controller = TextEditingController();

class _BodyCloseChatState extends State<BodyCloseChat> {
  late CloseChatCubit cubit;
  @override
  void initState() {
    super.initState();
    cubit = context.read<CloseChatCubit>();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CloseChatCubit, CloseChatState>(
      builder: (context, state) {
        return SingleChildScrollView(
          child: Column(
            children: [
              const Text(
                'Phiếu #4421',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              itemColumn(context, title: "Subject", function: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return BlocProvider.value(
                      value: cubit,
                      child: dialogSubject(data: controller.text),
                    );
                  },
                );
              }, visibility: true, controller: controller, state: state),
              itemColumn(context, title: AppString.textRequester, function: () {
                // showDialog(
                //   context: context,
                //   builder: (context) {
                //     var intent = DialogAssignee();
                //     return BlocProvider.value(
                //       value: cubit,
                //       child: Dialog(
                //           child: intent.buildActionRequest(
                //               context: context,
                //               textController2: controller,
                //               title: 'abcde',
                //               state: state)),
                //     );
                //   },
                // );
              }, state: state),
              itemColumn(context,
                  title: AppString.textAssign, function: () {}, state: state),
              itemColumn(context,
                  title: AppString.textPriority, function: () {}, state: state),
              itemColumn(context,
                  title: AppString.textCategory, function: () {}, state: state),
              itemColumn(context,
                  title: AppString.textStatus, function: () {}, state: state),
              itemColumn(context,
                  title: AppString.textTag, function: () {}, state: state),
            ],
          ),
        );
      },
    );
  }

  Widget itemColumn(BuildContext context,
      {required String title,
      TextEditingController? controller,
      required CloseChatState state,
      bool visibility = false,
      required VoidCallback function}) {
    controller?.text = state.subject;
    return Container(
      margin: const EdgeInsets.only(top: 14.0),
      padding: const EdgeInsets.only(top: 8.0),
      child: InkWell(
        onTap: function,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                    padding: const EdgeInsets.only(bottom: 8.0, top: 3.0),
                    child: Text(title, style: TextStyle(color: Colors.grey))),
                IconPlus()
              ],
            ),
            visibility == true && controller!.text.isNotEmpty
                ? TextFormField(
                    controller: controller,
                    readOnly: true,
                    onChanged: (value) {},
                  )
                : _Line(context)
          ],
        ),
      ),
    );
  }

  _Line(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.91,
      decoration: BoxDecoration(
          border: Border.all(width: 0.5, color: Colors.grey[350]!)),
    );
  }

  Icon IconPlus() {
    return const Icon(
      Icons.add,
      size: 15,
      color: k9E9E9E,
    );
  }
}
