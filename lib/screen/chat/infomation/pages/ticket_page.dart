import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:midesk/libs/widgets/lib/form_array_item.dart';
import 'package:midesk/libs/widgets/lib/src/check/checkbox.dart';
import 'package:midesk/libs/widgets/lib/src/check/switch.dart';
import 'package:midesk/libs/widgets/lib/src/custom_form_field.dart';
import 'package:midesk/libs/widgets/lib/src/date_time/calendar.dart';
import 'package:midesk/libs/widgets/lib/src/date_time/date_picker.dart';
import 'package:midesk/libs/widgets/lib/src/date_time/date_range_picker.dart';
import 'package:midesk/libs/widgets/lib/src/date_time/time_picker.dart';
import 'package:midesk/libs/widgets/lib/src/form.dart';
import 'package:midesk/libs/widgets/lib/src/form_array.dart';
import 'package:midesk/libs/widgets/lib/src/form_section.dart';
import 'package:midesk/libs/widgets/lib/src/options/autocomplete.dart';
import 'package:midesk/libs/widgets/lib/src/options/choice_chips.dart';
import 'package:midesk/libs/widgets/lib/src/options/dropdown.dart';
import 'package:midesk/libs/widgets/lib/src/options/input_chips.dart';
import 'package:midesk/libs/widgets/lib/src/options/radio_group.dart';
import 'package:midesk/libs/widgets/lib/src/options/segmented_control.dart';
import 'package:midesk/libs/widgets/lib/src/slider/range_slider.dart';
import 'package:midesk/libs/widgets/lib/src/slider/slider.dart';
import 'package:midesk/libs/widgets/lib/src/text/text_field.dart';
import 'package:midesk/libs/widgets/lib/src/validators.dart';

import '../../../../utils/app_string.dart';

class TicketPage extends StatefulWidget {
  @override
  _TicketPageState createState() => _TicketPageState();
}

class _TicketPageState extends State<TicketPage> {
  final formKey = GlobalKey<FormState>();
  TextEditingController textarea = TextEditingController();
  @override
  Widget build(BuildContext context) {
    switch (Theme.of(context).platform) {
      case TargetPlatform.iOS:
        return Scaffold(
          appBar: AppBar(
            title: const Text(AppString.textCreateTicket),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [Text('data')],
                ),
              ),
            ),
          ),
        );

      case TargetPlatform.android:
      default:
        return Scaffold(
          appBar: AppBar(
            title: const Text(AppString.textCreateTicket),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    Container(
                      child: Text('data'),
                      height: 100,
                    )
                  ],
                ),
              ),
            ),
          ),
        );
    }
  }
}
