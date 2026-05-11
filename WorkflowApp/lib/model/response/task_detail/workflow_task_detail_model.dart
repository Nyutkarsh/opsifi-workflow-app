import 'dart:convert';

WorkflowTaskDetailModel workflowTaskDetailModelFromJson(String str) =>
    WorkflowTaskDetailModel.fromJson(json.decode(str));

String workflowTaskDetailModelToJson(WorkflowTaskDetailModel data) =>
    json.encode(data.toJson());

class WorkflowTaskDetailModel {
  final bool? success;
  final String? msg;
  final WorkflowData? data;

  WorkflowTaskDetailModel({
    this.success,
    this.msg,
    this.data,
  });

  factory WorkflowTaskDetailModel.fromJson(Map<String, dynamic> json) =>
      WorkflowTaskDetailModel(
        success: json["success"],
        msg: json["msg"],
        data: json["data"] == null ? null : WorkflowData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "msg": msg,
        "data": data?.toJson(),
      };
}

class WorkflowData {
  final WorkflowTask? task;
  final Workflow? workflow;
  final List<WorkflowStep>? workflowSteps;

  WorkflowData({
    this.task,
    this.workflow,
    this.workflowSteps,
  });

  factory WorkflowData.fromJson(Map<String, dynamic> json) => WorkflowData(
        task: json["task"] == null ? null : WorkflowTask.fromJson(json["task"]),
        workflow: json["workflow"] == null
            ? null
            : Workflow.fromJson(json["workflow"]),
        workflowSteps: json["workflow_steps"] == null
            ? []
            : List<WorkflowStep>.from(
                json["workflow_steps"]!.map((x) => WorkflowStep.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "task": task?.toJson(),
        "workflow": workflow?.toJson(),
        "workflow_steps": workflowSteps == null
            ? []
            : List<dynamic>.from(workflowSteps!.map((x) => x.toJson())),
      };
}

class WorkflowTask {
  final int? taskId;
  final String? taskName;
  final String? taskDescription;
  final String? startDate;
  final String? endDate;
  final String? priority;
  final String? taskType;

  WorkflowTask({
    this.taskId,
    this.taskName,
    this.taskDescription,
    this.startDate,
    this.endDate,
    this.priority,
    this.taskType,
  });

  factory WorkflowTask.fromJson(Map<String, dynamic> json) => WorkflowTask(
        taskId: json["task_id"],
        taskName: json["task_name"]?.toString(),
        taskDescription: json["task_description"]?.toString(),
        startDate: json["start_date"]?.toString(),
        endDate: json["end_date"]?.toString(),
        priority: json["priority"]?.toString(),
        taskType: json["task_type"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "task_id": taskId,
        "task_name": taskName,
        "task_description": taskDescription,
        "start_date": startDate,
        "end_date": endDate,
        "priority": priority,
        "task_type": taskType,
      };
}

class Workflow {
  final int? workflowId;
  final String? workflowName;
  final String? workflowDescription;
  final int? totalSteps;
  final int? completedSteps;
  final int? startedSteps;
  final int? progressPercentage;

  Workflow({
    this.workflowId,
    this.workflowName,
    this.workflowDescription,
    this.totalSteps,
    this.completedSteps,
    this.startedSteps,
    this.progressPercentage,
  });

  factory Workflow.fromJson(Map<String, dynamic> json) => Workflow(
        workflowId: json["workflow_id"],
        workflowName: json["workflow_name"]?.toString(),
        workflowDescription: json["workflow_description"]?.toString(),
        totalSteps: json["total_steps"],
        completedSteps: json["completed_steps"],
        startedSteps: json["started_steps"],
        progressPercentage: json["progress_percentage"],
      );

  Map<String, dynamic> toJson() => {
        "workflow_id": workflowId,
        "workflow_name": workflowName,
        "workflow_description": workflowDescription,
        "total_steps": totalSteps,
        "completed_steps": completedSteps,
        "started_steps": startedSteps,
        "progress_percentage": progressPercentage,
      };
}

class WorkflowStep {
  final int? stepNumber;
  final String? workflowType;
  final String? teamId;
  final String? facilityId;
  final String? facilityName;
  final String? facilityAddress;
  final String? userName;
  final bool? isStepStarted;
  final AssignedUser? assignedUser;

  WorkflowStep({
    this.stepNumber,
    this.workflowType,
    this.teamId,
    this.facilityId,
    this.facilityName,
    this.facilityAddress,
    this.userName,
    this.isStepStarted,
    this.assignedUser,
  });

  factory WorkflowStep.fromJson(Map<String, dynamic> json) => WorkflowStep(
        stepNumber: json["step_number"],
        workflowType: json["workflow_type"]?.toString(),
        teamId: json["team_id"]?.toString(),
        facilityId: json["facility_id"]?.toString(),
        facilityName: json["facility_name"]?.toString(),
        facilityAddress: json["facility_address"]?.toString(),
        userName: json["user_name"]?.toString(),
        isStepStarted: json["isStepStarted"],
        assignedUser: json["assigned_user"] == null
            ? null
            : AssignedUser.fromJson(json["assigned_user"]),
      );

  Map<String, dynamic> toJson() => {
        "step_number": stepNumber,
        "workflow_type": workflowType,
        "team_id": teamId,
        "facility_id": facilityId,
        "facility_name": facilityName,
        "facility_address": facilityAddress,
        "user_name": userName,
        "isStepStarted": isStepStarted,
        "assigned_user": assignedUser?.toJson(),
      };
}

class AssignedUser {
  final int? userId;
  final String? userName;
  final String? userEmail;
  final String? userMobile;
  final int? userType;
  final String? userTypeName;
  final int? storeId;
  final int? userStoreId;
  final int? assignedStoreId;
  final String? assignmentStatus;
  final String? subStatus;
  final String? completedAt;
  final String? closedAt;
  final bool? isAssigned;
  final int? taskAssignId;
  final String? taskScheduleId;
  final List<dynamic>? checklist;
  final StoreData? storeData;
  final DepartmentData? departmentData;

  AssignedUser({
    this.userId,
    this.userName,
    this.userEmail,
    this.userMobile,
    this.userType,
    this.userTypeName,
    this.storeId,
    this.userStoreId,
    this.assignedStoreId,
    this.assignmentStatus,
    this.subStatus,
    this.completedAt,
    this.closedAt,
    this.isAssigned,
    this.taskAssignId,
    this.taskScheduleId,
    this.checklist,
    this.storeData,
    this.departmentData,
  });

  factory AssignedUser.fromJson(Map<String, dynamic> json) => AssignedUser(
        userId: json["user_id"] is String
            ? int.tryParse(json["user_id"])
            : json["user_id"],
        userName: json["user_name"]?.toString(),
        userEmail: json["user_email"]?.toString(),
        userMobile: json["user_mobile"]?.toString(),
        userType: json["user_type"] is String
            ? int.tryParse(json["user_type"])
            : json["user_type"],
        userTypeName: json["user_type_name"]?.toString(),
        storeId: json["store_id"] is String
            ? int.tryParse(json["store_id"])
            : json["store_id"],
        userStoreId: json["user_store_id"] is String
            ? int.tryParse(json["user_store_id"])
            : json["user_store_id"],
        assignedStoreId: json["assigned_store_id"] is String
            ? int.tryParse(json["assigned_store_id"])
            : json["assigned_store_id"],
        assignmentStatus: json["assignment_status"]?.toString(),
        subStatus: json["sub_status"]?.toString(),
        completedAt: json["completed_at"]?.toString(),
        closedAt: json["closed_at"]?.toString(),
        isAssigned: json["isAssigned"],
        taskAssignId: json["task_assign_id"] is String
            ? int.tryParse(json["task_assign_id"])
            : json["task_assign_id"],
        taskScheduleId: json["task_schedule_id"]?.toString(),
        checklist: json["checklist"] == null
            ? null
            : (json["checklist"] is String
                ? jsonDecode(json["checklist"]) as List<dynamic>
                : json["checklist"] as List<dynamic>),
        storeData: json["store_data"] == null
            ? null
            : StoreData.fromJson(json["store_data"]),
        departmentData: json["department_data"] == null
            ? null
            : DepartmentData.fromJson(json["department_data"]),
      );

  Map<String, dynamic> toJson() => {
        "user_id": userId,
        "user_name": userName,
        "user_email": userEmail,
        "user_mobile": userMobile,
        "user_type": userType,
        "user_type_name": userTypeName,
        "store_id": storeId,
        "user_store_id": userStoreId,
        "assigned_store_id": assignedStoreId,
        "assignment_status": assignmentStatus,
        "sub_status": subStatus,
        "completed_at": completedAt,
        "closed_at": closedAt,
        "isAssigned": isAssigned,
        "task_assign_id": taskAssignId,
        "task_schedule_id": taskScheduleId,
        "checklist": checklist,
        "store_data": storeData?.toJson(),
        "department_data": departmentData?.toJson(),
      };
}

class StoreData {
  final int? id;
  final String? storeId;
  final String? storeName;
  final String? address;

  StoreData({
    this.id,
    this.storeId,
    this.storeName,
    this.address,
  });

  factory StoreData.fromJson(Map<String, dynamic> json) => StoreData(
        id: json["id"],
        storeId: json["store_id"]?.toString(),
        storeName: json["store_name"]?.toString(),
        address: json["address"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "store_id": storeId,
        "store_name": storeName,
        "address": address,
      };
}

class DepartmentData {
  final int? departmentId;
  final String? name;
  final String? uniqueId;

  DepartmentData({
    this.departmentId,
    this.name,
    this.uniqueId,
  });

  factory DepartmentData.fromJson(Map<String, dynamic> json) => DepartmentData(
        departmentId: json["department_id"],
        name: json["name"]?.toString(),
        uniqueId: json["unique_id"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "department_id": departmentId,
        "name": name,
        "unique_id": uniqueId,
      };
}
