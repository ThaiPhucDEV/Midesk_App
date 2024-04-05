import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/chartScreen/chart_screen.dart';
import 'package:flutter/material.dart';

class PieChartItem extends StatefulWidget {
  PieChartItem({super.key, required this.title, required this.dataPieChart});
  String title;
  List<DataPieChart> dataPieChart;

  @override
  State<PieChartItem> createState() => _PieChartItemState();
}

class _PieChartItemState extends State<PieChartItem> {
  int touchedIndex = -1;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Column(
        children: [
          Row(children: [Text(widget.title, style: TextStyle(fontWeight: FontWeight.bold))]),
          Container(
            padding: EdgeInsets.only(top: 10),
            constraints: BoxConstraints(maxHeight: 130.0),
            child: PieChart(PieChartData(
                pieTouchData: PieTouchData(touchCallback: (FlTouchEvent event, pieTouchResponse) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        pieTouchResponse == null ||
                        pieTouchResponse.touchedSection == null) {
                      touchedIndex = -1;
                      return;
                    }
                    touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                  });
                }),
                sections: showingSections())),
          ),
          for (var i in widget.dataPieChart)
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              Container(color: i.color.HexToColor(), height: 14.0, width: 14.0),
              Container(
                  padding: const EdgeInsets.only(left: 5.0, bottom: 2.0),
                  width: 130.0,
                  child: Text('${i.title} ', textAlign: TextAlign.start))
            ]),
          const SizedBox(height: 18),
          const Divider(color: Colors.grey),
        ],
      ),
    );
  }

  List<PieChartSectionData> showingSections() {
    return widget.dataPieChart.map((i) {
      int idx = widget.dataPieChart.indexOf(i);
      final isTouched = idx == touchedIndex;
      final fontSize = isTouched ? 14.0 : 14.0;
      final radius = isTouched ? 55.0 : 60.0;
      const shadows = [Shadow(color: Colors.black, blurRadius: 2)];

      return PieChartSectionData(
        color: '${i.color}'.HexToColor(),
        value: double.parse(i.value),
        title: i.value,
        // showTitle: !true,
        radius: radius,
        titleStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: const Color(0xffffffff),
          shadows: shadows,
        ),
        badgePositionPercentageOffset: .98,
      );
    }).toList();
  }
}
