import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/chartScreen/sample-view.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';

/// Chart import
import 'package:syncfusion_flutter_charts/charts.dart';

import '../../../../../bloc/chart/chart_cubit.dart';

/// Local imports

/// Renders the doughnut chart with legend
class LegendDefault extends SampleView {
  /// Creates the doughnut chart with legend
  LegendDefault({super.key, this.listColor = const [], this.listData = const []});
  List<String> listColor = [];
  List<ChartSampleData> listData = [];
  List<String> get colors => listColor;
  List<ChartSampleData> get datas => listData;
  @override
  _LegendDefaultState createState() => _LegendDefaultState();
}

class _LegendDefaultState extends SampleViewState {
  _LegendDefaultState();
  bool _shouldAlwaysShowScrollbar = false;
  late String _selectedMode;
  List<String>? _modeList;
  late LegendItemOverflowMode _overflowMode;
  late String _selectedPosition;
  List<String>? _positionList;
  late LegendPosition _position;
  late ChartCubit cubit;
  @override
  void initState() {
    _selectedMode = 'wrap';
    _modeList = <String>['wrap', 'none', 'scroll'].toList();
    _position = LegendPosition.auto;
    _selectedPosition = 'auto';
    _positionList = <String>['auto', 'bottom', 'left', 'right', 'top'].toList();
    _overflowMode = LegendItemOverflowMode.wrap;
    super.initState();
    cubit = context.read<ChartCubit>();
    cubit.getDataChart();
  }

  @override
  Widget build(BuildContext context) {
    return _buildLegendDefaultChart();
  }

  List<Color> convertColor() {
    List<Color> outPuts = [];
    for (var item in LegendDefault().listColor) {
      outPuts.add(item.HexToColor());
    }
    return outPuts;
  }

  ///Get the default circular series with legend
  SfCircularChart _buildLegendDefaultChart() {
    return SfCircularChart(
      title: ChartTitle(text: isCardView ? '' : 'Electricity sectors'),
      // legend: Legend(position: _position, isVisible: true, overflowMode: _overflowMode, shouldAlwaysShowScrollbar: _shouldAlwaysShowScrollbar),
      series: _getLegendDefaultSeries(), palette: convertColor(),
      tooltipBehavior: TooltipBehavior(enable: true),
    );
  }

  ///Get the default circular series
  List<DoughnutSeries<ChartSampleData, String>> _getLegendDefaultSeries() {
    return <DoughnutSeries<ChartSampleData, String>>[
      DoughnutSeries<ChartSampleData, String>(
          dataSource:
              // [
              //
              //   ChartSampleData(x: 'Large Hydro', y: 12.7),
              //   ChartSampleData(x: 'Diesel', y: 0.2),
              // ],
              LegendDefault().datas,
          xValueMapper: (ChartSampleData data, _) => data.x as String,
          yValueMapper: (ChartSampleData data, _) => data.y,
          startAngle: 90,
          endAngle: 90,
          dataLabelSettings: const DataLabelSettings(isVisible: true, labelPosition: ChartDataLabelPosition.outside)),
    ];
  }

  @override
  Widget buildSettings(BuildContext context) {
    return StatefulBuilder(builder: (BuildContext context, StateSetter stateSetter) {
      return ListView(shrinkWrap: true, children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
                flex: 14,
                child: Column(children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Flexible(
                        child: Text('Position',
                            softWrap: false,
                            style: TextStyle(
                              fontSize: 16,
                              color: model.textColor,
                            )),
                      ),
                      Flexible(
                        child: SizedBox(
                            width: 80,
                            child: DropdownButton<String>(
                                dropdownColor: model.drawerBackgroundColor,
                                focusColor: Colors.transparent,
                                isExpanded: true,
                                underline: Container(color: const Color(0xFFBDBDBD), height: 1),
                                value: _selectedPosition,
                                items: _positionList!.map((String value) {
                                  return DropdownMenuItem<String>(
                                      value: (value != null) ? value : 'auto', child: Text(value, style: TextStyle(color: model.textColor)));
                                }).toList(),
                                onChanged: (dynamic value) {
                                  _onPositionTypeChange(value.toString());
                                  stateSetter(() {});
                                })),
                      )
                    ],
                  ),
                  const SizedBox(
                    height: 4,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Flexible(
                        child: Text(model.isWebFullView ? 'Overflow \nmode' : 'Overflow mode',
                            softWrap: false,
                            style: TextStyle(
                              fontSize: 16,
                              color: model.textColor,
                            )),
                      ),
                      Flexible(
                        child: SizedBox(
                          width: 80,
                          child: DropdownButton<String>(
                              dropdownColor: model.drawerBackgroundColor,
                              focusColor: Colors.transparent,
                              underline: Container(color: const Color(0xFFBDBDBD), height: 1),
                              value: _selectedMode,
                              items: _modeList!.map((String value) {
                                return DropdownMenuItem<String>(
                                    value: (value != null) ? value : 'wrap', child: Text(value, style: TextStyle(color: model.textColor)));
                              }).toList(),
                              onChanged: (dynamic value) {
                                _onModeTypeChange(value);
                                stateSetter(() {});
                              }),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(
                    height: 6,
                  ),
                  Visibility(
                    visible: _overflowMode == LegendItemOverflowMode.scroll,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Flexible(
                          child: Text('Show scrollbar \nalways',
                              softWrap: false,
                              style: TextStyle(
                                fontSize: 16,
                                color: model.textColor,
                              )),
                        ),
                        Flexible(
                          child: Container(
                              width: 90,
                              alignment: Alignment.centerLeft,
                              child: Checkbox(
                                  activeColor: model.primaryColor,
                                  value: _shouldAlwaysShowScrollbar,
                                  onChanged: (bool? value) {
                                    setState(() {
                                      _shouldAlwaysShowScrollbar = value!;
                                      stateSetter(() {});
                                    });
                                  })),
                        )
                      ],
                    ),
                  )
                ])),
            Expanded(flex: model.isMobile ? 7 : 1, child: Container()),
          ],
        ),
      ]);
    });
  }

  ///Change the legend position
  void _onPositionTypeChange(String item) {
    setState(() {
      _selectedPosition = item;
      if (_selectedPosition == 'auto') {
        _position = LegendPosition.auto;
      }
      if (_selectedPosition == 'bottom') {
        _position = LegendPosition.bottom;
      }
      if (_selectedPosition == 'right') {
        _position = LegendPosition.right;
      }
      if (_selectedPosition == 'left') {
        _position = LegendPosition.left;
      }
      if (_selectedPosition == 'top') {
        _position = LegendPosition.top;
      }
    });
  }

  ///Change the legend overflow mode
  void _onModeTypeChange(String item) {
    setState(() {
      _selectedMode = item;
      if (_selectedMode == 'wrap') {
        _overflowMode = LegendItemOverflowMode.wrap;
      }
      if (_selectedMode == 'scroll') {
        _overflowMode = LegendItemOverflowMode.scroll;
      }
      if (_selectedMode == 'none') {
        _overflowMode = LegendItemOverflowMode.none;
      }
    });
  }
}
