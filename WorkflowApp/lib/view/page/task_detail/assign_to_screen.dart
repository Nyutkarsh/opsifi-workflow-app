import 'package:opsifi_flutter/controller/task_detail/task_detail_controller.dart';
import 'package:opsifi_flutter/model/response/user/dynamic_user_list_model.dart';
import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/strings.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AssignToScreen extends StatefulWidget {
  const AssignToScreen({super.key});

  @override
  State<AssignToScreen> createState() => _AssignToScreenState();
}

class _AssignToScreenState extends State<AssignToScreen>
    with SingleTickerProviderStateMixin {
  TaskDetailController taskDetailController =
      Get.isRegistered<TaskDetailController>()
          ? Get.find<TaskDetailController>()
          : Get.put(TaskDetailController());
  TabController? tabController;
  String? taskId;
  Map<String, TextEditingController> searchControllers = {};
  Map<String, String> searchTexts = {};

  @override
  void initState() {
    super.initState();
    taskId = Get.arguments.toString();
    taskDetailController.getBusinessUserCategories();
  }

  @override
  void dispose() {
    tabController?.dispose();
    for (var controller in searchControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Text(
          MyStrings.assignUsersHere,
          style: MyStyles.semiBold18,
        ),
      ),
      body: Obx(() {
        if (taskDetailController.loadingCategories.value ||
            taskDetailController.businessUserCategoryList.value == null) {
          return Center(
            child: CircularProgressIndicator(
              color: AppColor.appPrimary,
            ),
          );
        }

        final categories =
            taskDetailController.businessUserCategoryList.value?.data?.data ??
                [];

        if (categories.isEmpty) {
          return const Center(
            child: Text('No categories available'),
          );
        }

        // Initialize TabController when categories are loaded
        if (tabController == null ||
            tabController!.length != categories.length) {
          tabController?.dispose();
          tabController = TabController(length: categories.length, vsync: this);

          // Initialize search controllers for each category
          for (var category in categories) {
            if (!searchControllers.containsKey(category.id)) {
              searchControllers[category.id!] = TextEditingController();
              searchTexts[category.id!] = "";
            }
          }
        }

        return Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TabBar(
                controller: tabController,
                isScrollable: categories.length > 3,
                indicator: UnderlineTabIndicator(
                  borderSide: const BorderSide(width: 0),
                  insets: EdgeInsets.zero,
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                indicatorWeight: 3,
                indicatorColor: const Color(0xFFD946EF),
                labelColor: const Color(0xFFD946EF),
                unselectedLabelColor: const Color(0xFF718096),
                labelStyle: MyStyles.semiBold15
                    .copyWith(color: const Color(0xFFD946EF)),
                unselectedLabelStyle: MyStyles.semiBold15
                    .copyWith(color: const Color(0xFF718096)),
                onTap: (index) {
                  taskDetailController.selectedCategoryIndex.value = index;
                  final categoryId = categories[index].id ?? "";
                  if (!taskDetailController.dynamicUserListByCategory
                      .containsKey(categoryId)) {
                    taskDetailController.getDynamicUserList(categoryId);
                  }
                },
                tabs: categories
                    .map((category) => Tab(
                          text: category.typeName ?? "Unknown",
                        ))
                    .toList(),
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: tabController,
                children: categories.map((category) {
                  return Obx(() {
                    final userList = taskDetailController
                        .dynamicUserListByCategory[category.id ?? ""];
                    final searchText = searchTexts[category.id] ?? "";

                    if (userList == null) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: AppColor.appPrimary,
                        ),
                      );
                    }

                    final filteredUsers = userList.data?.data
                            ?.where((user) =>
                                (user.name
                                        ?.toLowerCase()
                                        .contains(searchText.toLowerCase()) ??
                                    false) ||
                                (user.username
                                        ?.toLowerCase()
                                        .contains(searchText.toLowerCase()) ??
                                    false))
                            .toList() ??
                        [];

                    return assignTask(
                      filteredUsers,
                      category.id ?? "",
                      category.typeName ?? "Unknown",
                      (search) {
                        setState(() {
                          searchTexts[category.id!] = search;
                        });
                      },
                    );
                  });
                }).toList(),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget assignTask(List<UserData> list, String categoryId, String categoryName,
      Function(String) searchString) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: const Alignment(0.707, -0.707),
                end: const Alignment(-0.707, 0.707),
                colors: [
                  const Color(0xFFD946EF).withOpacity(0.1),
                  const Color(0xFFEC4899).withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFD946EF).withOpacity(0.2),
                width: 1,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 15),
            margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: TextFormField(
              controller: searchControllers[categoryId],
              maxLines: 1,
              onChanged: (val) {
                searchString(val);
              },
              textAlign: TextAlign.start,
              textAlignVertical: TextAlignVertical.center,
              decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Search by name/username',
                  hintStyle: TextStyle(
                      height: 0.5,
                      color: AppColor.greyLightText.withOpacity(0.8)),
                  suffixIcon: Icon(Icons.search,
                      color: const Color(0xFFD946EF).withOpacity(0.8))),
            ),
          ),
          if (taskDetailController.loadingUsers.value)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: CircularProgressIndicator(),
              ),
            )
          else if (list.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: Text('No users available'),
              ),
            )
          else
            ListView.builder(
                itemCount: list.length,
                shrinkWrap: true,
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                physics: const BouncingScrollPhysics(),
                itemBuilder: (context, index) {
                  final user = list[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          // User avatar with gradient
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment(0.707, -0.707),
                                end: Alignment(-0.707, 0.707),
                                colors: [
                                  Color(0xFFD946EF),
                                  Color(0xFFEC4899),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      const Color(0xFFD946EF).withOpacity(0.3),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                (user.name ?? 'U')
                                    .substring(0, 1)
                                    .toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          // User info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.name ?? 'Unknown',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF2D3748),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    if (user.role != null &&
                                        user.role!.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade100,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          user.role ?? '',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Assign button
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () async {
                                if (user.assigned) {
                                  return;
                                }
                                // Show confirmation dialog
                                final confirmed = await showDialog<bool>(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      title: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              gradient: const LinearGradient(
                                                begin: Alignment(0.707, -0.707),
                                                end: Alignment(-0.707, 0.707),
                                                colors: [
                                                  Color(0xFFD946EF),
                                                  Color(0xFFEC4899),
                                                ],
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: const Icon(
                                              Icons.person_add_rounded,
                                              color: Colors.white,
                                              size: 20,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          const Expanded(
                                            child: Text(
                                              'Confirm Assignment',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      content: Text(
                                        'Do you want to assign ${user.name ?? "this user"} to this task?',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF718096),
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(context).pop(false),
                                          child: Text(
                                            'Cancel',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              begin: Alignment(0.707, -0.707),
                                              end: Alignment(-0.707, 0.707),
                                              colors: [
                                                Color(0xFFD946EF),
                                                Color(0xFFEC4899),
                                              ],
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: TextButton(
                                            onPressed: () =>
                                                Navigator.of(context).pop(true),
                                            style: TextButton.styleFrom(
                                              foregroundColor: Colors.white,
                                            ),
                                            child: const Text(
                                              'Yes, Assign',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                );

                                if (confirmed == true) {
                                  await taskDetailController.assignDynamicUser(
                                    int.parse(taskId.toString()),
                                    user.userId ?? "",
                                    categoryId,
                                    user.name ?? "User",
                                  );
                                  setState(() {});
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 7,
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  gradient: user.assigned
                                      ? LinearGradient(
                                          begin: const Alignment(0.707, -0.707),
                                          end: const Alignment(-0.707, 0.707),
                                          colors: [
                                            const Color(0xFF22C55E)
                                                .withOpacity(0.8),
                                            const Color(0xFF16A34A)
                                                .withOpacity(0.8),
                                          ],
                                        )
                                      : const LinearGradient(
                                          begin: Alignment(0.707, -0.707),
                                          end: Alignment(-0.707, 0.707),
                                          colors: [
                                            Color(0xFFD946EF),
                                            Color(0xFFEC4899),
                                          ],
                                        ),
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: [
                                    BoxShadow(
                                      color: user.assigned
                                          ? const Color(0xFF22C55E)
                                              .withOpacity(0.3)
                                          : const Color(0xFFD946EF)
                                              .withOpacity(0.3),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      user.assigned
                                          ? Icons.check_rounded
                                          : Icons.person_add_rounded,
                                      color: Colors.white,
                                      size: 14,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      user.assigned
                                          ? 'Already Assigned'
                                          : MyStrings.assignNow,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
        ],
      ),
    );
  }
}
