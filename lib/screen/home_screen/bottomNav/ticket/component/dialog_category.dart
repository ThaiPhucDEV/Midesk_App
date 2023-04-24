import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter/src/widgets/placeholder.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../accessories/size/scale_size.dart';
import '../../../../../bloc/ticket_bloc_cubit/ticket_detail/ticket_detail_cubit.dart';
import '../../../../../components/text_customize.dart';
import '../../../../../utils/app_string.dart';

class showCategories extends StatelessWidget {
  showCategories(
      {super.key,
      required this.ticketId,
      required this.parentId,
      required this.list});
  int ticketId;
  int parentId;
  List<dynamic> list;

  @override
  Widget build(BuildContext context) {
    @override
    late TicketDetailCubit _cubit;
    _cubit = context.read<TicketDetailCubit>();
    _cubit.clearSearchCategory();

    return BlocConsumer<TicketDetailCubit, TicketDetailState>(
      bloc: _cubit,
      listener: (context, state) {
        print(state.searchedCategories);
      },
      builder: (context, state) {
        return Dialog(
          backgroundColor: Color(0xFFEFEFEF),
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(10.0))),
          alignment: Alignment.center,
          child: Container(
            height: 350,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
            child: state.loadingCategory
                ? Column(mainAxisSize: MainAxisSize.min, children: [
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
                          // controller: txtSearchCategory,
                          decoration: InputDecoration(
                            hintText: '\t\tSearch',
                            suffixIcon: IconButton(
                              onPressed: () async {
                                // _cubit.searchCategoryCubit(
                                //     name: txtSearchCategory.text
                                //     );
                              },
                              icon: Icon(Icons.search),
                            ),
                          ),
                          onChanged: (_) async {},
                        )),
                    Container(
                      padding: EdgeInsets.only(top: 12.0),
                      child: CircularProgressIndicator(),
                      alignment: Alignment.center,
                    )
                  ])
                : Column(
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
                          // controller: txtSearchCategory,
                          decoration: InputDecoration(
                            hintText: '\t\tSearch',
                            suffixIcon: IconButton(
                              onPressed: () async {
                                // _cubit.searchCategoryCubit(
                                //     name: txtSearchCategory.text);
                              },
                              icon: Icon(Icons.search),
                            ),
                          ),
                          onChanged: (_) async {},
                        ),
                      ),
                      Expanded(
                        child: ListView(
                          padding: EdgeInsets.only(top: 5.0),
                          shrinkWrap: true,
                          children: [
                            if (state.searchedCategories.isEmpty)
                              for (var item in list)
                                InkWell(
                                  onTap: () async {
                                    _cubit.isSend(valueNew: true);
                                    if (item['childs'] == null ||
                                        item['childs'].isEmpty) {
                                      _cubit.changeIdCategory(item['id']);
                                      _cubit.selectCategory(item['name']);
                                      Navigator.of(context).pop();
                                    } else {
                                      Navigator.of(context).pop();
                                      await _cubit
                                          .getCategorysCubit(
                                              idParent: item['id'])
                                          .then((va) {
                                        showGeneralDialog(
                                          context: context,
                                          pageBuilder: (contextt, animation,
                                              secondaryAnimation) {
                                            return showCategories(
                                                ticketId: ticketId,
                                                parentId: va['id'],
                                                list: va);
                                          },
                                        );
                                        return _cubit.isSend(valueNew: true);
                                      });
                                      _cubit.selectCategory(item['name']);
                                      _cubit.plusLevel();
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
                            else
                              for (var item in state.searchedCategories)
                                InkWell(
                                  onTap: () async {
                                    if (item['childs'] == null ||
                                        item['childs'].isEmpty) {
                                      _cubit.changeIdCategory(item['id']);
                                      _cubit.selectCategory(item['name']);

                                      Navigator.of(context).pop();
                                    } else {
                                      Navigator.of(context).pop();
                                      var list2 = await _cubit
                                          .getCategorysCubit(
                                              idParent: item['id'])
                                          .whenComplete(() {
                                        return _cubit.isSend(valueNew: true);
                                      });
                                      _cubit.selectCategory(item['name']);
                                      _cubit.plusLevel();
                                      showGeneralDialog(
                                        context: context,
                                        pageBuilder: (contextt, animation,
                                            secondaryAnimation) {
                                          return showCategories(
                                            ticketId: ticketId,
                                            parentId: item['id'],
                                            list: list2,
                                          );
                                        },
                                      );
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
                      const SizedBox(height: 6.0),
                      SizedBox(
                        height: 8.0,
                      )
                    ],
                  ),
          ),
        );
      },
    );
  }
}
