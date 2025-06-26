import 'dart:developer';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

import 'package:midesk/model/user/user_locator.dart';
import 'package:midesk/utils/accessories/size/scale_size.dart';

import '../../../../../bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import '../../../../../lang/l10n/language_constant.dart';
import '../../../../../model/home/ticket/ticket/event_ticket.dart';
import '../../../../../model/home/ticket/ticket/item_event.dart';
import '../../../../../utils/accessories/style/HexColor.dart';
import '../../../../../utils/common.dart';
import '../../../../../utils/components/widgets/widget_emptydata.dart';
import '../../../../../utils/date_common.dart';
import 'elementEvent.dart';

class ListEventTicket extends StatefulWidget {
  const ListEventTicket({
    Key? key,
    required this.assignTeam,
    required this.assignAgent,
  }) : super(key: key);
  final int assignTeam;

  final int assignAgent;
  @override
  State<ListEventTicket> createState() => _ListEventTicketState();
}

class _ListEventTicketState extends State<ListEventTicket> {
  late TicketDetailCubit cubit;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    cubit = context.read<TicketDetailCubit>();
    // cubit.fetchListEvent('idTicket');
  }

  List<TagEvent> dataEvent = [];

  int select = 0;
  changeSelect(int index) {
    setState(() {
      select = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocConsumer<TicketDetailCubit, TicketDetailState>(
        listener: (context, state) {
          if (state.ticketStatus == StatusDetail.deleteSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(translation(context).deletedSuccess),
                behavior: SnackBarBehavior.floating,
                backgroundColor: kThemeApp));
          }
          if (state.ticketStatus == StatusDetail.deleteFail) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(translation(context).deletedFail),
                behavior: SnackBarBehavior.floating,
                backgroundColor: kThemeApp));
          }
        },
        builder: (context, state) {
          dataEvent = [
            TagEvent(
                title: translation(context).getAllEvents,
                value: state.events.totalEvent.total,
                index: 0),
            TagEvent(
                title: translation(context).upcoming,
                value: state.events.totalEvent.totalOpen,
                index: 1),
            TagEvent(
                title: translation(context).overdueCanceled,
                value: state.events.totalEvent.totalClose,
                index: 2)
          ];
          return SizedBox(
              child: (!state.isModeAddEvent)
                  ? Column(children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(translation(context).listEvent,
                                    style: const TextStyle(
                                        fontSize: 18.0,
                                        fontWeight: FontWeight.w600)),
                                const SizedBox(height: 4.0),
                                DefaultTextStyle(
                                    style: const TextStyle(
                                        fontSize: 11, color: Colors.black),
                                    child: SizedBox(
                                        height: 18,
                                        width: SizeScreen.maxWidth * 0.65,
                                        child: ListView(
                                            scrollDirection: Axis.horizontal,
                                            children: [
                                              for (var item in dataEvent)
                                                Row(
                                                  children: [
                                                    InkWell(
                                                        child: TagEvent(
                                                            title: item.title,
                                                            value: item.value,
                                                            index: dataEvent
                                                                .indexOf(item),
                                                            isSelected: dataEvent
                                                                    .indexOf(
                                                                        item) ==
                                                                select),
                                                        onTap: () {
                                                          changeSelect(dataEvent
                                                              .indexOf(item));
                                                          cubit.fetchListEvent(
                                                              '${state.ticket.id}',
                                                              filter:
                                                                  '$select');
                                                        }),
                                                    const SizedBox(width: 6.0)
                                                  ],
                                                )
                                              // buildContainer("Tất cả", "2", select: true),
                                              // buildContainer("Sắp tới", "1"),
                                              // buildContainer("Quá hạn/Đã huỷ", "1"),
                                            ])))
                              ]),
                          OutlinedButton(
                              style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6.0),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(8.0))),
                              onPressed: () {
                                cubit.onOffModeCreateEvent(true);
                              },
                              child: Row(children: [
                                Text(
                                  translation(context).create,
                                  style: const TextStyle(color: Colors.blue),
                                ),
                                const Icon(Icons.add,
                                    color: Colors.blue, size: 18.0),
                              ]))
                        ],
                      ),
                      const Divider(color: Colors.black, thickness: 0.5),
                      (state.loadingEvent)
                          ? const CircularProgressIndicator(color: kThemeApp)
                          : Expanded(
                              child: ListView(shrinkWrap: true, children: [
                                if (state.events.eventTicket.isEmpty)
                                  Padding(
                                      padding:
                                          const EdgeInsets.only(top: 100.0),
                                      child: EmptyData()),
                                for (var element in state.events.eventTicket)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 12.0),
                                    child: Slidable(
                                        enabled:
                                            element.eventStatus == 'publish'
                                                ? true
                                                : false,
                                        endActionPane: ActionPane(
                                          extentRatio: 0.7,
                                          motion: const ScrollMotion(),
                                          children: [
                                            const SizedBox(width: 5.0),
                                            SlidableAction(
                                                onPressed: (context) async {
                                                  print(
                                                      'element-----------------: ${element}');
                                                  // setState(() {
                                                  //   showAdd = !showAdd;
                                                  // });
                                                  cubit.onOffModeCreateEvent(
                                                      true);
                                                  cubit.changeSelectEvent(
                                                      event: element);
                                                },
                                                backgroundColor:
                                                    Colors.lightGreen,
                                                foregroundColor: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(14.0),
                                                icon: Icons.edit,
                                                label:
                                                    translation(context).edit),
                                            const SizedBox(width: 5.0),
                                            SlidableAction(
                                                onPressed: (context) async {
                                                  cubit.changeSelectEvent(
                                                      event: element);
                                                  return showDialog(
                                                      context: context,
                                                      builder: (context) =>
                                                          Dialog(
                                                              shape: RoundedRectangleBorder(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              18)),
                                                              child:
                                                                  BlocProvider
                                                                      .value(
                                                                value: cubit,
                                                                child:
                                                                    alertDeleteEvent(
                                                                        element),
                                                              ))).then((data) {
                                                    cubit.changeSelectEvent();
                                                  });
                                                },
                                                backgroundColor:
                                                    Colors.redAccent,
                                                foregroundColor: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(14.0),
                                                icon: FontAwesomeIcons.xmark,
                                                label: translation(context)
                                                    .closeEvent)
                                          ],
                                        ),
                                        child: ElementEvent(item: element)),
                                  )
                              ]),
                            )
                    ])
                  : BlocProvider.value(
                      value: cubit,
                      child: BuildEventTicket(
                        event: state.selectedEvent,
                        assignAgent: widget.assignAgent,
                        assignTeam: widget.assignTeam,
                      )));
        },
      ),
    );
    // return BuildEventTicket();
  }

  Widget alertDeleteEvent(EventTicket item) {
    return BlocBuilder<TicketDetailCubit, TicketDetailState>(
      builder: (context, state) {
        return Padding(
            padding: const EdgeInsets.fromLTRB(15.0, 20.0, 15.0, 0),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(mainAxisSize: MainAxisSize.max, children: [
                const Icon(FontAwesomeIcons.trash,
                    color: Colors.red, size: 18.0),
                const SizedBox(width: 5.0),
                Text(translation(context).closeEvent,
                    style: const TextStyle(
                        fontSize: 18.0, fontWeight: FontWeight.w600))
              ]),
              const SizedBox(height: 15.0),
              RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(children: <TextSpan>[
                    TextSpan(
                        text: translation(context).alertCloseEvent,
                        style: const TextStyle(color: Colors.black)),
                    TextSpan(
                        text: "${item.eventTitle}?",
                        style: const TextStyle(
                            color: Colors.black,
                            fontSize: 16.0,
                            fontWeight: FontWeight.w500)),
                    // const TextSpan(text: " không?", style: TextStyle(color: Colors.black)),
                  ])),
              const SizedBox(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                TextButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    NewEvent event = NewEvent(
                        remindType: state.selectedEvent.remindType,
                        note: state.selectedEvent.note,
                        remindTime: state.selectedEvent.remindTime,
                        eventType: state.selectedEvent.eventType,
                        eventTitle: state.selectedEvent.eventTitle,
                        eventId: state.selectedEvent.id,
                        eventLocation: state.selectedEvent.eventLocation,
                        ticketId: state.ticket.id);
                    await cubit.createEvent(event,
                        agentId: widget.assignAgent,
                        teamId: widget.assignTeam,
                        changeState: true);
                    await cubit.fetchListEvent('${state.ticket.id}');
                  },
                  child: const Text("OK"),
                ),
                TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text(translation(context).cancel))
              ])
            ]));
      },
    );
  }
}

class TagEvent extends StatefulWidget {
  TagEvent(
      {this.title = '',
      this.index = 0,
      this.value = '',
      this.isSelected = false,
      super.key});
  String title;
  int index;
  String value;
  bool isSelected;

  @override
  State<TagEvent> createState() => _TagEventState();
}

class _TagEventState extends State<TagEvent> {
  @override
  Widget build(BuildContext context) {
    String number = widget.value == '' ? '0' : widget.value;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(width: 0.5),
          color: widget.isSelected ? Colors.grey[350] : null),
      child: Text("${widget.title}($number)"),
    );
  }
}

class BuildEventTicket extends StatefulWidget {
  BuildEventTicket(
      {super.key,
      required this.event,
      required this.assignTeam,
      required this.assignAgent});
  EventTicket event;
  final int assignTeam;

  final int assignAgent;
  @override
  State<BuildEventTicket> createState() => _BuildEventTicketState();
}

class _BuildEventTicketState extends State<BuildEventTicket> {
  late TicketDetailCubit cubit;
  DateTime? timePicker;
  TimeOfDay? timeOfday;
  String? selectPL;
  String? selectProcessingUnit;
  String? selectHandler;

  String? selectNN;
  bool isFirstTapSubmit = true;
  final controllerTime = TextEditingController();
  final controllerSubject = TextEditingController();
  final controllerNote = TextEditingController();
  final controllerLocation = TextEditingController();
  DateTime selectedDate = DateTime.now();
  late bool isUpdate;
  late String textButton;

  @override
  void initState() {
    // TODO: implement initState
    cubit = context.read<TicketDetailCubit>();
    initData();

    super.initState();
    isUpdate = widget.event.id == -1; //if isUpdate = false , have data
    log('update widget $isUpdate');
  }

  initData() {
    final user = UserLocator().getDataUser();
    print('UserLocator: $user');
  }

  String transDropTime(String title) {
    if (title == 'Một lần') {
      return translation(context).once;
    }
    return '';
  }

  getTitle(String title) {
    switch (title) {
      case '\tTạo sự kiện':
        return translation(context).createEvent;
      case '\tCập nhật sự kiện':
        return translation(context).updateEvent;
    }
  }

  final _formkey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TicketDetailCubit, TicketDetailState>(
      builder: (context, state) {
        if (!isUpdate) {
          //init value for update
          controllerSubject.text = state.selectedEvent.eventTitle;
          controllerLocation.text = state.selectedEvent.eventLocation;
          controllerNote.text = state.selectedEvent.note;
          try {
            controllerTime.text =
                DateCommon.convertDMYHm(state.selectedEvent.remindTime);
          } catch (e) {
            var now = DateTime.now();
            controllerTime.text = DateCommon.convertDMYHm("$now");
          }
          List<String> listId =
              state.eventForms.map((e) => e['id'].toString()).toList();

          if (listId.contains(state.selectedEvent.eventType)) {
            selectPL = state.selectedEvent.eventType;
          }

          /* List<String> listProcessingId = state.eventProcessingUnit
              .map((e) => e['team_id'].toString())
              .toList();

             if (listProcessingId
              .contains('${state.selectedEvent.eventAssignTeam}')) {
            selectProcessingUnit =
                state.selectedEvent.eventAssignTeam.toString();
            if (selectProcessingUnit != null) {
              cubit.getHandler(id: int.parse(selectProcessingUnit!)).then(
                (value) {
                  selectHandler =
                      state.selectedEvent.eventAssignAgent.toString();
                },
              );
            }
          } */
          selectNN = 'Một lần';
          textButton = translation(context).update;
        } else {
          textButton = translation(context).submit;
        }
        return Stack(
          children: [
            StatefulBuilder(
                builder: (context, setState) => Column(
                      children: [
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: SizedBox()),
                              Expanded(
                                flex: 2,
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.settings_suggest_sharp,
                                          color: Colors.grey),
                                      Text(
                                          isUpdate
                                              ? getTitle("\tTạo sự kiện")
                                              : getTitle("\tCập nhật sự kiện"),
                                          style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                              ),
                              Expanded(
                                  child: Align(
                                      alignment: Alignment.centerRight,
                                      child: InkWell(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          onTap: () {
                                            cubit.onOffModeCreateEvent(false);
                                            cubit.changeSelectEvent();
                                          },
                                          child: const Padding(
                                              padding: EdgeInsets.all(8.0),
                                              child: Icon(
                                                  Icons.highlight_remove_sharp,
                                                  color: Colors.red)))))
                            ]),
                        const Divider(color: Colors.black, thickness: 0.5),
                        Expanded(
                          child: Form(
                            key: _formkey,
                            child: ListView(children: [
                              buildRowTextField(
                                  title: translation(context).subject,
                                  controller: controllerSubject),
                              Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8.0),
                                  child: Row(children: [
                                    Expanded(
                                        child: Row(children: [
                                      Text(translation(context).type,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600)),
                                      const Text("*",
                                          style: TextStyle(
                                              color: Colors.red,
                                              fontWeight: FontWeight.w600))
                                    ])),
                                    Expanded(
                                        flex: 3,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            DropdownButton2<String>(
                                                underline: const SizedBox(),
                                                // dropdownWidth: 150,
                                                isExpanded: true,
                                                buttonStyleData:
                                                    ButtonStyleData(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          left: 8),
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                    border: Border.all(
                                                        width: 0.5,
                                                        color: Colors.black87),
                                                  ),
                                                ),
                                                dropdownStyleData:
                                                    DropdownStyleData(
                                                  maxHeight: 150,
                                                  width: 250,
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                  ),
                                                ),
                                                hint: Text(selectPL ??
                                                    translation(context)
                                                        .choose),
                                                items: state.eventForms
                                                    .map((value) {
                                                  return DropdownMenuItem<
                                                          String>(
                                                      value: "${value['id']}",
                                                      child: Text(
                                                          value['etype_name']));
                                                }).toList(),
                                                onChanged: (value) {
                                                  setState(() {
                                                    selectPL = value;
                                                  });
                                                  log('onChanged dropdown $selectPL $isFirstTapSubmit');
                                                },
                                                value: selectPL),
                                            if (selectPL == null &&
                                                isFirstTapSubmit == false)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 8.0, left: 8.0),
                                                child: Text(
                                                    "*${translation(context).alertEmpty}",
                                                    style: const TextStyle(
                                                        color: Colors.red,
                                                        fontSize: 12)),
                                              )
                                          ],
                                        ))
                                  ])),
                              buildRowTextField(
                                  title: translation(context).note,
                                  controller: controllerNote),
                              buildRowTextField(
                                  title: translation(context).location,
                                  controller: controllerLocation),
                              Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8.0),
                                  child: Row(children: [
                                    Expanded(
                                        child: Column(
                                            crossAxisAlignment: CrossAxisAlignment
                                                .start, // mainAxisSize: MainAxisSize.min,
                                            children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                  child: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              top: 16.0),
                                                      child: Row(children: [
                                                        Text(
                                                            translation(context)
                                                                .time,
                                                            style: const TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600)),
                                                        const Text("*",
                                                            style: TextStyle(
                                                                color:
                                                                    Colors.red,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600))
                                                      ]))),
                                              Expanded(
                                                flex: 3,
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    TextFormField(
                                                      controller:
                                                          controllerTime,
                                                      readOnly: true,
                                                      onTap: () async {
                                                        log("controllerTime ${controllerTime.text}");
                                                        DateFormat dateFormat =
                                                            DateFormat(
                                                                'yyyy-MM-dd');
                                                        timePicker =
                                                            await showDatePicker(
                                                                context:
                                                                    context,
                                                                initialDate:
                                                                    DateTime
                                                                        .now(),
                                                                firstDate:
                                                                    DateTime
                                                                        .now(),
                                                                lastDate:
                                                                    DateTime(
                                                                        2030));

                                                        if (timePicker !=
                                                                null &&
                                                            timePicker !=
                                                                selectedDate) {
                                                          setState(() {
                                                            selectedDate =
                                                                timePicker!;
                                                            // controllerTime.text = "${"${selectedDate.toLocal()}".split(' ')[0]}${timeOfday!.hour} ${timeOfday!.minute}";
                                                          });
                                                        }
                                                        if (context.mounted) {
                                                          TimeOfDay? picked =
                                                              await showTimePicker(
                                                                  context:
                                                                      context,
                                                                  initialTime:
                                                                      TimeOfDay
                                                                          .now(),
                                                                  builder: (BuildContext
                                                                          context,
                                                                      Widget?
                                                                          child) {
                                                                    return MediaQuery(
                                                                        data: MediaQuery.of(context).copyWith(
                                                                            alwaysUse24HourFormat:
                                                                                true),
                                                                        child:
                                                                            child!);
                                                                  });
                                                          if (picked != null) {
                                                            setState(() {
                                                              timeOfday =
                                                                  picked;
                                                              TimeOfDay timeOfDay = TimeOfDay(
                                                                  hour:
                                                                      timeOfday!
                                                                          .hour,
                                                                  minute:
                                                                      timeOfday!
                                                                          .minute);
                                                              DateTime
                                                                  dateTime =
                                                                  DateTime(
                                                                      0,
                                                                      0,
                                                                      0,
                                                                      timeOfDay
                                                                          .hour,
                                                                      timeOfDay
                                                                              .minute +
                                                                          1);
                                                              String
                                                                  formattedTime =
                                                                  DateFormat
                                                                          .Hms()
                                                                      .format(
                                                                          dateTime);
                                                              controllerTime
                                                                      .text =
                                                                  "${dateFormat.format(selectedDate)} $formattedTime"; //$formattedTime";
                                                              log("time: ${controllerTime.text}");
                                                            });
                                                          }
                                                        }
                                                      },
                                                      decoration:
                                                          InputDecoration(
                                                        contentPadding:
                                                            const EdgeInsets
                                                                .only(
                                                                left: 8.0),
                                                        enabledBorder:
                                                            OutlineInputBorder(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            12),
                                                                // width: 0.0 produces a thin "hairline" border
                                                                borderSide: const BorderSide(
                                                                    color: Colors
                                                                        .grey)),
                                                        focusedBorder:
                                                            OutlineInputBorder(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            12),
                                                                // width: 0.0 produces a thin "hairline" border
                                                                borderSide: const BorderSide(
                                                                    color: Colors
                                                                        .grey)),
                                                        hintText: translation(
                                                                context)
                                                            .selectDateAndTime,
                                                        hintStyle:
                                                            const TextStyle(
                                                                color: kCFCFCF),
                                                      ),
                                                    ),
                                                    if (controllerTime.text ==
                                                            '' &&
                                                        isFirstTapSubmit ==
                                                            false)
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .only(
                                                                top: 8.0,
                                                                left: 8.0),
                                                        child: Text(
                                                            "*${translation(context).alertEmpty}",
                                                            style:
                                                                const TextStyle(
                                                                    color: Colors
                                                                        .red,
                                                                    fontSize:
                                                                        12)),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ]))
                                  ])),
                              const SizedBox(height: 8.0),
                              Row(children: [
                                Expanded(child: SizedBox(height: 18.0)),
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CustomDropdownButton(
                                        height: 48,
                                        hint: translation(context).remindType,
                                        width: double.infinity,
                                        borderRadius: 8,
                                        items: ["Một lần"],
                                        selectedValue: selectNN,
                                        onChanged: (value) {
                                          setState(() {
                                            selectNN = value;
                                          });
                                        },
                                      ),
                                      if (selectNN == null &&
                                          isFirstTapSubmit == false)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              top: 6.0, left: 8.0),
                                          child: Text(
                                              "*${translation(context).alertEmpty}",
                                              style: const TextStyle(
                                                  color: Colors.red,
                                                  fontSize: 12)),
                                        ),
                                    ],
                                  ),
                                ),
                              ]),
                              // Processing Unit

                              /* Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8.0),
                                  child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Expanded(
                                          flex: 1,
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Flexible(
                                                child: Text.rich(
                                                  TextSpan(
                                                    children: [
                                                      TextSpan(
                                                        text:
                                                            translation(context)
                                                                .processingUnit,
                                                        style: const TextStyle(
                                                            fontWeight:
                                                                FontWeight
                                                                    .w600),
                                                      ),
                                                      const TextSpan(
                                                        text: ' *',
                                                        style: TextStyle(
                                                          color: Colors.red,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  softWrap: true,
                                                ),
                                              )
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                            flex: 3,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                DropdownButton2<String>(
                                                    underline: const SizedBox(),
                                                    // dropdownWidth: 150,
                                                    isExpanded: true,
                                                    buttonStyleData:
                                                        ButtonStyleData(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              left: 8),
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(12),
                                                        border: Border.all(
                                                            width: 0.5,
                                                            color:
                                                                Colors.black87),
                                                      ),
                                                    ),
                                                    dropdownStyleData:
                                                        DropdownStyleData(
                                                      maxHeight: 150,
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(12),
                                                      ),
                                                    ),
                                                    hint: Text(
                                                        selectProcessingUnit ??
                                                            translation(context)
                                                                .processingUnit),
                                                    items: state
                                                        .eventProcessingUnit
                                                        .map((value) {
                                                      return DropdownMenuItem<
                                                              String>(
                                                          value:
                                                              "${value['team_id']}",
                                                          child: Text(value[
                                                              'team_name']));
                                                    }).toList(),
                                                    onChanged: (value) {
                                                      setState(() {
                                                        selectProcessingUnit =
                                                            value;
                                                      });
                                                      if (selectProcessingUnit !=
                                                          null) {
                                                       /*  cubit.getHandler(
                                                            id: int.parse(
                                                                selectProcessingUnit!)); */
                                                      }

                                                      log('onChanged dropdown $selectProcessingUnit $isFirstTapSubmit');
                                                    },
                                                    value:
                                                        selectProcessingUnit),
                                                if (selectProcessingUnit ==
                                                        null &&
                                                    isFirstTapSubmit == false)
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            top: 8.0,
                                                            left: 8.0),
                                                    child: Text(
                                                        "*${translation(context).alertEmpty}",
                                                        style: const TextStyle(
                                                            color: Colors.red,
                                                            fontSize: 12)),
                                                  )
                                              ],
                                            ))
                                      ])), */
                              //  const SizedBox(height: 10.0),
// Handler
                              /* if (selectProcessingUnit != null)
                                Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8.0),
                                    child: Row(children: [
                                      Expanded(
                                          child: Row(children: [
                                        Text(translation(context).handler,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w600)),
                                        const Text("*",
                                            style: TextStyle(
                                                color: Colors.red,
                                                fontWeight: FontWeight.w600))
                                      ])),
                                      Expanded(
                                          flex: 3,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              DropdownButton2<String>(
                                                  underline: const SizedBox(),
                                                  // dropdownWidth: 150,
                                                  isExpanded: true,
                                                  buttonStyleData:
                                                      ButtonStyleData(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            left: 8),
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                      border: Border.all(
                                                          width: 0.5,
                                                          color:
                                                              Colors.black87),
                                                    ),
                                                  ),
                                                  dropdownStyleData:
                                                      DropdownStyleData(
                                                    maxHeight: 150,
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                    ),
                                                  ),
                                                  hint: Text(selectHandler ??
                                                      translation(context)
                                                          .handler),
                                                  items: state.eventHandler
                                                      .map((value) {
                                                    return DropdownMenuItem<
                                                            String>(
                                                        value: "${value['id']}",
                                                        child: Text(
                                                            value['fullname']));
                                                  }).toList(),
                                                  onChanged: (value) {
                                                    setState(() {
                                                      selectHandler = value;
                                                    });
                                                    log('onChanged dropdown $selectHandler $isFirstTapSubmit');
                                                  },
                                                  value: selectHandler),
                                              if (selectHandler == null &&
                                                  isFirstTapSubmit == false)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 8.0, left: 8.0),
                                                  child: Text(
                                                      "*${translation(context).alertEmpty}",
                                                      style: const TextStyle(
                                                          color: Colors.red,
                                                          fontSize: 12)),
                                                ),
                                            ],
                                          ))
                                    ])), */

                              //   const SizedBox(height: 10.0),

                              const SizedBox(height: 20.0),
                              Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 50),
                                  child: SizedBox(
                                    height: 40.0,
                                    child: OutlinedButton(
                                        style: ButtonStyle(
                                            backgroundColor:
                                                const MaterialStatePropertyAll(
                                                    kThemeApp),
                                            shape: MaterialStateProperty.all(
                                                RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20.0),
                                            ))),
                                        child: Text(
                                          textButton,
                                          // translation(context).submit.toUpperCase(),
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600),
                                        ),
                                        onPressed: () async {
                                          setState(
                                              () => isFirstTapSubmit = false);
                                          if (_formkey.currentState!
                                              .validate()) {
                                            if (controllerTime.text == '' &&
                                                isFirstTapSubmit == false) {
                                              return;
                                            }
                                            if (selectNN == null &&
                                                isFirstTapSubmit == false) {
                                              return;
                                            }
                                            // Navigator.pop(context);
                                            // Navigator.pop(context);

                                            if (textButton ==
                                                translation(context).submit) {
                                              NewEvent newEvent = NewEvent(
                                                  ticketId: state.ticket.id,
                                                  eventLocation:
                                                      controllerLocation.text,
                                                  assignAgent: selectHandler,
                                                  assignTeam:
                                                      selectProcessingUnit,
                                                  eventTitle:
                                                      controllerSubject.text,
                                                  eventType: selectPL,
                                                  note: controllerNote.text,
                                                  remindTime:
                                                      controllerTime.text,
                                                  remindType: 'date');
                                              cubit.createEvent(newEvent,
                                                  agentId: widget.assignAgent,
                                                  teamId: widget.assignTeam);
                                            } else {
                                              NewEvent newEvent = NewEvent(
                                                  ticketId: state.ticket.id,
                                                  assignAgent: selectHandler,
                                                  assignTeam:
                                                      selectProcessingUnit,
                                                  eventLocation:
                                                      controllerLocation.text,
                                                  eventTitle:
                                                      controllerSubject.text,
                                                  eventType: selectPL,
                                                  note: controllerNote.text,
                                                  remindTime:
                                                      controllerTime.text,
                                                  remindType: 'date',
                                                  eventId:
                                                      state.selectedEvent.id);
                                              cubit.createEvent(newEvent,
                                                  agentId: widget.assignAgent,
                                                  teamId: widget.assignTeam,
                                                  update: true);
                                              print(
                                                  "update"); // cubit.updateEvent(newEvent);
                                            }
                                            cubit.fetchEventForm();
                                            cubit.changeSelectEvent();

                                            await cubit
                                                .onOffModeCreateEvent(false);
                                            await Future.delayed(
                                                const Duration(
                                                    milliseconds: 600), () {
                                              cubit.fetchListEvent(
                                                  "${state.ticket.id}");
                                            });
                                          }
                                        }),
                                  ))
                            ]),
                          ),
                        ),
                      ],
                    )),
            // Positioned(
            //     top: -2,
            //     right: -2,
            //     child:
            //     // IconButton(
            //     //     onPressed: () {
            //     //       Navigator.pop(context);
            //     //     },
            //     //     icon: const Icon(
            //     //       Icons.highlight_remove,
            //     //       color: Colors.red,
            //     //     )),
            //     )
          ],
        );
      },
    );
  }

  Widget buildRowTextField(
      {required String title, required TextEditingController controller}) {
    var styleBorder = OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.grey));
    String dotRed = title.contains(translation(context).location) ? '' : '*';
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
              child: Row(children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(dotRed,
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.w600))
          ])),
          Expanded(
            flex: 3,
            child: TextFormField(
              maxLines: 3,
              minLines: 1,
              keyboardType: TextInputType.multiline,
              controller: controller,
              validator: (value) {
                if (title != translation(context).location) {
                  if (value!.isEmpty) {
                    return "*${translation(context).alertEmpty}";
                  }
                }
                return null;
              },
              onFieldSubmitted: (value) => print('$value'),
              onChanged: (value) => print('$value'),
              decoration: InputDecoration(
                  contentPadding: const EdgeInsets.all(8.0),
                  enabledBorder: styleBorder,
                  focusedBorder: styleBorder,
                  hintText: title,
                  hintStyle: const TextStyle(color: kCFCFCF),
                  focusedErrorBorder: styleBorder,
                  errorBorder: styleBorder),
            ),
            // child: TextFormField(
            //   controller: controller,
            //   onFieldSubmitted: (value) {
            //     print('valuee $value');
            //   },
            //   maxLines: 3,
            //   minLines: 1,
            //   decoration: InputDecoration(hintText: title),
            // ),
          )
        ],
      ),
    );
  }
}
