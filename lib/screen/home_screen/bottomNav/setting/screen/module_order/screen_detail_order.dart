import 'package:flutter/material.dart';
import 'package:midesk/utils/components/text_customize.dart';
import 'package:midesk/utils/lang/l10n/language_constant.dart';
import 'package:midesk/screen/home_screen/bottomNav/ticket/export/export_main.dart';

import '../../../../../../utils/custom_dropdown.dart';

class ScreenDetailOrder extends StatefulWidget {
  const ScreenDetailOrder({super.key});

  @override
  State<ScreenDetailOrder> createState() => _ScreenDetailOrderState();
}

class _ScreenDetailOrderState extends State<ScreenDetailOrder> {
  List<String> titles = ['Chi tiết', "Sản phẩm", "Lịch sử thanh toán"];
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
            elevation: 0,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(50.0),
              child: Container(
                height: 40,
                color: colorTabBar,
                child: TabBar(
                  labelPadding: EdgeInsets.zero,
                  unselectedLabelColor: Colors.black54,
                  tabs: titles.map((e) => Tab(text: e)).toList(),
                  indicatorColor: Colors.green,
                  labelStyle: const TextStyle(color: Colors.black, fontWeight: FontWeight.w500, fontSize: 13.0),
                ),
              ),
            ),
            title: const Text("Detail order")),
        body: TabBarView(
          physics: NeverScrollableScrollPhysics(),
          children: [
            PageDetail(),
            PageProduct(),
            PagePaymentHistory(),
          ],
        ),
      ),
    );
  }
}

class PageDetail extends StatefulWidget {
  PageDetail({super.key});

  @override
  State<PageDetail> createState() => _PageDetailState();
}

class _PageDetailState extends State<PageDetail> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 5, 20, 20),
      child: SingleChildScrollView(
        child: Column(
          children: [
            _buildText('Mã đơn hàng:', "DH56922"),
            _buildText('Khách hàng:', "Xuân trường"),
            _buildText('Liên hệ:', "Thị Thanh"),
            _buildText('Người bán:', "Trang Thu"),
            _buildText('Ngày tạo:', "2022-03-22"),
            _buildText('Ngày cập nhật:', "2024-01-12"),
            _buildDropDown(context, selectStatus, data, 'Trạng thái:'),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                Container(
                    constraints: const BoxConstraints(maxWidth: 130, minWidth: 123.0),
                    child: Text('Mã hợp đồng:', style: TextStyleCustom.bodyMedium(context, fontWeight: FontWeight.w500))),
                Expanded(
                    child: TextFormField(
                        keyboardType: TextInputType.text,
                        decoration: InputDecoration(
                            hintStyle: const TextStyle(fontSize: 14),
                            contentPadding: const EdgeInsets.all(12),
                            isCollapsed: true,
                            isDense: true,
                            hintText: 'Mã hợp đồng',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))))),
                const SizedBox(width: 65.0)
              ]),
            ),
            _buildDropDown(context, selectStatus, data, 'Kênh:'),
            _buildDropDown(context, selectStatus, data, 'Nhánh:'),
            _buildDropDown(context, selectStatus, data, 'Phiếu:'),
            _buildTField(context, title: 'Ghi chú đơn hàng'),
            _buildButton()
          ],
        ),
      ),
    );
  }

  _buildButton() {
    var borderButton = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    return Padding(
      padding: const EdgeInsets.only(top: 14.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(
            onPressed: () {},
            child: Text(translation(context).submit),
            style: ElevatedButton.styleFrom(shape: borderButton, backgroundColor: kThemeApp),
          ),
          const SizedBox(width: 20),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(shape: borderButton),
            child: Text(translation(context).cancel),
          ),
        ],
      ),
    );
  }

  String? selectStatus;

  List<String> data = ['item11', 'item22'];

  _buildDropDown(BuildContext context, String? selected, List<String> data, String? hint) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Container(
              constraints: const BoxConstraints(maxWidth: 130, minWidth: 120.0),
              child: Text(hint ?? '', style: TextStyleCustom.bodyMedium(context, fontWeight: FontWeight.w500))),
          Expanded(child: CustomDropDown(isExpanded: true, data: selected, items: data, height: 40.0, hint: hint!.replaceAll(':', ''))),
          const SizedBox(width: 60)
        ],
      ),
    );
  }

  _buildTField(BuildContext buildContext, {String? hint, String title = ''}) {
    var borderRadius = BorderRadius.circular(12);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyleCustom.bodyMedium(buildContext, fontWeight: FontWeight.w500)),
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

  _buildText(String title, String input, {bool setMaxLines = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(children: [
        Container(
            constraints: const BoxConstraints(maxWidth: 130, minWidth: 120.0),
            child: Text(title, style: TextStyleCustom.bodyMedium(context, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
        Flexible(
            child: Text(input,
                maxLines: setMaxLines ? 3 : 1, style: const TextStyle(overflow: TextOverflow.ellipsis, fontSize: 13.0, fontWeight: FontWeight.w500)))
      ]),
    );
  }
}

class PagePaymentHistory extends StatefulWidget {
  const PagePaymentHistory({super.key});

  @override
  State<PagePaymentHistory> createState() => _PagePaymentHistoryState();
}

class _PagePaymentHistoryState extends State<PagePaymentHistory> {
  @override
  Widget build(BuildContext context) {
    return ListView(
        padding: const EdgeInsets.only(top: 10),
        children: List.generate(
            12,
            (index) => Container(
                margin: EdgeInsets.fromLTRB(14, 10, 14, 5),
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(width: 0.5, color: Colors.grey)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                  Expanded(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                    _buildText('Thanh toán', '2024-12-02'),
                    _buildText('Gia hạn từ', '2024-12-02'),
                    _buildText('Đến ngày', '2024-12-02')
                  ])),
                  const SizedBox(width: 10.0),
                  Expanded(
                      child: Column(
                          mainAxisSize: MainAxisSize.min, children: [_buildText('Tổng tiền', '20.000.000'), _buildText('Cập nhật', 'Hoàng Hân Đỗ')]))
                ]))));
  }

  Widget _buildText(String title, String value) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$title:', style: TextStyleCustom.bodyMedium(context, fontWeight: FontWeight.w500)),
          const SizedBox(width: 5),
          Flexible(child: Text(value, maxLines: 2))
        ]));
  }
}

class PageProduct extends StatefulWidget {
  const PageProduct({super.key});

  @override
  State<PageProduct> createState() => _PageProductState();
}

class _PageProductState extends State<PageProduct> {
  final FocusNode _focusNode = FocusNode();
  @override
  void initState() {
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

  bool enableSearch = false;

  @override
  Widget build(BuildContext context) {
    var borderRadius = BorderRadius.circular(12);
    return SingleChildScrollView(
        child: Stack(
      children: [
        Container(
            padding: EdgeInsets.all(20),
            alignment: Alignment.center,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _buildSearch(borderRadius),
              const SizedBox(height: 50),
              const DefaultTextStyle(
                style: TextStyle(fontWeight: FontWeight.w500, color: Colors.black),
                child: Row(children: [
                  Expanded(flex: 2, child: Text("Name")),
                  Expanded(flex: 2, child: Text("Price")),
                  Expanded(child: Padding(padding: EdgeInsets.only(left: 0), child: Text("Quantity")))
                ]),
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
            ])),
        if (enableSearch)
          Positioned(
            top: 97.0,
            left: 25.0,
            child: Container(
              decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(12), border: Border.all(width: 0.2)),
              height: 150,
              width: 340,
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
    ));
  }

  Widget _buildSearch(BorderRadius borderRadius) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Product', style: TextStyleCustom.bodyMedium(context, fontWeight: FontWeight.w500)),
        const SizedBox(height: 10),
        TextFormField(
            focusNode: _focusNode,
            onTap: () {
              setState(() => enableSearch = true);
            },
            decoration: InputDecoration(
                hintText: 'Tìm kiếm sản phẩm',
                hintStyle: const TextStyle(fontSize: 14),
                prefixIcon: IconButton(
                  splashRadius: 20,
                  icon: const Icon(Icons.search),
                  onPressed: () {},
                ),
                contentPadding: const EdgeInsets.all(12),
                isCollapsed: true,
                isDense: true,
                border: OutlineInputBorder(borderRadius: borderRadius))),
      ],
    );
  }

  String? discount;

  Row _buildInfoProduct() {
    return Row(
      children: [
        Expanded(child: Text('Tổng đài MiCXM')),
        // Expanded(child: Text(formattedPrice, textAlign: TextAlign.start)),
        Expanded(
            child: TextFormField(
                keyboardType: TextInputType.numberWithOptions(signed: true),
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
            Text("2"),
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
}
