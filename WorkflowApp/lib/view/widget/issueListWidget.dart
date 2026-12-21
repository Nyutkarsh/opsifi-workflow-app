import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../utils/global.dart';

class IssueListWidget extends StatelessWidget {
  const IssueListWidget(
      {super.key, required this.issueListData, required this.onClickList});

  final issueListData;

  final Function() onClickList;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onClickList,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
            color: AppColor.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: AppColor.grey.withOpacity(0.2), blurRadius: 8)
            ]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date and Status Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('dd MMM, yyyy hh:mm a')
                      .format(issueListData.createdAt!),
                  style: MyStyles.medium12.copyWith(
                      color: AppColor.greyText, fontWeight: FontWeight.w300),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColor.blueLight.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    issueListData.status == "APPROVED"
                        ? "Raised"
                        : issueListData.status!,
                    style:
                        MyStyles.semiBold12.copyWith(color: AppColor.blueLight),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Title
            Text(
              issueListData.title.toString(),
              style: MyStyles.semiBold16.copyWith(height: 1.4),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),

            // Description
            Text(
              issueListData.description.toString(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: MyStyles.medium13
                  .copyWith(color: AppColor.greyLightText, height: 1.4),
            ),
            const SizedBox(height: 14),

            // Raised By and Assigned To sections
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Raised By",
                        style: MyStyles.medium10.copyWith(
                            color: AppColor.appPrimary,
                            fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        issueListData.assignByUser?.name ?? "N/A",
                        style: MyStyles.semiBold14
                            .copyWith(color: AppColor.titleText),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (issueListData?.yourstore != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColor.greyLightText.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              "Facility: ${issueListData.yourstore!.storeName ?? ''}",
                              style: MyStyles.medium10
                                  .copyWith(color: AppColor.blueLight),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      if (issueListData?.yourdepartment != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColor.greyLightText.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              "Department: ${issueListData.yourdepartment!.name ?? ''}",
                              style: MyStyles.medium10
                                  .copyWith(color: AppColor.blueLight),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Assigned To",
                        style: MyStyles.medium10.copyWith(
                            color: AppColor.appPrimary,
                            fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        issueListData.assignToUser?.name ?? "",
                        style: MyStyles.semiBold14
                            .copyWith(color: AppColor.titleText),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (issueListData?.issue_type == "HEAD_OFFICE")
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColor.greyLightText.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              "Head Office",
                              style: MyStyles.medium10
                                  .copyWith(color: AppColor.blueLight),
                            ),
                          ),
                        )
                      else if (issueListData?.store != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColor.greyLightText.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              "Facility: ${issueListData.store!.storeName ?? ''}",
                              style: MyStyles.medium10
                                  .copyWith(color: AppColor.blueLight),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      if (issueListData?.department != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColor.greyLightText.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              "Department: ${issueListData.department!.name ?? ''}",
                              style: MyStyles.medium10
                                  .copyWith(color: AppColor.blueLight),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
