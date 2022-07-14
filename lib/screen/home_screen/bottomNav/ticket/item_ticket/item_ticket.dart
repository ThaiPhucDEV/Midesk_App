import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:midesk/bloc/ticket_bloc/ticket_bloc.dart';
import 'package:midesk/constants.dart';
import 'package:midesk/model/home/ticket/ticket.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/screen_details_ticket.dart';

Color colors = const Color.fromARGB(255, 167, 167, 167);

class ItemTicket extends StatefulWidget {
  ItemTicket({
    Key? key,
    // required this.id,
    // required this.sdt,
    // required this.dateTime,
    // required this.description,
    // required this.title,
    // required this.urlDetail,
    // required this.urlContent,
    // required this.status,
    // required this.name
    required this.ticket,
  }) : super(key: key);

  final Ticket ticket;

  @override
  State<ItemTicket> createState() => _ItemTicketState();
}

class _ItemTicketState extends State<ItemTicket> {
  // final String dateTime;
  ValueNotifier<bool> isVisible = ValueNotifier(false);

  @override
  Widget build(BuildContext context) {
    // double c_width = MediaQuery.of(context).size.width * 0.5;
    return ValueListenableBuilder<bool>(
        valueListenable: isVisible,
        builder: (_, value, child) => InkWell(
            onLongPress: () {
              isVisible.value = !value;

              // kiểm tra value == false vì sau khi onPress value trong hàm này chưa đổi
              if (value == false) {
                context.read<TicketBloc>().selected.add(widget.ticket);

                // BlocProvider.of<TicketBloc>(context).add(onLoadingTicket());
              } else {
                context.read<TicketBloc>().selected.remove(widget.ticket);
              }
              context.read<TicketBloc>().add(onLoadingTicket());
            },
            onTap: () {
              if (context.read<TicketBloc>().selected.isEmpty) {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => DetailTicketScreen(
                              itemTicket: widget.ticket,
                            )));
              }

              // nếu selected không chứa ticket và selected không rỗng
              if (!context
                      .read<TicketBloc>()
                      .selected
                      .contains(widget.ticket) &&
                  context.read<TicketBloc>().selected.isNotEmpty) {
                context.read<TicketBloc>().selected.add(widget.ticket);
                isVisible.value = true;
              } else {
                context.read<TicketBloc>().selected.remove(widget.ticket);
                context.read<TicketBloc>().add(onLoadingTicket());
                isVisible.value = false;
              }

              print('danh sách đang đc chọn');
              print(context.read<TicketBloc>().selected);
            },
            child: value == false
                ? _buildBody(context)
                : _buildBodyDelete(context)));
  }

  _buildBody(BuildContext context) {
    // SizeExtension().init(context);
    // double? text = SizeExtension.textSize(10.0);
    return Container(
      margin: const EdgeInsets.all(5.0),
      decoration: BoxDecoration(
        border: Border.all(width: 0.25),
        borderRadius: const BorderRadius.all(
            Radius.circular(5.0) //                 <--- border radius here
            ),
      ),
      padding: const EdgeInsets.symmetric(
          horizontal: kDefaultPadding, vertical: kDefaultPadding * 0.75),
      child: Row(children: [
        CircleAvatar(
            backgroundColor: Colors.blue,
            child: Text(
              widget.ticket.title.toString().substring(0, 1),
              style: const TextStyle(color: Colors.white),
            )),
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.only(left: kDefaultPaddingScale + 5.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '#${widget.ticket.id}-${widget.ticket.assign_agent}',
                  maxLines: 1,
                  style: TextStyle(color: colors),
                ),
                const SizedBox(
                  height: 6.0,
                ),
                Text(
                  '${widget.ticket.title}',
                  maxLines: 1,
                ),
                const SizedBox(
                  height: 6.0,
                ),
                Container(
                  // width: c_width,
                  child: Text(widget.ticket.id.toString(),
                      maxLines: 1, style: TextStyle(color: colors)),
                )
              ],
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${formatTime(DateTime.now())}',
                style: TextStyle(color: colors),
              ),
              Container(
                height: 20.0,
                width: 50.0,
                color: Colors.red,
                child: Center(
                    child: Text(
                  '${widget.ticket.status}',
                  style: const TextStyle(color: Colors.white),
                )),
              )
            ],
          ),
        )
      ]),
    );
  }

  _buildBodyDelete(BuildContext context) {
    return Container(
      color: Colors.grey[300],
      padding: const EdgeInsets.symmetric(
          horizontal: kDefaultPadding, vertical: kDefaultPadding * 0.75),
      child: Row(children: [
        CircleAvatar(
            backgroundColor: Colors.grey[100],
            child: const Icon(
              Icons.check,
              color: Colors.green,
            )),
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.only(left: 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '#${widget.ticket.id}-${widget.ticket.assign_agent}',
                  maxLines: 1,
                  style: TextStyle(color: colors),
                ),
                const SizedBox(
                  height: 6.0,
                ),
                Text(
                  '${widget.ticket.title}',
                  maxLines: 1,
                ),
                const SizedBox(
                  height: 6.0,
                ),
                Container(
                  // width: c_width,
                  child: Text(widget.ticket.id.toString(),
                      maxLines: 1, style: TextStyle(color: colors)),
                )
              ],
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatTime(DateTime.now()),
                style: TextStyle(color: colors),
              ),
              Container(
                height: 20.0,
                width: 50.0,
                color: Colors.red,
                child: Center(
                    child: Text(
                  widget.ticket.status.toString(),
                  style: const TextStyle(color: Colors.white),
                )),
              )
            ],
          ),
        )
      ]),
    );
  }

  String formatTime(DateTime? time) {
    if (time != null) {
      String dateString = DateFormat('d/M/y').format(time);
      return dateString;
    }
    return 'n/a';
  }
}
