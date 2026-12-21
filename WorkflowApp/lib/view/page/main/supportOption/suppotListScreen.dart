import 'package:opsifi_flutter/controller/main/support/supportController.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/view/widget/supportListWidget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SupportOptionWidget extends StatefulWidget {
  SupportOptionWidget({super.key});

  @override
  State<SupportOptionWidget> createState() => _SupportOptionWidgetState();
}

class _SupportOptionWidgetState extends State<SupportOptionWidget> {
  SupportController supportController = Get.isRegistered<SupportController>()
      ? Get.find<SupportController>()
      : Get.put(SupportController());

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    supportController.getSupportList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        automaticallyImplyLeading: true,
        title: const Text(
          MyStrings.supportOption,
          style: MyStyles.semiBold18,
        ),
      ),
      body: Obx(() {
        if (supportController.supportListResponse.value == null) {
          return Center(
            child: CircularProgressIndicator(
              color: AppColor.appPrimary,
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () async {
            supportController.getStoreList();
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  supportController.supportListResponse.value!.data!.isEmpty
                      ? Container(
                          padding: EdgeInsets.only(top: Get.height * 0.4),
                          child: Center(child: Text(MyStrings.supportNotFound,style: MyStyles.semiBold18,)),
                        )
                      : ListView.builder(
                          itemCount: supportController
                              .supportListResponse.value?.data?.length,
                          shrinkWrap: true,
                          physics: const BouncingScrollPhysics(),
                          itemBuilder: (context, index) {
                            return SupportListWidget(
                              supportListData: supportController
                                  .supportListResponse.value?.data?[index],
                              onClickList: () {
                                Get.toNamed(
                                    AppRoutes.supportOptionDetailsWidget,
                                    arguments: supportController
                                        .supportListResponse
                                        .value
                                        ?.data?[index]
                                        .id);
                              },
                            );
                          },
                        ),
                  const SizedBox(
                    height: 70,
                  ),
                ],
              ),
            ),
          ),
        );
      }),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: MediaQuery.of(context).viewInsets.bottom != 0
          ? null
          : GetBuilder<SupportController>(builder: (supportController) {
              return InkWell(
                onTap: () {
                  Get.toNamed(AppRoutes.supportFormScreen);
                },
                child: Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 25, vertical: 0),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  height: 40,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: AppColor.appPrimary),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.file_open_rounded,
                        color: AppColor.white,
                        size: 18,
                      ),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text('Create Support Ticket',
                            style: MyStyles.semiBold15
                                .copyWith(color: AppColor.white, height: 0)),
                      ),
                    ],
                  ),
                ),
              );
            }),
    );
  }
}
