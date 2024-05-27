import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../../utils/accessories/style/HexColor.dart';
import '../../../../../bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import '../../../../../utils/app_string.dart';

class buildItemsOption extends StatefulWidget {
  buildItemsOption(
      {super.key,
      required this.handleSubmited,
      required this.keyForm,
      required this.getFile,
      required this.loadingImage,
      required this.getImageFromCamera});
  Function() handleSubmited;
  Function() getFile;
  Function() loadingImage;
  Function() getImageFromCamera;
  GlobalKey<FormState> keyForm;
  @override
  State<buildItemsOption> createState() => _buildItemsOptionState();
}

class _buildItemsOptionState extends State<buildItemsOption> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TicketDetailCubit, TicketDetailState>(
      builder: (context, state) => Padding(
          padding: const EdgeInsets.only(left: 10, bottom: 0),
          child: Row(children: [
            Expanded(
                flex: 3,
                child: Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                  Expanded(
                    child: GestureDetector(
                        onTap: () {
                          widget.loadingImage();
                        },
                        child: Image.asset(
                          'assets/images/gallery_4.png',
                          width: 22.0,
                          height: 22.0,
                          color: kGreyTextColor,
                        )),
                  ),
                  Expanded(
                      child: GestureDetector(
                          onTap: () {
                            widget.getImageFromCamera();
                          },
                          child: Image.asset(
                            'assets/images/camera_4.png',
                            width: 22.0,
                            height: 22.0,
                            color: kGreyTextColor,
                          ))),
                  Expanded(
                      child: GestureDetector(
                          onTap: () {
                            widget.getFile();
                          },
                          child: Image.asset('assets/images/attachment_4.png', width: 28.0, height: 28.0, color: kGreyTextColor)))
                ])),
            Expanded(
                flex: 7,
                child: Container(
                    padding: const EdgeInsets.only(right: 14.0),
                    alignment: Alignment.centerRight,
                    child: Stack(children: [
                      IconButton(
                          onPressed: () {
                            if (widget.keyForm.currentState!.validate()) {
                              //  _cubit.changeUpdate(isComment: true);
                              if (state.isSend == true) {
                                widget.handleSubmited();
                              }
                            }
                          },
                          icon: SvgPicture.asset(
                            AppString.sendIcon,
                            height: 22.0,
                            width: 22.0,
                            color: (state.isSend == true) ? Colors.blue : kGreyTextColor,
                          )),
                      if (state.isSend == true)
                        Positioned(
                            top: 12.0,
                            left: 18.0,
                            child: Container(
                                decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(10.0)),
                                height: 8.0,
                                width: 8.0))
                    ])))
          ])),
    );
  }
}
