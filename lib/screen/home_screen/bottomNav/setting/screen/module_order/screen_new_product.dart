import 'package:flutter/material.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';
import '../../../../../../lang/l10n/language_constant.dart';
import '../../../../../../utils/components/text_customize.dart';
import '../../../../../../utils/custom_dropdown.dart';

class ScreenNewProduct extends StatefulWidget {
  const ScreenNewProduct({super.key});

  @override
  State<ScreenNewProduct> createState() => _ScreenNewProductState();
}

class _ScreenNewProductState extends State<ScreenNewProduct> {
  SizedBox _buildIconAdd({Function()? onPressed}) {
    return SizedBox.square(
      dimension: 25,
      child: ElevatedButton(
        onPressed: onPressed,
        style: const ButtonStyle(
            shape: MaterialStatePropertyAll(CircleBorder()),
            backgroundColor: MaterialStatePropertyAll(Colors.blue),
            padding: MaterialStatePropertyAll(
              EdgeInsets.zero,
            )),
        child: const Icon(Icons.add, size: 18.0),
      ),
    );
  }

  //color *
  List<TextSpan> _buildTextSpans(String text) {
    List<TextSpan> spans = [];
    StringBuffer buffer = StringBuffer();

    for (int i = 0; i < text.length; i++) {
      if (text[i] == '*') {
        if (buffer.isNotEmpty) {
          spans.add(TextSpan(text: "$buffer"));
          buffer.clear();
        }
        // Thêm dấu '*' với màu đỏ
        spans.add(const TextSpan(text: '*', style: TextStyle(color: Colors.red, fontSize: 14)));
      } else {
        buffer.write(text[i]);
      }
    }
    // Thêm phần còn lại của chuỗi
    if (buffer.isNotEmpty) {
      spans.add(
        TextSpan(text: "$buffer"),
      );
    }
    return spans;
  }

  _buildDropDown(String? selected, List<String> data, String? hint, {bool addNew = false, Function()? onAddNew}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 110, minWidth: 110),
              child: Text.rich(TextSpan(children: _buildTextSpans('$hint' ?? '')),
                  style: TextStyleCustom.bodyMedium(context, fontWeight: FontWeight.w500))),
          Expanded(
              child:
                  CustomDropDown(isExpanded: true, data: selected, items: data, height: 40.0, hint: hint!.replaceAll(':', '').replaceAll("*", ''))),
          (addNew) ? _buildIconAdd(onPressed: () => onAddNew!()) : SizedBox(width: 5.0),
        ],
      ),
    );
  }

  String? selectedBranch;
  List<String> dataBranch = ['Mitek1', 'Mitek2'];

  List<String> showHides = ['Hiển thị', 'Ẩn'];
  String? selectHide;

  List<String> listDateProduct = ['Ngày', 'Tháng'];
  String? selectDateProduct;
  bool isEnableSale = false;
  bool isEnableSurcharge = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          elevation: 0,
          title: const Text("New product"),
          actions: [TextButton(onPressed: () {}, child: const Text('Nhập lại', style: TextStyle(color: kWhiteColor)))],
        ),
        body: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12),
            child: SingleChildScrollView(
                child: Column(children: [
              _buildDropDown(selectedBranch, dataBranch, 'Chi nhánh :'),
              _buildProduct(title: 'Mã sản phẩm*:', listData: showHides, selected: selectHide),
              _buildTField(title: 'Tên sản phẩm*:'),
              _buildTField(title: 'Barcode:'),
              _buildTField(title: 'Xuất xứ:'),
              _buildTField(title: 'Hãng sản xuất:'),
              _buildTField(title: 'Khối lượng:'),
              _buildDropDown(
                selectedBranch,
                dataBranch,
                'Nhóm sản phẩm*:',
                addNew: true,
                onAddNew: () {
                  showDialog(context: context, builder: (context) => _buildCreateTField(title: "Nhóm sản phẩm"));
                },
              ),
              _buildDropDown(
                selectedBranch,
                dataBranch,
                'Đơn vị*:',
                addNew: true,
                onAddNew: () {
                  showDialog(context: context, builder: (context) => _buildCreateTField(title: 'Đơn vị'));
                },
              ),
              _buildTField(title: 'Giá bán:'),
              _buildTField(title: 'Giá vốn:'),
              _buildTField(title: 'Tồn kho:'),
              Row(children: [
                const SizedBox(width: 100.0),
                Checkbox(
                    value: isEnableSale,
                    onChanged: (value) {
                      setState(() => isEnableSale = value!);
                    }),
                const Expanded(child: Text('Cho phép bán khi hết sản phẩm này'))
              ]),
              _buildProduct(title: 'Hạn sản phẩm:', listData: listDateProduct, selected: selectDateProduct),
              Row(children: [
                SizedBox(width: 100.0, child: Text('Phụ thu:', style: TextStyleCustom.bodyMedium(context, fontWeight: FontWeight.w500))),
                Checkbox(
                    value: isEnableSurcharge,
                    onChanged: (value) {
                      setState(() => isEnableSurcharge = value!);
                    })
              ]),
              const SizedBox(height: 10),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                      backgroundColor: kThemeApp,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      )),
                  child: Text(translation(context).submit),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    child: Text('Quay lại'))
              ])
            ]))));
  }

  _buildCreateTField({String title = ''}) {
    return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(title, style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
              Container(color: Colors.grey.shade300, height: 1, margin: const EdgeInsets.only(bottom: 10, top: 12)),
              TextFormField(
                  decoration: InputDecoration(
                      hintText: title.replaceAll(':', ''),
                      hintStyle: const TextStyle(fontSize: 13),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 13.0, horizontal: 6),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
              const SizedBox(height: 20),
              ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), backgroundColor: kThemeApp),
                  child: const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Text("SUBMIT")))
            ])));
  }

  _buildTField({String title = '', String hint = ''}) {
    String isHint = hint.isNotEmpty ? hint : title;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Container(
            constraints: const BoxConstraints(maxWidth: 110, minWidth: 110),
            child: Text.rich(TextSpan(children: _buildTextSpans(title)), style: TextStyleCustom.bodyMedium(context, fontWeight: FontWeight.w500))),
        const SizedBox(width: 5),
        Expanded(
            child: TextFormField(
                keyboardType: TextInputType.text,
                decoration: InputDecoration(
                    hintStyle: const TextStyle(fontSize: 14),
                    contentPadding: const EdgeInsets.all(12),
                    isCollapsed: true,
                    isDense: true,
                    hintText: isHint.replaceAll(':', '').replaceAll('*', '').replaceAll('Khối lượng', '(Kg)'),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))))),
        const SizedBox(width: 10.0)
      ]),
    );
  }

  _buildProduct({String title = '', List<String> listData = const [], String? selected}) {
    return Row(
      children: [
        Expanded(
            child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Container(
                constraints: const BoxConstraints(maxWidth: 110, minWidth: 110),
                child:
                    Text.rich(TextSpan(children: _buildTextSpans(title)), style: TextStyleCustom.bodyMedium(context, fontWeight: FontWeight.w500))),
            SizedBox(width: 5),
            Expanded(
                child: TextFormField(
                    keyboardType: TextInputType.text,
                    decoration: InputDecoration(
                        hintStyle: const TextStyle(fontSize: 14),
                        contentPadding: const EdgeInsets.all(12),
                        isCollapsed: true,
                        isDense: true,
                        hintText: title.replaceAll(':', ''),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))))),
            const SizedBox(width: 5.0)
          ]),
        )),
        SizedBox(
            width: 120,
            child: CustomDropDown(isExpanded: true, data: selected, items: listData, height: 40.0, hint: listData.first.replaceAll(':', ''))),
        SizedBox(width: 5)
      ],
    );
  }
}
