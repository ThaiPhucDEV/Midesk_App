import 'package:flutter/material.dart';
import 'package:midesk/lang/l10n/language_constant.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/chartScreen/sample-view.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';

/// Chart import
import 'package:syncfusion_flutter_charts/charts.dart';

import '../../../../../utils/components/widgets/widget_emptydata.dart';

/// Local imports

/// Renders the doughnut chart with legend
class LegendDefault extends SampleView {
  /// Creates the doughnut chart with legend
  LegendDefault({super.key, super.listColor, super.listData, super.title});

  @override
  LegendDefaultState createState() => LegendDefaultState();
}

class LegendDefaultState extends SampleViewState {
  LegendDefaultState();
  bool _shouldAlwaysShowScrollbar = false;
  late String _selectedMode;
  List<String>? _modeList;
  late LegendItemOverflowMode _overflowMode;
  late String _selectedPosition;
  List<String>? _positionList;
  late LegendPosition _position;
  // late ChartCubit cubit;
  @override
  void initState() {
    _selectedMode = 'wrap';
    _modeList = <String>['wrap', 'none', 'scroll'].toList();
    _position = LegendPosition.auto;
    _selectedPosition = 'auto';
    _positionList = <String>['auto', 'bottom', 'left', 'right', 'top'].toList();
    _overflowMode = LegendItemOverflowMode.wrap;
    super.initState();
    // cubit = context.read<ChartCubit>();
    // cubit.getDataChart();
  }

  @override
  Widget build(BuildContext context) {
    return _buildLegendDefaultChart();
  }

  List<Color> convertColor() {
    List<String> listColor = widget.listColor;
    List<Color> outPut = [];
    for (var item in listColor) {
      outPut.add(item.HexToColor());
    }
    return outPut;
  }

  ///Get the default circular series with legend
  _buildLegendDefaultChart() {
    if (widget.listData.every((e) => e.y == 0.0) == true) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: Text(widget.title, style: TextStyle(color: Colors.black, fontSize: 15)),
        ),
        Padding(padding: const EdgeInsets.only(bottom: 20, top: 30.0), child: EmptyData())
      ]);
    }
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: widget.title.contains('${translation(context).chartChannel}:') ? 380.0 : double.infinity,
      ),
      child: SfCircularChart(
        // backgroundColor: Colors.white,
        title: ChartTitle(
            text: isCardView ? widget.title : 'Chart', alignment: ChartAlignment.near, textStyle: TextStyle(color: Colors.black, fontSize: 13)),
        legend: Legend(
          position: _position,
          isVisible: true,
          overflowMode: _overflowMode,
          shouldAlwaysShowScrollbar: _shouldAlwaysShowScrollbar,
        ),
        series: _getLegendDefaultSeries(),
        palette: convertColor(),
        tooltipBehavior: TooltipBehavior(enable: true, color: Colors.black54),
      ),
    );
  }

  ///Get the default circular series
  List<DoughnutSeries<ChartSampleData, String>> _getLegendDefaultSeries() {
    return <DoughnutSeries<ChartSampleData, String>>[
      DoughnutSeries<ChartSampleData, String>(
          dataSource: [for (var item in widget.listData) ChartSampleData(x: item.x, y: item.y)],
          xValueMapper: (ChartSampleData data, _) => "${data.x}",
          yValueMapper: (ChartSampleData data, _) => data.y,
          startAngle: 0,
          endAngle: 0,
          radius: '70%',
          innerRadius: '55%',
          dataLabelSettings: const DataLabelSettings(isVisible: true, labelPosition: ChartDataLabelPosition.outside)),
    ];
  }
}
