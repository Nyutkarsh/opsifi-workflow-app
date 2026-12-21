import 'package:opsifi_flutter/model/response/home/home_model.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/images.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomGrid extends StatelessWidget {
  final String? broadCount;
  final String? broadImg;
  final VoidCallback? onBroadTap;

  CustomGrid({
    required this.grid,
    super.key,
    this.broadCount,
    this.broadImg,
    this.onBroadTap,
  });

  final List<Grid> grid;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: grid.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.15),
        itemBuilder: (context, index) {
          return InkWell(
            onTap: grid[index].key == "Brodcast"
                ? onBroadTap
                : () {
                    if (grid[index].key?.toUpperCase() ==
                            HomeOptions.OVERDUE.name.toString() ||
                        grid[index].key?.toUpperCase() ==
                            HomeOptions.DELAYED.name.toString()) {
                      Get.toNamed(AppRoutes.newTaskScreen,
                          arguments: grid[index].key?.toUpperCase() ==
                                  HomeOptions.OVERDUE.name.toString()
                              ? HomeOptions.OVERDUE.name
                              : HomeOptions.DELAYED.name);
                    } else if (grid[index].key?.toUpperCase() ==
                        HomeOptions.ONGOING.name.toString()) {
                      Get.toNamed(AppRoutes.newTaskScreen,
                          arguments: HomeOptions.ONGOING.name);
                    } else if (grid[index].key?.toUpperCase() ==
                        HomeOptions.COMPLETED.name.toString()) {
                      Get.toNamed(AppRoutes.newTaskScreen,
                          arguments: HomeOptions.COMPLETED.name);
                    } else if (grid[index].key == "New Tasks") {
                      Get.toNamed(AppRoutes.newTaskScreen,
                          arguments: HomeOptions.NOT_STARTED.name);
                    } else if (grid[index].key == "Modified") {
                      Get.toNamed(AppRoutes.newTaskScreen,
                          arguments: "MODIFIED");
                    }
                  },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: AppColor.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                        color: AppColor.grey.withOpacity(0.1),
                        blurRadius: 8.0,
                        offset: const Offset(0, 2))
                  ]),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        grid[index].key == "Brodcast"
                            ? broadCount ?? "00"
                            : grid[index].value.toString(),
                        style: MyStyles.semiBold28.copyWith(
                          fontSize: 28,
                          height: 1.0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: (index == 0
                                  ? Colors.red
                                  : index == 1
                                      ? Colors.orange
                                      : index == 2
                                          ? Colors.green
                                          : index == 5
                                              ? Colors.redAccent
                                              : Colors.blue)
                              .withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Image.asset(
                          index == 0
                              ? MyImages.overDue
                              : index == 1
                                  ? MyImages.onGoing
                                  : index == 2
                                      ? MyImages.completed
                                      : index == 5
                                          ? MyImages.broadcast
                                          : MyImages.newTask,
                          width: 20,
                          height: 20,
                          color: index == 0
                              ? Colors.red
                              : index == 1
                                  ? Colors.orange
                                  : index == 2
                                      ? Colors.green
                                      : index == 5
                                          ? Colors.redAccent
                                          : Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    grid[index].key == "Brodcast"
                        ? "Broadcast"
                        : grid[index].key!.contains('Task')
                            ? grid[index].key.toString()
                            : '${grid[index].key.toString()} Tasks',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: MyStyles.semiBold12.copyWith(
                      color: AppColor.subText,
                      fontSize: 12,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        });
  }
}
