import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:midesk/accessories/style/HexColor.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/chartScreen/chart_screen.dart';
import 'package:flutter/material.dart';

import '../../../../../lang/l10n/language_constant.dart';
import 'chartt.dart';

class PieChartItem extends StatefulWidget {
  PieChartItem({super.key, required this.title, required this.isHidden, required this.dataPieChart});
  String title;
  List<DataPieChart> dataPieChart;
  bool isHidden;

  @override
  State<PieChartItem> createState() => _PieChartItemState();
}

class _PieChartItemState extends State<PieChartItem> {
  int touchedIndex = -1;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
      child: Column(children: [
        Row(children: [Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold))]),
        const SizedBox(height: 10.0),
        // (widget.dataPieChart[0].value == '0' && widget.dataPieChart[1].value == '0')
        //     ? const SizedBox(
        //         // width: 20,
        //         height: 20,
        //         child: Text('Chưa có dữ liệu', style: TextStyle(color: Colors.grey)))
        //     :
        widget.isHidden
            ? const Center(
                child: Text(
                'Chưa có dữ liệu ! ',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ))
            : Container(
                padding: const EdgeInsets.only(top: 10),
                constraints: const BoxConstraints.expand(height: 150.0, width: 150),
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
        const SizedBox(height: 20.0),
        Wrap(children: [
          for (var i in widget.dataPieChart)
            Padding(
              padding: const EdgeInsets.only(
                top: 4.0,
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  height: 14.0,
                  width: 14.0,
                  decoration: BoxDecoration(color: i.color.HexToColor(), borderRadius: BorderRadius.circular(12)),
                ),
                Container(
                    padding: const EdgeInsets.only(left: 5.0, bottom: 2.0, right: 20),
                    child: Text(getNameChart('${i.title}'), textAlign: TextAlign.start))
              ]),
            )
        ]),
        const SizedBox(height: 18),
        const Divider(color: Colors.grey),
      ]),
    );
  }

  String getNameChart(String name) {
    switch (name) {
      case "Đạt SLA":
        return translation(context).passSLA;
      case 'Không đạt SLA':
        return translation(context).failSLA;
      default:
        return name;
    }
  }

  showingSections() {
    return widget.dataPieChart.map((i) {
      int idx = widget.dataPieChart.indexOf(i);

      final isTouched = idx == touchedIndex;
      final fontSize = isTouched ? 12.0 : 12.0;
      final radius = isTouched ? 38.0 : 35.0;
      const shadows = [Shadow(color: Colors.black, blurRadius: 1.0)];

      return PieChartSectionData(
        color: i.color.HexToColor(),
        value: double.parse(i.value),
        title: "${i.value}%",
        //showTitle: !true,
        radius: radius,
        titleStyle: TextStyle(
          fontSize: isTouched ? 11.0 : 9.0,
          // color: Color(0xffffffff),
          shadows: shadows,
        ),
        badgePositionPercentageOffset: .98,
      );
    }).toList();
  }
}
