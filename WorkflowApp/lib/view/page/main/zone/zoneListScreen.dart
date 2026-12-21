import 'package:opsifi_flutter/utils/global.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../controller/main/home/home_controller.dart';
import '../../../../model/response/login/login_model.dart';
import '../../../../routes/app_routes.dart';
import '../../../../utils/colors.dart';
import '../../../../utils/enums.dart';
import '../../../../utils/styles.dart';
import 'customZoneGrid.dart';

class ZoneListScreen extends StatefulWidget {
  const ZoneListScreen({
    super.key,
  });

  @override
  State<ZoneListScreen> createState() => _ZoneListScreenState();
}

class _ZoneListScreenState extends State<ZoneListScreen>
    with TickerProviderStateMixin {
  HomeScreenController controller = Get.isRegistered<HomeScreenController>()
      ? Get.find<HomeScreenController>()
      : Get.put(HomeScreenController());
  var argumnet;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    callZonAPI();
  }

  callZonAPI() async {
    await controller.getUserDetails();
    if (Get.arguments != null) {
      argumnet = Get.arguments;
    }
  }

  int? _expandedIndex;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: PopScope(
        onPopInvoked: (pop) async {
          if (Get.arguments != null) {
            if (controller.isSelectZone.value == false) {
              controller.getUserDetails();
            }
            Get.offAllNamed(AppRoutes.mainScreen);
          }
          return;
        },
        child: Scaffold(
          appBar: AppBar(
            centerTitle: false,
            leading: InkWell(
              onTap: () {
                if (Get.arguments != null) {
                  if (controller.isSelectZone.value == false) {
                    controller.getUserDetails();
                  }
                  Get.offAllNamed(AppRoutes.mainScreen);
                  argumnet = null;
                } else {
                  Get.back();
                }
              },
              child: Container(
                child: Icon(Icons.arrow_back_ios),
              ),
            ),
            title: Text(
              MyStrings.zones,
              style: MyStyles.semiBold18,
            ),
          ),
          body: (controller.userDetailsResponse.data != null &&
                  controller.userDetailsResponse.data?.zones == null &&
                  controller.userDetailsResponse.data!.zones!.isEmpty &&
                  controller.userDetailsResponse.data!.storesAccess!.isEmpty)
              ? const Center(
                  child: Text(
                    MyStrings.zoneNotFound,
                    style: MyStyles.semiBold18,
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: controller.userDetailsResponse.data?.zones?.length,
                  itemBuilder: (context, index) {
                    Zones? item =
                        controller.userDetailsResponse.data?.zones?[index];

                    return ZoneListWidget(
                      zoneIndex: index,
                      expandIndex: _expandedIndex,
                      zoneListData: item,
                      onTap: () {},
                      onExpandTap: (val) {
                        if (Get.arguments != null) {
                          controller.isSelectZone.value = true;
                          setState(() {});
                        }
                        setState(() {
                          if (Globals.storeId.toString() !=
                              item?.store?.id.toString()) {
                            Globals.storeId =
                                int.parse(item!.store!.id.toString());
                            Globals.storeName =
                                item.store!.storeName.toString();
                            Globals.isPrimary = item.store!.isPrimary ?? true;
                          }
                        });
                        if (val == true) {
                          controller.getZoneDetails(
                              item?.store?.zone?.id.toString() ?? "");
                          setState(() {
                            _expandedIndex = val ? index : null;
                          });
                        }
                      },
                      children: [
                        Obx(() {
                          if (controller.issueStoreDetailModelClass.value ==
                              null) {
                            return Center(
                              child: CircularProgressIndicator(
                                color: AppColor.appPrimary,
                              ),
                            );
                          }
                          if (controller.issueStoreDetailModelClass.value!.data!
                              .isEmpty) {
                            return Center(
                              child: CircularProgressIndicator(
                                color: AppColor.appPrimary,
                              ),
                            );
                          }
                          if (controller.isZoneStoreLoading.value == true) {
                            return Center(
                              child: CircularProgressIndicator(
                                color: AppColor.appPrimary,
                              ),
                            );
                          }
                          return DefaultTabController(
                            length: controller
                                .issueStoreDetailModelClass.value!.data!.length,
                            child: Column(
                              children: [
                                TabBar(
                                  tabs: controller
                                      .issueStoreDetailModelClass.value!.data!
                                      .map((title) =>
                                          Tab(text: title.store?.storeName))
                                      .toList(),
                                  onTap: (index) {
                                    setState(() {});
                                    if (Globals.storeId.toString() !=
                                        controller.issueStoreDetailModelClass
                                            .value!.data?[index].store?.id
                                            .toString()) {
                                      Globals.storeId = int.parse(controller
                                          .issueStoreDetailModelClass
                                          .value!
                                          .data![index]
                                          .store!
                                          .id
                                          .toString());
                                      Globals.storeName = controller
                                          .issueStoreDetailModelClass
                                          .value!
                                          .data![index]
                                          .store!
                                          .storeName
                                          .toString();

                                      Globals.isPrimary = controller
                                              .issueStoreDetailModelClass
                                              .value!
                                              .data![index]
                                              .store!
                                              .isPrimary ??
                                          false;
                                    }
                                    if (Get.arguments != null) {
                                      controller.isSelectZone.value = true;
                                      setState(() {});
                                    }
                                  },
                                ),
                                SizedBox(
                                  height: 320,
                                  // Adjust the height of the tab content
                                  child: TabBarView(
                                    // controller: tabController,
                                    children: controller
                                        .issueStoreDetailModelClass.value!.data!
                                        .map<Widget>((tabData) => Container(
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 10),
                                              child: CustomZoneGrid(
                                                storeData: tabData.store,
                                                grid: tabData.grid!,
                                                onTap: () {
                                                  if (Get.arguments != null) {
                                                    print(
                                                        'test ======================');
                                                    controller.isSelectZone
                                                        .value = true;
                                                    setState(() {});
                                                  }
                                                  if (Globals.storeId
                                                          .toString() !=
                                                      tabData.store?.id
                                                          .toString()) {
                                                    Globals.storeId = int.parse(
                                                        tabData.store!.id
                                                            .toString());
                                                    Globals.storeName = tabData
                                                        .store!.storeName
                                                        .toString();
                                                    Globals.isPrimary = tabData
                                                            .store!.isPrimary ??
                                                        false;
                                                  }
                                                  if (tabData.grid![index].key
                                                              ?.toUpperCase() ==
                                                          HomeOptions
                                                              .OVERDUE.name
                                                              .toString() ||
                                                      tabData.grid![index].key
                                                              ?.toUpperCase() ==
                                                          HomeOptions
                                                              .DELAYED.name
                                                              .toString()) {
                                                    Get.toNamed(
                                                        AppRoutes.newTaskScreen,
                                                        arguments: tabData
                                                                    .grid![
                                                                        index]
                                                                    .key
                                                                    ?.toUpperCase() ==
                                                                HomeOptions
                                                                    .OVERDUE
                                                                    .name
                                                                    .toString()
                                                            ? HomeOptions
                                                                .OVERDUE.name
                                                            : HomeOptions
                                                                .DELAYED.name);
                                                  } else if (tabData
                                                          .grid![index].key
                                                          ?.toUpperCase() ==
                                                      HomeOptions.ONGOING.name
                                                          .toString()) {
                                                    Get.toNamed(
                                                        AppRoutes.newTaskScreen,
                                                        arguments: HomeOptions
                                                            .ONGOING.name);
                                                  } else if (tabData
                                                          .grid![index].key
                                                          ?.toUpperCase() ==
                                                      HomeOptions.COMPLETED.name
                                                          .toString()) {
                                                    Get.toNamed(
                                                        AppRoutes.newTaskScreen,
                                                        arguments: HomeOptions
                                                            .COMPLETED.name);
                                                  } else if (tabData
                                                          .grid![index].key ==
                                                      "New Tasks") {
                                                    Get.toNamed(
                                                        AppRoutes.newTaskScreen,
                                                        arguments: HomeOptions
                                                            .NOT_STARTED.name);
                                                  } else if (tabData
                                                          .grid![index].key ==
                                                      "Issue Raised") {
                                                    Get.toNamed(
                                                        AppRoutes
                                                            .issuesListScreen,
                                                        arguments: 'back');
                                                  }
                                                },
                                              ),
                                            ))
                                        .toList(),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class ZoneListWidget extends StatelessWidget {
  final Zones? zoneListData;
  final VoidCallback? onTap;
  final int? expandIndex;
  final int? zoneIndex;
  Function(bool)? onExpandTap;
  List<Widget>? children;

  ZoneListWidget({
    super.key,
    this.zoneListData,
    this.onTap,
    this.onExpandTap,
    this.expandIndex,
    this.zoneIndex,
    this.children,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeScreenController>(builder: (controller) {
      return zoneListData?.store?.zone?.zoneName == null
          ? Container(
              padding: EdgeInsets.only(top: Get.height * 0.4),
              child: const Center(
                child: Text(
                  MyStrings.zoneNotFound,
                  style: MyStyles.semiBold18,
                ),
              ),
            )
          : InkWell(
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.all(0),
                margin:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                    color: AppColor.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                          color: AppColor.grey.withOpacity(0.3), blurRadius: 10)
                    ]),
                child: ExpansionTile(
                  key: Key(expandIndex.toString()),
                  onExpansionChanged: onExpandTap,
                  collapsedShape: RoundedRectangleBorder(
                    side: BorderSide.none,
                  ),
                  shape: RoundedRectangleBorder(
                    side: BorderSide.none,
                  ),
                  collapsedIconColor: Theme.of(context).hintColor,
                  collapsedTextColor: Theme.of(context).hintColor,
                  title: Text(
                    zoneListData?.store?.zone?.zoneName ?? "",
                    style:
                        MyStyles.semiBold18.copyWith(height: 1.5, fontSize: 17),
                  ),
                  subtitle: Text(
                    zoneListData?.store?.zone?.zoneId ?? "",
                    style: MyStyles.semiBold18.copyWith(
                      height: 1.5,
                      fontSize: 15,
                      color: Theme.of(context).hintColor.withOpacity(0.5),
                    ),
                  ),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  expandedAlignment: Alignment.topLeft,
                  initiallyExpanded: expandIndex == zoneIndex,
                  children: children!,
                ),
              ),
            );
    });
  }
}
