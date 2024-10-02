import 'package:flutter/material.dart';

import '../../../../../lang/l10n/language_constant.dart';
import '../../../../../utils/accessories/style/HexColor.dart';
import '../../../../../utils/components/text_customize.dart';
import '../../../../../utils/custom_dropdown.dart';

class ScreenNewOrder extends StatefulWidget {
  const ScreenNewOrder({super.key});

  @override
  State<ScreenNewOrder> createState() => _ScreenNewOrderState();
}

class _ScreenNewOrderState extends State<ScreenNewOrder> {
  String? selectStudent;
  String? selectParents;
  String? selectStatus;
  String? selectChannel;
  String? selectCS;

  List<String> listStudent = ['Student 1', 'Student 2'];
  List<String> listParent = ['Parent 1', 'Parent 2'];
  List<String> listStatus = ['Status 1', 'Status 2'];
  List<String> listChannel = ['Channel 1', 'Channel 2'];
  List<String> listCoSo = ['Cơ sở 1', 'Cơ sở 2'];

  String? discount;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        enableSearch = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Container(
            margin: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 15),
            child: SingleChildScrollView(
              child: Stack(
                children: [
                  Column(
                    children: [
                      _buildSearch(),
                      const SizedBox(height: 6.0),
                      _buildDropDown(context, selectStudent, listStudent, 'Khách hàng'),
                      _buildDropDown(context, selectStudent, listParent, 'Liên hệ'),
                      _buildDropDown(context, selectStatus, listStatus, 'Trạng thái'),
                      _buildDropDown(context, selectChannel, listChannel, 'Kênh'),
                      _buildDropDown(context, selectCS, listCoSo, 'Cơ sở'),
                      _buildTField(hint: 'Ghi chú đơn hàng', title: 'Ghi chú đơn hàng'),
                      _buildInfoCart()
                    ],
                  ),
                  if (enableSearch)
                    Positioned(
                      top: 40.0,
                      right: 30.0,
                      child: Container(
                        decoration:
                            BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(12), border: Border.all(width: 0.2)),
                        height: 150,
                        width: 250,
                        child: Scrollbar(
                          child: ListView(
                              shrinkWrap: true,
                              children: List.generate(
                                  12,
                                  (index) => InkWell(
                                        onTap: () {
                                          setState(() {
                                            enableSearch = false;
                                          });
                                        },
                                        child: Container(
                                          margin: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                          padding: EdgeInsets.all(8.0),
                                          child: const Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [Text('Laptop dell i5 7200 ( tồn kho : 2) '), Divider()],
                                          ),
                                        ),
                                      ))),
                        ),
                      ),
                    )
                ],
              ),
            )),
        appBar: AppBar(title: const Text("New order"), elevation: 0));
  }

  _buildInfoCart() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: Text('Chi tiết đơn hàng', style: TextStyleCustom.titleSmall(context, fontWeight: FontWeight.w500)),
        ),
        const DefaultTextStyle(
          style: TextStyle(fontWeight: FontWeight.w500, color: Colors.black),
          child: Row(children: [Expanded(flex: 2, child: Text("Name")), Expanded(flex: 2, child: Text("Price")), Expanded(child: Text("Quantity"))]),
        ),
        const Divider(),
        Container(
            constraints: const BoxConstraints(maxHeight: 140, minHeight: 50),
            child: ListView(children: List.generate(4, (index) => _buildInfoProduct()))),
        const Divider(),
        _buildTextAmount('Tổng', '0'),
        _buildTextAmount('Thuế', '0'),
        _buildTextAmount('Thuế VAT', '0'),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text("Mã giảm giá:", style: TextStyleCustom.bodyLarge(context, fontWeight: FontWeight.w500)),
          CustomDropDown(data: discount, hint: '- Promotion -', items: ['50.000', '100.000'])
        ]),
        _buildTextAmount('Tổng số tiền phải thanh toán', '0'),
        const SizedBox(height: 40),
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
              child: Text(translation(context).cancel))
        ])
      ],
    );
  }

  Row _buildInfoProduct() {
    return Row(
      children: [
        const Expanded(child: Text('Tổng đài MiCXM')),
        // Expanded(child: Text(formattedPrice, textAlign: TextAlign.start)),
        Expanded(
            child: TextFormField(
                keyboardType: const TextInputType.numberWithOptions(signed: true),
                // initialValue: formattedPrice,
                onFieldSubmitted: (value) {},
                decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(vertical: 4), isDense: true, border: OutlineInputBorder(borderSide: BorderSide())),
                textAlign: TextAlign.end)),
        Expanded(
            child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.remove),
              splashRadius: 20,
            ),
            const Text("2"),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.add),
              splashRadius: 20,
            )
          ],
        )),
      ],
    );
  }

  _buildTextAmount(String title, String data) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("$title:", style: TextStyleCustom.bodyLarge(context, fontWeight: FontWeight.w500)),
          Text(data, style: TextStyleCustom.bodyLarge(context, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  _buildTField({String? hint, String title = ''}) {
    var borderRadius = BorderRadius.circular(12);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyleCustom.titleSmall(context, fontWeight: FontWeight.w500)),
          const SizedBox(height: 10),
          TextFormField(
            keyboardType: TextInputType.text,
            maxLines: 3,
            minLines: 2,
            decoration: InputDecoration(
                hintStyle: const TextStyle(fontSize: 14),
                contentPadding: const EdgeInsets.all(12),
                isCollapsed: true,
                isDense: true,
                hintText: hint ?? title,
                border: OutlineInputBorder(borderRadius: borderRadius)),
          )
        ],
      ),
    );
  }

  final FocusNode _focusNode = FocusNode();
  bool enableSearch = false;
  Widget _buildSearch() {
    return Row(
      children: [
        Container(
            constraints: const BoxConstraints(maxWidth: 140.0, minWidth: 102.0),
            child: Text('Product :', style: TextStyleCustom.titleSmall(context, fontWeight: FontWeight.w500))),
        Expanded(
          child: SizedBox(
            height: 40,
            width: 150,
            child: TextFormField(
                focusNode: _focusNode,
                onTap: () {},
                decoration: InputDecoration(
                    hintText: 'Tìm kiếm mã hoặc tên',
                    hintStyle: const TextStyle(fontSize: 13),
                    prefixIcon: IconButton(splashRadius: 20, icon: const Icon(Icons.search), onPressed: () {}),
                    contentPadding: const EdgeInsets.only(right: 5),
                    isDense: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
          ),
        ),
        const SizedBox(width: 30),
        _buildIconAdd(onPressed: () {
          print('dada');
        })
      ],
    );
  }

  SizedBox _buildIconAdd({Function()? onPressed}) {
    return SizedBox.square(
      dimension: 30,
      child: ElevatedButton(
        onPressed: onPressed,
        style: const ButtonStyle(
            shape: MaterialStatePropertyAll(CircleBorder()),
            backgroundColor: MaterialStatePropertyAll(Colors.blue),
            padding: MaterialStatePropertyAll(
              EdgeInsets.zero,
            )),
        child: const Icon(Icons.add),
      ),
    );
  }

  _buildDropDown(BuildContext context, String? selected, List<String> data, String? hint) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Container(
              constraints: const BoxConstraints(maxWidth: 110, minWidth: 100.0),
              child: Text('$hint :' ?? '', style: TextStyleCustom.titleSmall(context, fontWeight: FontWeight.w500))),
          Expanded(child: CustomDropDown(isExpanded: true, data: selected, items: data, height: 40.0, hint: hint!.replaceAll(':', ''))),
          const SizedBox(width: 25),
          _buildIconAdd(onPressed: () {
            print('dada');
          }),
        ],
      ),
    );
  }
}
