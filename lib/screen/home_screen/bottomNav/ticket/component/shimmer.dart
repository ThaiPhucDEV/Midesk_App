import 'package:flutter/material.dart';
import 'package:midesk/screen/home_screen/bottomNav/customer/screen_profile.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../accessories/size/scale_size.dart';
import '../../../../../accessories/style/HexColor.dart';
import '../../../../../utils/app_string.dart';

enum TypeLoading {
  ticket,
  seemoreTicket,
  chat,
  contact,
  notification,
  tickdetail,
  chatdetail,
  profileContact
}

class LoadingShimmer {
  static loadingShimmer(
      {typeScreen typeScr = typeScreen.fromTicket, required TypeLoading type}) {
    var height = SizeExtension.maxHeight;
    var width = SizeExtension.maxWidth;
    return Scaffold(
      appBar: typeScr == typeScreen.fromChat
          ? AppBar(
              backgroundColor: kThemeApp,
              title: const Text(
                AppString.textLoading,
                style: TextStyle(fontSize: 15.0, color: kWhiteColor),
              ),
              elevation: 0,
              centerTitle: true,
            )
          : null,
      body: Shimmer.fromColors(
          baseColor: Colors.grey[350]!,
          highlightColor: Colors.grey[100]!,
          child: ListView.builder(
            itemBuilder: (_, index) {
              if (type == TypeLoading.ticket) {
                return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 4.0, vertical: 4.0),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8.0),
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CircleAvatar(
                            radius: 20,
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LoadingShimmer().itemShimmer(
                                  height: height * 0.02, width: width * 0.75),
                              const SizedBox(height: 5.0),
                              LoadingShimmer().itemShimmer(
                                  height: height * 0.02, width: width * 0.7),
                              const SizedBox(height: 8.0),
                              LoadingShimmer().itemShimmer(
                                  height: height * 0.02, width: width * 0.25),
                              const SizedBox(height: 8.0),
                              LoadingShimmer().itemShimmer(
                                  height: height * 0.02, width: width * 0.35),
                            ],
                          )
                        ],
                      ),
                    ));
              } else if (type == TypeLoading.chat) {
                return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 4.0, vertical: 4.0),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8.0),
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CircleAvatar(
                            radius: 25,
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Padding(
                                    padding:
                                        EdgeInsets.only(right: width * 0.12),
                                    child: LoadingShimmer().itemShimmer(
                                        height: height * 0.02,
                                        width: width * 0.5),
                                  ),
                                  LoadingShimmer().itemShimmer(
                                      height: height * 0.02,
                                      width: width * 0.15),
                                ],
                              ),
                              const SizedBox(height: 5.0),
                              LoadingShimmer().itemShimmer(
                                  height: height * 0.02, width: width * 0.4),
                              const SizedBox(height: 8.0),
                              // LoadingShimmer().itemShimmer(
                              //     height: height * 0.02, width: width * 0.25),
                              const SizedBox(height: 8.0),
                              Row(
                                children: [
                                  // LoadingShimmer().itemShimmer(
                                  //     height: height * 0.02,
                                  //     width: width * 0.1),
                                  // LoadingShimmer().itemShimmer(
                                  //     height: height * 0.02,
                                  //     width: width * 0.1),
                                  Padding(
                                      padding:
                                          EdgeInsets.only(right: width * 0.15),
                                      child: LoadingShimmer().itemShimmer(
                                          height: height * 0.02,
                                          width: width * 0.3)),
                                  LoadingShimmer().itemShimmer(
                                      height: height * 0.02,
                                      width: width * 0.3),
                                ],
                              )
                            ],
                          )
                        ],
                      ),
                    ));
              } else if (type == TypeLoading.contact) {
                return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 4.0, vertical: 4.0),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8.0),
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(left: 8.0),
                            child: CircleAvatar(
                              radius: 22,
                            ),
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LoadingShimmer().itemShimmer(
                                  height: height * 0.02, width: width * 0.4),
                              const SizedBox(height: 5.0),
                              Row(
                                children: [
                                  LoadingShimmer().itemShimmer(
                                      height: height * 0.02,
                                      width: width * 0.5),
                                  Padding(
                                      padding:
                                          const EdgeInsets.only(left: 20.0),
                                      child: LoadingShimmer().itemShimmer(
                                          height: height * 0.02,
                                          width: width * 0.2))
                                ],
                              )
                            ],
                          )
                        ],
                      ),
                    ));
              } else if (type == TypeLoading.notification) {
                return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 4.0, vertical: 4.0),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8.0),
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CircleAvatar(
                            radius: 20,
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LoadingShimmer().itemShimmer(
                                  height: height * 0.02, width: width * 0.75),
                              const SizedBox(height: 5.0),
                              LoadingShimmer().itemShimmer(
                                  height: height * 0.02, width: width * 0.55),
                              const SizedBox(height: 8.0),
                              LoadingShimmer().itemShimmer(
                                  height: height * 0.02, width: width * 0.35),
                              const SizedBox(height: 8.0),
                              LoadingShimmer().itemShimmer(
                                  height: height * 0.02, width: width * 0.25),
                            ],
                          )
                        ],
                      ),
                    ));
              } else if (type == TypeLoading.tickdetail) {
                return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 4.0, vertical: 4.0),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8.0),
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          //  const CircleAvatar(
                          //   radius: 20,
                          // ),
                          const SizedBox(
                            width: 10,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 5.0),
                              LoadingShimmer().itemShimmer(
                                  height: height * 0.02, width: width * 0.85),
                              const SizedBox(height: 25.0),
                              LoadingShimmer().itemShimmer(
                                  height: height * 0.02, width: width * 0.5),
                              const SizedBox(height: 5.0),
                              LoadingShimmer().itemShimmer(
                                  height: height * 0.02, width: width * 0.2),
                              const SizedBox(height: 5.0),
                              LoadingShimmer().itemShimmer(
                                  height: height * 0.02, width: width * 0.2),
                              const SizedBox(height: 5.0),
                              LoadingShimmer().itemShimmer(
                                  height: height * 0.02, width: width * 0.5),
                              const SizedBox(height: 35.0),
                              Row(children: [
                                LoadingShimmer().itemShimmer(
                                    height: height * 0.03, width: width * 0.2),
                                Padding(
                                  padding: EdgeInsets.only(left: width * 0.15),
                                  child: LoadingShimmer().itemShimmer(
                                      height: height * 0.03,
                                      width: width * 0.2),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(left: width * 0.15),
                                  child: LoadingShimmer().itemShimmer(
                                      height: height * 0.03,
                                      width: width * 0.2),
                                )
                              ]),
                              const SizedBox(height: 15.0),
                              LoadingShimmer().itemShimmer(
                                  height: height * 0.02, width: width * 0.2),
                              const SizedBox(height: 5.0),
                              Row(children: [
                                LoadingShimmer().itemShimmer(
                                    height: height * 0.03, width: width * 0.4),
                                Padding(
                                  padding: EdgeInsets.only(left: width * 0.3),
                                  child: LoadingShimmer().itemShimmer(
                                      height: height * 0.03,
                                      width: width * 0.2),
                                )
                              ]),
                              Padding(
                                padding: const EdgeInsets.only(top: 20.0),
                                child: Column(
                                  children: [
                                    LoadingShimmer().itemShimmer(
                                        height: height * 0.12,
                                        width: width * 0.9),
                                    const SizedBox(
                                      height: 15.0,
                                    ),
                                    LoadingShimmer().itemShimmer(
                                        height: height * 0.01,
                                        width: width * 0.9),
                                    const SizedBox(
                                      height: 15.0,
                                    ),
                                    LoadingShimmer().itemShimmer(
                                        height: height * 0.12,
                                        width: width * 0.9),
                                    const SizedBox(
                                      height: 15.0,
                                    ),
                                    LoadingShimmer().itemShimmer(
                                        height: height * 0.12,
                                        width: width * 0.9),
                                    const SizedBox(
                                      height: 15.0,
                                    ),
                                    LoadingShimmer().itemShimmer(
                                        height: height * 0.12,
                                        width: width * 0.9),
                                  ],
                                ),
                              )
                            ],
                          )
                        ],
                      ),
                    ));
              } else if (type == TypeLoading.chatdetail) {
                return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                        padding: const EdgeInsets.all(8.0),
                        child: index % 2 == 0
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const CircleAvatar(
                                    radius: 15,
                                  ),
                                  const SizedBox(
                                    width: 8.0,
                                  ),
                                  LoadingShimmer().itemShimmer(
                                      height: height * 0.13,
                                      width: width * 0.5),
                                ],
                              )
                            : Padding(
                                padding: EdgeInsets.only(left: width * 0.22),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    LoadingShimmer().itemShimmer(
                                        height: height * 0.1,
                                        width: width * 0.6),
                                    const SizedBox(
                                      width: 8.0,
                                    ),
                                    const CircleAvatar(
                                      radius: 15,
                                    ),
                                  ],
                                ),
                              )));
              } else if (type == TypeLoading.profileContact) {
                return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 4.0, vertical: 8.0),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8.0),
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        // crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(
                            height: 12.0,
                          ),
                          const CircleAvatar(
                            radius: 40.0,
                          ),
                          const SizedBox(
                            height: 25.0,
                          ),
                          Column(
                            // crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LoadingShimmer().itemShimmer(
                                  height: height * 0.02, width: width * 0.5),
                              const SizedBox(height: 5.0),
                              LoadingShimmer().itemShimmer(
                                  height: height * 0.02, width: width * 0.45),
                              const SizedBox(height: 8.0),
                              LoadingShimmer().itemShimmer(
                                  height: height * 0.04, width: width * 0.15),
                              const SizedBox(height: 20.0),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12.0),
                                child: LoadingShimmer().itemProfilecontact(),
                              )
                            ],
                          )
                        ],
                      ),
                    ));
              } else if (TypeLoading.seemoreTicket == type) {
                return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LoadingShimmer().itemShimmer(
                                height: height * 0.02, width: width * 0.1),
                            const SizedBox(
                              height: 6.0,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    LoadingShimmer().itemShimmer(
                                        height: height * 0.04,
                                        width: width * 0.2),
                                    const SizedBox(width: 6.0),
                                    LoadingShimmer().itemShimmer(
                                        height: height * 0.04,
                                        width: width * 0.2),
                                  ],
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(right: 16.0),
                                  child: LoadingShimmer().itemShimmer(
                                      height: height * 0.04,
                                      width: width * 0.08),
                                )
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 22.0,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LoadingShimmer().itemShimmer(
                                height: height * 0.02, width: width * 0.1),
                            const SizedBox(
                              height: 3.0,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                LoadingShimmer().itemShimmer(
                                    height: height * 0.04, width: width * 0.4),
                                Padding(
                                  padding: const EdgeInsets.only(right: 16.0),
                                  child: LoadingShimmer().itemShimmer(
                                      height: height * 0.04,
                                      width: width * 0.08),
                                )
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 6.0,
                        ),
                        LoadingShimmer().itemShimmer(
                            height: height * 0.02, width: width * 0.1),
                        const SizedBox(
                          height: 8.0,
                        ),
                        LoadingShimmer().itemShimmer(
                            height: height * 0.02, width: width * 0.2),
                        const SizedBox(
                          height: 4.0,
                        ),
                        LoadingShimmer().itemShimmer(
                            height: height * 0.02, width: width * 0.3),
                        const SizedBox(
                          height: 4.0,
                        ),
                        LoadingShimmer().itemShimmer(
                            height: height * 0.02, width: width * 0.35),
                        const SizedBox(
                          height: 4.0,
                        ),
                        LoadingShimmer().itemShimmer(
                            height: height * 0.02, width: width * 0.4),
                        const SizedBox(
                          height: 6.0,
                        ),
                        const SizedBox(
                          height: 6.0,
                        ),
                        LoadingShimmer().itemShimmer(
                            height: height * 0.02, width: width * 0.2),
                        const SizedBox(
                          height: 12.0,
                        ),
                        LoadingShimmer().itemShimmer(
                            height: height * 0.13, width: width * 0.9),
                        const SizedBox(
                          height: 12.0,
                        ),
                        LoadingShimmer().itemShimmer(
                            height: height * 0.13, width: width * 0.9),
                      ],
                    ));
              }
            },
            itemCount: type == TypeLoading.tickdetail ||
                    type == TypeLoading.profileContact ||
                    type == TypeLoading.seemoreTicket
                ? 1
                : 10,
          )),
    );
  }

  Widget itemProfilecontact() {
    var height = SizeExtension.maxHeight;

    var width = SizeExtension.maxWidth;
    return SizedBox(
      width: width * 0.8,
      height: height * 0.6,
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LoadingShimmer()
                    .itemShimmer(height: height * 0.02, width: width * 0.20),
                const SizedBox(
                  width: 30.0,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LoadingShimmer()
                        .itemShimmer(height: height * 0.02, width: width * 0.5),
                    const SizedBox(
                      height: 8.0,
                    ),
                    if (index % 2 == 0)
                      LoadingShimmer().itemShimmer(
                          height: height * 0.02, width: width * 0.2),
                  ],
                ),
              ],
            ),
          );
        },
        itemCount: 15,
      ),
    );
  }

  itemShimmer({required double height, double? width}) {
    return Container(
      decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(12.0))),
      height: height,
      width: width,
    );
  }

  itemShimmerTabbar({required double height, double? width}) {
    return Container(
      decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(12.0))),
      height: height,
      width: width,
    );
  }
}
