import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:midesk/screen/home_screen/bottomNav/setting/screen/module_order/screen_new_product.dart';
import 'package:midesk/utils/my_navigator.dart';

import '../../../../../../utils/lang/l10n/language_constant.dart';
import '../../../../../../model/home/ticket/ticket/province.dart';
import '../../../../../../utils/accessories/style/HexColor.dart';
import '../../../../../../utils/components/text_customize.dart';
import '../../../../../../utils/custom_dropdown.dart';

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

  _buildCreateChannel() {
    return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text("Create Channel", style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
              Container(color: Colors.grey.shade300, height: 1, margin: const EdgeInsets.only(bottom: 10, top: 12)),
              buildTFieldCompany('Title:', onClear: true, controller: controllerAddressCompany),
              const SizedBox(height: 20),
              ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), backgroundColor: kThemeApp),
                  child: const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Text("SUBMIT")))
            ])));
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
                      _buildDropDown(context, selectStudent, listStudent, 'Khách hàng', addNew: true, onAdd: () {
                        print('Khách');
                        buildDialogCreateCompany(context);
                      }),
                      _buildDropDown(context, selectStudent, listParent, 'Liên hệ'),
                      _buildDropDown(context, selectStatus, listStatus, 'Trạng thái'),
                      _buildDropDown(context, selectChannel, listChannel, 'Kênh', addNew: true, onAdd: () {
                        showDialog(context: context, builder: (context) => _buildCreateChannel());
                      }),
                      _buildDropDown(context, selectCS, listCoSo, 'Cơ sở'),
                      _buildTField(hint: 'Ghi chú đơn hàng', title: 'Ghi chú đơn hàng'),
                      _buildInfoCart()
                    ],
                  ),
                  if (enableSearch)
                    Positioned(
                      top: 40.0,
                      right: 20.0,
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
                                          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                          padding: const EdgeInsets.all(8.0),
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
          child: Text('Chi tiết đơn hàng', style: TextStyleCustom.bodyMedium(context, fontWeight: FontWeight.w500)),
        ),
        const DefaultTextStyle(
          style: TextStyle(fontWeight: FontWeight.w500, color: Colors.black),
          child: Row(children: [Expanded(flex: 2, child: Text("Name")), Expanded(flex: 2, child: Text("Price")), Expanded(child: Text("Quantity"))]),
        ),
        const Divider(),
        Container(
            constraints: const BoxConstraints(maxHeight: 140, minHeight: 50),
            child: Scrollbar(child: ListView(children: List.generate(4, (index) => _buildInfoProduct())))),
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
          Text(title, style: TextStyleCustom.bodyMedium(context, fontWeight: FontWeight.w500)),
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
            child: Text('Product :', style: TextStyleCustom.bodyMedium(context, fontWeight: FontWeight.w500))),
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
        const SizedBox(width: 10.0),
        _buildIconAdd(onPressed: () {
          MyNavigator.pushScreen(context, const ScreenNewProduct());
        })
      ],
    );
  }

  TextEditingController controllerName = TextEditingController();
  TextEditingController controllerPhone = TextEditingController();
  TextEditingController controllerEmail = TextEditingController();
  TextEditingController controllerAddressCompany = TextEditingController();
  District? districtSelected;

  buildDialogCreateCompany(BuildContext context) {
    return showDialog(
        context: context,
        builder: (context) {
          return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: StatefulBuilder(
                builder: (context, setState) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text("Thêm mới khách hàng", style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                      Container(color: Colors.grey.shade300, height: 1, margin: const EdgeInsets.only(bottom: 10, top: 12)),
                      Flexible(
                          child: SingleChildScrollView(
                              padding: EdgeInsets.zero,
                              child: Column(mainAxisSize: MainAxisSize.min, children: [
                                buildTFieldCompany('Name:', controller: controllerName, onClear: true),
                                buildTFieldCompany('Phone:', controller: controllerPhone, onClear: true),
                                buildTFieldCompany('Email:', controller: controllerEmail, onClear: true),
                                buildTFieldCompany('Address:', controller: controllerAddressCompany, onClear: true),
                                Padding(
                                  padding: const EdgeInsets.only(top: 5, bottom: 12),
                                  child: buildDropProvince(context, setState),
                                ),
                                buildDropDistrict(context, setState),
                                const SizedBox(height: 10),
                                ElevatedButton(
                                    onPressed: () {},
                                    style: ElevatedButton.styleFrom(
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), backgroundColor: kThemeApp),
                                    child: const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Text("SUBMIT")))
                              ])))
                    ])),
              ));
        });
  }

  Row buildDropDistrict(BuildContext context, StateSetter setState) {
    return Row(children: [
      Expanded(child: Text('District:', style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
      Expanded(
          flex: 3,
          child: SizedBox(
              height: 45,
              child: DropdownButtonHideUnderline(
                  child: DropdownButton2<District>(
                      buttonDecoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(width: 0.5, color: Colors.grey)),
                      isExpanded: true,
                      hint: Text('-Select district-', style: TextStyle(fontSize: 14, color: Theme.of(context).hintColor)),
                      items: provinceSelected?.district
                          .map((District item) =>
                              DropdownMenuItem<District>(value: item, child: Text(item.name, style: const TextStyle(fontSize: 14))))
                          .toList(),
                      value: districtSelected,
                      onChanged: (District? value) {
                        setState(() {
                          districtSelected = value;
                        });
                      })))),
      const SizedBox(width: 6)
    ]);
  }

  Row buildDropProvince(BuildContext context, StateSetter setState) {
    return Row(children: [
      Expanded(child: Text('Province:', style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
      Expanded(
          flex: 3,
          child: SizedBox(
              height: 45,
              child: DropdownButtonHideUnderline(
                  child: DropdownButton2<Province>(
                      // isDense: true,
                      buttonDecoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(width: 0.5, color: Colors.grey)),
                      isExpanded: true,
                      hint: Text('-Select province-', style: TextStyle(fontSize: 14, color: Theme.of(context).hintColor)),
                      items: provinces
                          .map((Province item) =>
                              DropdownMenuItem<Province>(value: item, child: Text(item.name, style: const TextStyle(fontSize: 14))))
                          .toList(),
                      value: provinceSelected,
                      onChanged: (Province? value) {
                        setState(() {
                          provinceSelected = value!;
                          districtSelected = null;
                          print('context $provinceSelected');
                        });
                      })))),
      const SizedBox(width: 6)
    ]);
  }

  Widget buildTFieldCompany(String title, {bool onClear = false, TextEditingController? controller}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: StatefulBuilder(
          builder: (context, setState) => Row(children: [
            Expanded(child: Text(title, style: TextStyleCustom.dynamicBoldTextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
            Expanded(
              flex: 3,
              child: TextFormField(
                  controller: controller,
                  onChanged: (value) {
                    setState(() {});
                  },
                  minLines: 1,
                  keyboardType: TextInputType.text,
                  maxLines: 3,
                  decoration: InputDecoration(
                      hintText: 'Enter $title'.replaceAll(':', ''),
                      hintStyle: const TextStyle(fontSize: 13),
                      // suffixIcon: IconButton(
                      //   padding: EdgeInsets.zero,
                      //   onPressed: () {
                      //     if (onClear) {
                      //       controller.text = '';
                      //       setState(() {});
                      //     }
                      //   },
                      //   icon: Icon(controller!.text.isNotEmpty ? Icons.highlight_remove_sharp : null),
                      //   splashRadius: 20,
                      // ),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 13.0, horizontal: 6),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            ),
            const SizedBox(width: 6)
          ]),
        ),
      );
  List<Province> provinces = [
    Province(
        name: 'Quang nam',
        id: 11,
        district: [District(name: 'huyen 1', id: 1), District(name: 'huyen 2', id: 12), District(name: 'huyen 3', id: 13)]),
    Province(name: "Binh dinh", id: 245, district: [District(name: 'huyen bd1', id: 1)]),
    Province(name: 'Quang binh', id: 35, district: [District(name: 'huyen binh1', id: 1)]),
  ];
  Province? provinceSelected;

  _buildIconAdd({Function()? onPressed}) {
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

  _buildDropDown(BuildContext context, String? selected, List<String> data, String? hint, {bool addNew = false, Function()? onAdd}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Container(
              constraints: const BoxConstraints(maxWidth: 110, minWidth: 100.0),
              child: Text('$hint :' ?? '', style: TextStyleCustom.bodyMedium(context, fontWeight: FontWeight.w500))),
          Expanded(child: CustomDropDown(isExpanded: true, data: selected, items: data, height: 40.0, hint: hint!.replaceAll(':', ''))),
          (addNew)
              ? Row(
                  children: [const SizedBox(width: 7.0), _buildIconAdd(onPressed: () => onAdd!())],
                )
              : const SizedBox(width: 32.0),
        ],
      ),
    );
  }
}
