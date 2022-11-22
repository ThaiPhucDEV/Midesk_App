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
                  children: [
                    FastForm(
                      formKey: formKey,
                      children: _buildCupertinoForm(context),
                      onChanged: (value) {
                        // ignore: avoid_print
                        print('Form changed: ${value.toString()}');
                      },
                    ),
                  ],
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
                    FastForm(
                      formKey: formKey,
                      children: _buildForm(context),
                      onChanged: (value) {
                        // ignore: avoid_print
                        print('Form changed: ${value.toString()}');
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
    }
  }

  List<Widget> _buildForm(BuildContext context) {
    return [
      FastFormSection(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        header: const Padding(
          padding: EdgeInsets.all(12.0),
          child: Text(
            'Form Example Section',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
          ),
        ),
        children: [
          FastAutocomplete<String>(
            contentPadding: const EdgeInsets.all(18.0),
            name: 'autocomplete',
            labelText: 'Autocomplete',
            options: const ['Alaska', 'Alabama', 'Connecticut', 'Delaware'],
          ),
          FastFormArray<String>(
            name: 'form_array',
            builder: reorderableFormArrayBuilder,
            labelText: 'Form Array',
            initialValue: const ['One', 'Two', 'Three'],
            itemBuilder: (key, index, field) {
              return FastFormArrayItem(key, index, field);
            },
          ),
          FastDatePicker(
            name: 'date_picker',
            labelText: 'Date Picker',
            firstDate: DateTime(1970),
            lastDate: DateTime(2040),
          ),
          FastDateRangePicker(
            name: 'date_range_picker',
            labelText: 'Date Range Picker',
            firstDate: DateTime(1970),
            lastDate: DateTime(2040),
          ),
          const FastTimePicker(
            name: 'time_picker',
            labelText: 'Time Picker',
          ),
          const FastInputChips(
            name: 'input_chips',
            labelText: 'Input Chips',
            options: ['Angular', 'React', 'Vue', 'Svelte', 'Flutter'],
            initialValue: [
              'HTML',
              'CSS',
              'React',
              'Dart',
              'TypeScript',
              'Angular',
            ],
          ),
          FastChoiceChips(
            name: 'choice_chips',
            labelText: 'Choice Chips',
            alignment: WrapAlignment.center,
            chipPadding: const EdgeInsets.all(8.0),
            chips: [
              FastChoiceChip(
                avatar: const FlutterLogo(),
                selected: true,
                value: 'Flutter',
              ),
              FastChoiceChip(
                avatar: const Icon(Icons.android_sharp, size: 16.0),
                value: 'Android',
              ),
              FastChoiceChip(
                selected: true,
                value: 'Chrome OS',
              ),
            ],
            validator: (value) => value == null || value.isEmpty
                ? 'Please select at least one chip'
                : null,
          ),
          const FastSwitch(
            name: 'switch',
            labelText: 'Switch',
            titleText: 'This is a switch',
            contentPadding: EdgeInsets.fromLTRB(8.0, 0, 0, 0),
          ),
          FastTextField(
            name: 'text_field',
            labelText: 'Text Field',
            placeholder: 'MM/JJJJ',
            keyboardType: TextInputType.datetime,
            maxLength: 7,
            prefix: const Icon(Icons.calendar_today),
            buildCounter: inputCounterWidgetBuilder,
            inputFormatters: const [],
            validator: Validators.compose([
              Validators.required((value) => 'Field is required'),
              Validators.minLength(
                  7,
                  (value, minLength) =>
                      'Field must contain at least $minLength characters')
            ]),
          ),
          const FastDropdown<String>(
            name: 'dropdown',
            labelText: 'Dropdown Field',
            items: ['Norway', 'Sweden', 'Finland', 'Denmark', 'Iceland'],
            initialValue: 'Finland',
          ),
          FastRadioGroup<String>(
            name: 'radio_group',
            labelText: 'Radio Group Model',
            options: const [
              FastRadioOption(text: 'Option 1', value: 'option-1'),
              FastRadioOption(text: 'Option 2', value: 'option-2'),
              FastRadioOption(text: 'Option 3', value: 'option-3'),
            ],
          ),
          FastSlider(
            name: 'slider',
            labelText: 'Slider',
            helperText: 'A Slider with prefix and suffix widgets',
            min: 0,
            max: 10,
            prefixBuilder: (field) {
              final enabled = field.widget.enabled;
              return IconButton(
                icon: const Icon(Icons.volume_off),
                onPressed:
                    enabled ? () => field.didChange(field.widget.min) : null,
              );
            },
            suffixBuilder: (field) {
              final enabled = field.widget.enabled;
              return IconButton(
                icon: const Icon(Icons.volume_up),
                onPressed:
                    enabled ? () => field.didChange(field.widget.max) : null,
              );
            },
            validator: (value) => value! > 8 ? 'Volume is too high' : null,
          ),
          FastRangeSlider(
            name: 'range_slider',
            labelText: 'Range Slider',
            min: 0,
            max: 10,
            divisions: 10,
            labelsBuilder: rangeSliderLabelsBuilder,
            prefixBuilder: rangeSliderPrefixBuilder,
            suffixBuilder: rangeSliderSuffixBuilder,
          ),
          const FastCustomField(
            name: 'custom_form_field',
            labelText: 'Custom Form Field',
            helperText: "Optionally add some extras",
            title: Text('Extras'),
            options: [
              FastCustomOption(label: 'Cheese', name: 'cheese'),
              FastCustomOption(label: 'Bacon', name: 'bacon'),
            ],
          ),
          FastCalendar(
            name: 'calendar',
            labelText: 'Calendar',
            firstDate: DateTime(1970),
            lastDate: DateTime(2040),
          ),
          const FastCheckbox(
            name: 'checkbox',
            labelText: 'Checkbox',
            titleText: 'I accept',
            contentPadding: EdgeInsets.fromLTRB(12.0, 0, 0, 0),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildCupertinoForm(BuildContext context) {
    return [
      FastFormSection(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: TextField(
              controller: textarea,
              keyboardType: TextInputType.multiline,
              decoration: const InputDecoration(
                  hintText: "Title",
                  focusedBorder: OutlineInputBorder(
                      borderSide:
                          BorderSide(width: 1, color: Colors.redAccent))),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: TextField(
              controller: textarea,
              keyboardType: TextInputType.multiline,
              decoration: const InputDecoration(
                  hintText: "Content",
                  focusedBorder: OutlineInputBorder(
                      borderSide:
                          BorderSide(width: 1, color: Colors.redAccent))),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(0.0, 20.0, 0.0, 20.0),
            child: FastDropdown<String>(
              name: 'dropdown',
              labelText: 'Assigned team *',
              items: ['Norway', 'Sweden', 'Finland', 'Denmark', 'Iceland'],
              initialValue: 'Finland',
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(0.0, 20.0, 0.0, 20.0),
            child: FastDropdown<String>(
              name: 'dropdown',
              labelText: 'Assigned user',
              items: ['Norway', 'Sweden', 'Finland', 'Denmark', 'Iceland'],
              initialValue: 'Finland',
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(0.0, 20.0, 0.0, 20.0),
            child: FastDropdown<String>(
              name: 'dropdown',
              labelText: 'Priority',
              items: ['Norway', 'Sweden', 'Finland', 'Denmark', 'Iceland'],
              initialValue: 'Finland',
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(0.0, 20.0, 0.0, 20.0),
            child: FastDropdown<String>(
              name: 'dropdown',
              labelText: 'Category',
              items: ['Norway', 'Sweden', 'Finland', 'Denmark', 'Iceland'],
              initialValue: 'Finland',
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(0.0, 20.0, 0.0, 20.0),
            child: FastDropdown<String>(
              name: 'dropdown',
              labelText: 'Status',
              items: ['Norway', 'Sweden', 'Finland', 'Denmark', 'Iceland'],
              initialValue: 'Finland',
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(0.0, 20.0, 0.0, 20.0),
            child: FastDropdown<String>(
              name: 'dropdown',
              labelText: 'Macro',
              items: ['Norway', 'Sweden', 'Finland', 'Denmark', 'Iceland'],
              initialValue: 'Finland',
            ),
          ),
          SizedBox(
              width: 200,
              height: 45,
              child: ElevatedButton(
                  style: raisedButtonStyle,
                  onPressed: () {},
                  child: const Text("Create",
                      style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.w500,
                          color: Colors.white))))
        ],
      ),
    ];
  }

  final ButtonStyle raisedButtonStyle = ElevatedButton.styleFrom(
    onPrimary: Colors.black87,
    primary: const Color.fromARGB(255, 11, 147, 115),
    minimumSize: const Size(88, 36),
    padding: const EdgeInsets.symmetric(horizontal: 16),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(2)),
    ),
  );
}
