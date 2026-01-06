import 'package:bkd_flutter/controller/notification/notification_controller.dart';
import 'package:bkd_flutter/model/response/broadcast/broeadcastList_model.dart';
import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/enums.dart';
import 'package:bkd_flutter/utils/strings.dart';
import 'package:bkd_flutter/utils/styles.dart';
import 'package:bkd_flutter/view/widget/showImagedialog.dart';
import 'package:bkd_flutter/view/widget/toolTipImageWidget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class BroadcastDetailScreen extends StatefulWidget {
  BroadcastDetailScreen({super.key});

  @override
  State<BroadcastDetailScreen> createState() => _BroadcastDetailScreenState();
}

class _BroadcastDetailScreenState extends State<BroadcastDetailScreen> {
  NotificationController notificationController =
      Get.isRegistered<NotificationController>()
          ? Get.find<NotificationController>()
          : Get.put(NotificationController());

  Brodcasts? brodcasts;

  int? id;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    brodcasts = Get.arguments;
    if (brodcasts!.notification!.isNotEmpty) {
      notificationController
          .getNotificationReadAPi(brodcasts!.notification![0].id.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvoked: (pop) async {},
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          title: const Text(
            MyStrings.detail,
            style: MyStyles.semiBold18,
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    DateFormat('dd MMM, yyyy')
                        .format(DateTime.parse(brodcasts!.createdAt!)),
                    style:
                        MyStyles.semiBold14.copyWith(color: AppColor.greyText)),
                Container(
                  margin: const EdgeInsets.only(bottom: 5, top: 5),
                  width: Get.width * 0.8,
                  child: Text(
                    brodcasts!.title!.toString().capitalize!,
                    maxLines: 2,
                    style: MyStyles.semiBold18
                        .copyWith(color: AppColor.titleText, height: 1.5),
                  ),
                ),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                          text: brodcasts!.message!.toString(),
                          style: MyStyles.semiBold14
                              .copyWith(color: AppColor.greyLightText))
                    ],
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                if (brodcasts!.image != null && brodcasts!.image!.isNotEmpty)
                  Wrap(
                    children: [
                      for (int i = 0; i < brodcasts!.image!.length; i++) ...[
                        (brodcasts!.image![i].image!.split(".").last ==
                                    ImageType.png.name.toString() ||
                                brodcasts!.image![i].image!.split(".").last ==
                                    ImageType.jpg.name.toString() ||
                                brodcasts!.image![i].image!.split(".").last ==
                                    ImageType.jpeg.name.toString())
                            ? TooltipWidget(
                                width: 45,
                                imgUrl: brodcasts!.image![i].image!,
                                isImg: true,
                                onClick: () {
                                  showZoomImgDialogWidget(
                                    context,
                                    brodcasts!.image![i].image!,
                                  );
                                },
                              )
                            : TooltipWidget(
                                width: 45,
                                imgUrl: brodcasts!.image![i].image!,
                                isImg: false,
                                onClick: () async {
                                  final Uri url =
                                      Uri.parse(brodcasts!.image![i].image!);
                                  if (!await launchUrl(url)) {
                                    print(brodcasts!.image![i].image!
                                        .split(".")
                                        .last);
                                  }
                                },
                              ),
                      ]
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
