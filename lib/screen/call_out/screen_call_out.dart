import 'dart:developer';

import 'package:clipboard/clipboard.dart';
import 'package:flutter/material.dart';
import 'package:midesk/repositories/ticket_repository.dart';
import '../../bloc/sip/cubit.dart';
import '../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';
import '../../lang/l10n/language_constant.dart';
import '../../model/home/contacts/contacts.dart';
import '../../service/libs/src_action_sheets/bottom_sheet_alert.dart';
import '../../utils/accessories/style/HexColor.dart';
import '../../utils/components/snackCustom.dart';
import '../../utils/show_hide_info.dart';
import '../../utils/validator/custom_validator.dart';
import '../chat/call/callscreen.dart';
import '../home_screen/home_screen.dart';
import '../navigation/Argument/agrument.dart';
import '../navigation/router.dart';

class ScreenCallOut extends StatefulWidget {
  @override
  _ScreenCallOutState createState() => _ScreenCallOutState();
}

class _ScreenCallOutState extends State<ScreenCallOut> {
  final _textController = TextEditingController();
  FocusNode focusNode = FocusNode();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => FocusScope.of(context).requestFocus(focusNode));
  }

  // String phoneNumber = '';
  void _onDialButtonPressed(String number) {
    int cursorPosition = _textController.selection.baseOffset;
    String currentText = _textController.text;
    if (number == '*') return;
    setState(() {
      _textController.text = currentText.replaceRange(cursorPosition, cursorPosition, number);
      int dd = cursorPosition + 1;
      _textController.selection = TextSelection.collapsed(offset: dd);
    });
  }

  void _onDeletePressed() {
    int cursorPosition = _textController.selection.baseOffset;
    String currentText = _textController.text;

    if (cursorPosition > 0) {
      setState(() {
        _textController.text = currentText.replaceRange(cursorPosition - 1, cursorPosition, '');
        _textController.selection = TextSelection.fromPosition(
          TextPosition(offset: cursorPosition - 1),
        );
      });
    }
  }

  void _showMenuUnderTextField(BuildContext context) {
    // Lấy vị trí của TextField
    final RenderBox textFieldRenderBox = focusNode.context!.findRenderObject() as RenderBox;
    final Offset textFieldPosition = textFieldRenderBox.localToGlobal(Offset.zero);
    final RenderBox overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    showMenu(
            context: context,
            position: RelativeRect.fromLTRB(
                textFieldPosition.dx + 150, // Xác định vị trí X của TextField
                textFieldPosition.dy + textFieldRenderBox.size.height, // Hiển thị menu dưới TextField
                overlay.size.width - textFieldPosition.dx,
                overlay.size.height - textFieldPosition.dy),
            items: [
              const PopupMenuItem<String>(value: 'paste', child: Row(children: [Icon(Icons.paste), SizedBox(width: 8), Text('Paste')]))
            ],
            shape: const StadiumBorder())
        .then((value) {
      // Xử lý khi người dùng chọn mục trong menu
      if (value == 'paste') {
        FlutterClipboard.paste().then((value) => setState(() => _textController.text = value));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: Text(translation(context).call), elevation: 0),
        body: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          Padding(
            padding: const EdgeInsets.only(top: 40.0, bottom: 20.0),
            child: Row(
              children: [
                Expanded(
                    child: TextFormField(
                        onTap: () => FlutterClipboard.paste().then((value) {
                              bool notContainsLetters = MyValidator.isCharacter(value);
                              if (notContainsLetters) _showMenuUnderTextField(context);
                            }),
                        focusNode: focusNode,
                        readOnly: true,
                        decoration: InputDecoration(
                            border: InputBorder.none, hintText: translation(context).enterPhoneToCall, hintStyle: const TextStyle(fontSize: 20)),
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        controller: _textController,
                        style: const TextStyle(fontSize: 30, fontWeight: FontWeight.normal))),
              ],
            ),
          ),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 35.0),
                child: Column(mainAxisSize: MainAxisSize.max, children: [
                  _buildDialRow('1', '', '2', 'ABC', '3', 'DEF'),
                  _buildDialRow('4', 'GHI', '5', 'JKL', '6', 'MNO'),
                  _buildDialRow('7', 'PQRS', '8', 'TUV', '9', 'WXYZ'),
                  _buildDialRow('*', '', '0', '+', '#', '', enableButton: true),
                ])),
          ])
        ]));
  }

  Widget _buildDialRow(String n1, String l1, String n2, String l2, String n3, String l3, {bool enableButton = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DialButton(
          number: n1,
          letters: l1,
          onPressed: _onDialButtonPressed,
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DialButton(number: n2, letters: l2, onPressed: _onDialButtonPressed),
            if (enableButton)
              Padding(
                padding: const EdgeInsets.only(top: 12.0),
                child: DialButton(
                    number: '',
                    letters: 'call',
                    icon: Icons.call,
                    onPressed: (p0) async {
                      // var data = await TicketsCubit.getContactByPhone(_textController.text);
                      // if (data['data']['data'].isNotEmpty) {
                      //   showModalBottomSheet(
                      //     context: context,
                      //     builder: (context) {
                      //       return ListTile(
                      //         title: Text(data['data']['data'][0]['fullname']),
                      //       );
                      //     },
                      //   );
                      // }
                      //Handle call action
                      if (ShowHideInfo.isValidLengthPhone(_textController.text)) {
                        String name = _textController.text;
                        print('Calling: ${_textController.text}');
                        validateAndCall(_textController.text, name);
                      } else {
                        MySnackBar.showSnackBar(context, title: translation(context).incorrectNumber, color: kredAccent);
                      }
                    }),
              )
          ],
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DialButton(number: n3, letters: l3, onPressed: _onDialButtonPressed),
            if (enableButton)
              if (_textController.text.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 30.0),
                  child: IconButton(
                    icon: const Icon(
                      Icons.backspace,
                      color: Colors.grey,
                    ),
                    onPressed: () {
                      _clearSelectedText();
                      // _onDeletePressed();
                    },
                  ),
                ),
          ],
        ),
      ],
    );
  }

  void _clearSelectedText() {
    final text = _textController.text;
    final selection = _textController.selection;
    log('selection ${selection.start} ennd : ${selection.end}');
    // Kiểm tra nếu có phần văn bản nào đang được bôi đen
    if (selection.start != selection.end) {
      final newText = text.replaceRange(selection.start, selection.end, "");
      setState(() {
        _textController.text = newText;
        _textController.selection = TextSelection.collapsed(offset: selection.start);
      });
    } else {
      _onDeletePressed();
    }
  }

  void validateAndCall(String phone, String name) async {
    if (SipCubit.instance.helper.registered) {
      CallingPageState.isOpenTicket = true;
      var arg = ArgCallingPage(displayName: name, isCallOut: true, extension: phone);

      Navigator.pushNamed(context, RoutePaths.screen_callingPage, arguments: arg).whenComplete(() {
        CallingPageState.callCubit.disposeWave();
        Navigator.of(context).pop();
      });
    } else {
      Navigator.pop(context);
      MySnackBar.showSnackBar(context, title: translation(context).invalidSipState, color: Colors.red);
    }
  }
}

class DialButton extends StatelessWidget {
  final String number;
  final String letters;
  final Function(String) onPressed;
  final IconData? icon;
  final bool hideBorder;

  DialButton({
    this.number = '',
    this.letters = '',
    this.hideBorder = false,
    this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // constraints: BoxConstraints(maxHeight: 100, minHeight: 90),
      height: 100.0,
      width: 90.0,
      padding: const EdgeInsets.all(8.0),
      child: ElevatedButton(
        onPressed: () => onPressed(number),
        style: ElevatedButton.styleFrom(
            backgroundColor: icon == Icons.call ? Colors.green : 'E0E0E0'.HexToColor(),
            shape: const CircleBorder(),
            padding: const EdgeInsets.all(15)),
        child: icon != null
            ? Icon(icon, size: 25.0, color: icon == Icons.call ? Colors.white : Colors.grey)
            : Column(mainAxisSize: MainAxisSize.min, children: [
                Text(number, style: const TextStyle(fontSize: 24, color: Colors.black)),
                if (letters.isNotEmpty) Text(letters, style: const TextStyle(fontSize: 12, color: Colors.black54))
              ]),
      ),
    );
  }
}
