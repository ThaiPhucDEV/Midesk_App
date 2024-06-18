import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/bloc/showhide_cubit/showhidebottom_state.dart';

import '../../../../../bloc/showhide_cubit/showhidebottom_cubit.dart';
import '../../../../../bloc/ticket_bloc_cubit/tickets_cubit.dart/cubit/tickets_cubit.dart';

class ShowHideBottomBar extends StatefulWidget {
  ShowHideBottomBar(
      {super.key,
      required this.child,
      required this.height,
      this.duration = const Duration(milliseconds: 500),
      required this.scrollController});
  final Widget child;
  final Duration duration;
  final double height;
  final ScrollController scrollController;
  @override
  State<ShowHideBottomBar> createState() => _ShowHideBottomBarState();
}

class _ShowHideBottomBarState extends State<ShowHideBottomBar> {
  late ShowHideBottomCubit cubit;
  @override
  void initState() {
    widget.scrollController.addListener(listen);
    super.initState();
    cubit = context.read<ShowHideBottomCubit>();
  }

  void listen() {
    final direction = widget.scrollController.position.userScrollDirection;
    // widget.scrollController.position.hasListeners;
    if (direction == ScrollDirection.forward) {
      show();
    } else if (direction == ScrollDirection.reverse) {
      hide();
    }
  }

  void show() {
    if (!BlocProvider.of<ShowHideBottomCubit>(context).state.isHide) {
      cubit.emitHide(true);
    }
  }

  void hide() {
    if (BlocProvider.of<ShowHideBottomCubit>(context).state.isHide) {
      cubit.emitHide(false);
    }
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(listen);
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShowHideBottomCubit, ShowHidebottomState>(builder: (context, state) {
      return AnimatedContainer(
          duration: widget.duration, height: state.isHide ? widget.height : 0, child: Wrap(children: [widget.child]));
    });
  }
}
