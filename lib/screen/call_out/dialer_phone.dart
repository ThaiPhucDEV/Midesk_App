import 'package:clipboard/clipboard.dart';
import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:midesk/bloc/home/home_cubit.dart';
import 'package:midesk/bloc/sip/cubit.dart';
import 'package:midesk/screen/call_out/screen_call_out.dart';

import '../../bloc/call/cubit.dart';
import '../../lang/l10n/language_constant.dart';
import '../../utils/validator/custom_validator.dart';
import '../home_screen/bottomNav/ticket/export/export_main.dart';

enum StateKeyboard { Keyboard, Transfer }

class DialerPhone extends StatefulWidget {
  const DialerPhone({super.key, required this.keyboard});
  final StateKeyboard keyboard;

  @override
  State<DialerPhone> createState() => _DialerPhoneState();
}

class _DialerPhoneState extends State<DialerPhone> {
  final _textController = TextEditingController();
  FocusNode focusNode = FocusNode();
  late CallCubit callCubit;
  // BlocProvider.of<CallCubit>(context)
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    callCubit = BlocProvider.of<CallCubit>(context);

    WidgetsBinding.instance.addPostFrameCallback((_) => FocusScope.of(context).requestFocus(focusNode));
  }

  Timer? _inputTimer; // Quản lý timeout
  void _onKeyPress(String number) {
    // Hủy timer hiện tại nếu đang chạy
    _inputTimer?.cancel();
    // Khởi động timer 2 giây
    _inputTimer = Timer(Duration(seconds: 2), () {
      String newInput = number.substring(_oldValue.length);
      _newValue = newInput;
      _oldValue = number;
      print('Phần vừa nhập: $_newValue'); //Gọi xử lý sau timeout
      callCubit.sendDTMF(_newValue);
    });
  }

  String _oldValue = '';
  String _newValue = '';
  @override
  Widget build(BuildContext context) {
    _onKeyPress(_textController.text);
    print("open screen ${SipCubit.listContextTransfer}");
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (widget.keyboard == StateKeyboard.Keyboard) {
                var dd = SipCubit.listContextKeyboard;
                dd.remove(2);
              } else {
                var dd = SipCubit.listContextTransfer;
                dd.remove(3);
              }
              Navigator.of(context).pop();
            },
          ),
          title: Text(widget.keyboard.name.toString()),
          centerTitle: true,
        ),
        body: Column(mainAxisSize: MainAxisSize.min, children: [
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
                        onChanged: (value) {
                          // Cập nhật giá trị cũ cho lần so sánh tiếp theo
                        },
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
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 35.0),
              child: Column(mainAxisSize: MainAxisSize.max, children: [
                _buildDialRow('1', '', '2', 'ABC', '3', 'DEF'),
                _buildDialRow('4', 'GHI', '5', 'JKL', '6', 'MNO'),
                _buildDialRow('7', 'PQRS', '8', 'TUV', '9', 'WXYZ'),
                _buildDialRow('*', '', '0', '+', '#', '', enableButton: widget.keyboard != StateKeyboard.Keyboard ? true : false),
              ])),
        ]),
      ),
    );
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

  Widget _buildDialRow(String n1, String l1, String n2, String l2, String n3, String l3, {bool enableButton = false}) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, crossAxisAlignment: CrossAxisAlignment.start, children: [
      DialButton(
        number: n1,
        letters: l1,
        onPressed: _onDialButtonPressed,
      ),
      Column(mainAxisSize: MainAxisSize.min, children: [
        DialButton(number: n2, letters: l2, onPressed: _onDialButtonPressed),
        if (enableButton)
          Padding(
              padding: const EdgeInsets.only(top: 12.0),
              child: DialButton(
                  number: '',
                  letters: 'call',
                  icon: widget.keyboard == StateKeyboard.Transfer ? Icons.phone_forwarded_rounded : Icons.add,
                  onPressed: (p0) async {
                    if (widget.keyboard == StateKeyboard.Transfer) {
                      callCubit.referCall(_textController.text);
                      Navigator.pop(context);
                    } else {}
                    // if (ShowHideInfo.isValidLengthPhone(_textController.text)) {
                    //   String name = _textController.text;
                    //   print('Calling: ${_textController.text}');
                    //   validateAndCall(_textController.text, name);
                    // } else {
                    //   MySnackBar.showSnackBar(context, title: translation(context).incorrectNumber, color: kredAccent);
                    // }
                  }))
      ]),
      Column(mainAxisSize: MainAxisSize.min, children: [
        DialButton(number: n3, letters: l3, onPressed: _onDialButtonPressed),
        if (enableButton)
          if (_textController.text.isNotEmpty)
            Padding(
                padding: const EdgeInsets.only(top: 30.0),
                child: IconButton(
                    icon: const Icon(Icons.backspace, color: Colors.grey),
                    onPressed: () {
                      _clearSelectedText();
                    }))
      ])
    ]);
  }

  void _clearSelectedText() {
    final text = _textController.text;
    final selection = _textController.selection;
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
}
