import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../accessories/size/scale_size.dart';
import '../../../../../bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import '../../../../../components/text_customize.dart';
import '../../../../../utils/app_string.dart';

class ItemCategory extends StatefulWidget {
  ItemCategory(
      {super.key,
      required this.ticketId,
      required this.parentId,
      required this.list});
  int ticketId;
  int parentId;
  List<dynamic> list;

  @override
  State<ItemCategory> createState() => _ItemCategoryState();
}

class _ItemCategoryState extends State<ItemCategory> {
  late TicketDetailCubit _cubit;
  @override
  void initState() {
    // TODO: implement initState

    _cubit = context.read<TicketDetailCubit>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: showCategories(
          contextt: context,
          list: widget.list,
          parentId: widget.parentId,
          ticketId: widget.ticketId),
    );
  }

  showCategories(
      {required int ticketId,
      required int parentId,
      required List<dynamic> list,
      required BuildContext contextt}) {
    showDialog(
      context: contextt,
      builder: (context) {
        return SizedBox(
          child: Dialog(
            backgroundColor: Color(0xFFEFEFEF),
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(10.0))),
            alignment: Alignment.center,
            child: Container(
              height: 350,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration:
                  BoxDecoration(borderRadius: BorderRadius.circular(20)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 12.0),
                    child: Text(
                      AppString.textCategory,
                      style: TextStyleCustom.dynamicRegularTextStyle(
                          fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: TextFormField(
                      decoration: InputDecoration(
                        hintText: '\t\tSearch',
                        suffixIcon: IconButton(
                          onPressed: () {},
                          icon: Icon(Icons.search),
                        ),
                      ),
                      onChanged: (value) {},
                    ),
                  ),
                  SizedBox(height: 6.0),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.only(top: 5.0),
                      shrinkWrap: true,
                      children: [
                        for (var item in list)
                          InkWell(
                            onTap: () async {
                              if (item['childs'] == null ||
                                  item['childs'].isEmpty) {
                                _cubit.updateCategoryTicketCubit(
                                  id: ticketId,
                                  idCategory: item['id'],
                                );

                                Navigator.of(context).pop();
                              } else {
                                Navigator.of(context).pop();
                                var list2 = await _cubit.getCategorysCubit(
                                    idParent: item['id']);
                                showCategories(
                                    contextt: context,
                                    ticketId: ticketId,
                                    parentId: item['id'],
                                    list: list2);
                              }
                            },
                            child: Container(
                              color: Colors.white,
                              margin: EdgeInsets.symmetric(
                                  horizontal: 5.0, vertical: 5.0),
                              padding: EdgeInsets.all(10.0),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  SizedBox(
                                    width: SizeExtension.maxWidth * 0.55,
                                    child: Text(item['name'],
                                        overflow: TextOverflow.ellipsis),
                                  ),
                                  (item['childs'] == null ||
                                          item['childs'].isEmpty)
                                      ? Icon(null)
                                      : Icon(Icons.arrow_right)
                                ],
                              ),
                            ),
                          )
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 8.0,
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
