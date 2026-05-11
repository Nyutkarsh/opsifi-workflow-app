class WorkflowListModel {
  final int? status;
  final int? responseCode;
  final bool? success;
  final String? message;
  final WorkflowData? data;
  final dynamic err;

  WorkflowListModel({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
    this.err,
  });

  factory WorkflowListModel.fromJson(Map<String, dynamic> json) {
    return WorkflowListModel(
      status: json["status"],
      responseCode: json["responseCode"],
      success: json["success"],
      message: json["message"],
      data: json["data"] != null ? WorkflowData.fromJson(json["data"]) : null,
      err: json["err"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "status": status,
      "responseCode": responseCode,
      "success": success,
      "message": message,
      "data": data?.toJson(),
      "err": err,
    };
  }
}

class WorkflowData {
  final List<WorkflowItem>? data;
  final WorkflowMeta? meta;

  WorkflowData({
    this.data,
    this.meta,
  });

  factory WorkflowData.fromJson(Map<String, dynamic> json) {
    return WorkflowData(
      data: json["data"] != null
          ? List<WorkflowItem>.from(
              json["data"].map((x) => WorkflowItem.fromJson(x)))
          : null,
      meta: json["meta"] != null ? WorkflowMeta.fromJson(json["meta"]) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "data": data?.map((x) => x.toJson()).toList(),
      "meta": meta?.toJson(),
    };
  }
}

class WorkflowItem {
  final WorkflowFlow? flow;
  final List<WorkflowChecklistStep>? checklist;
  final int? id;
  final String? workflowName;
  final int? status;
  final int? deleteFlag;
  final String? createtime;
  final String? updatetime;

  WorkflowItem({
    this.flow,
    this.checklist,
    this.id,
    this.workflowName,
    this.status,
    this.deleteFlag,
    this.createtime,
    this.updatetime,
  });

  factory WorkflowItem.fromJson(Map<String, dynamic> json) {
    return WorkflowItem(
      flow: json["flow"] != null ? WorkflowFlow.fromJson(json["flow"]) : null,
      checklist: json["checklist"] != null
          ? List<WorkflowChecklistStep>.from(
              json["checklist"].map((x) => WorkflowChecklistStep.fromJson(x)))
          : null,
      id: json["id"],
      workflowName: json["workflow_name"],
      status: json["status"],
      deleteFlag: json["delete_flag"],
      createtime: json["createtime"],
      updatetime: json["updatetime"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "flow": flow?.toJson(),
      if (checklist != null)
        "checklist": checklist?.map((x) => x.toJson()).toList(),
      "id": id,
      "workflow_name": workflowName,
      "status": status,
      "delete_flag": deleteFlag,
      "createtime": createtime,
      "updatetime": updatetime,
    };
  }
}

class WorkflowFlow {
  final List<WorkflowStepItem>? workflowSteps;

  WorkflowFlow({
    this.workflowSteps,
  });

  factory WorkflowFlow.fromJson(Map<String, dynamic> json) {
    return WorkflowFlow(
      workflowSteps: json["workflowSteps"] != null
          ? List<WorkflowStepItem>.from(
              json["workflowSteps"].map((x) => WorkflowStepItem.fromJson(x)))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "workflowSteps": workflowSteps?.map((x) => x.toJson()).toList(),
    };
  }
}

class WorkflowStepItem {
  final String? stepTitle;
  final String? workflowType;
  final String? teamId;
  final String? facilityId;
  final String? teamName;
  final String? facilityName;
  final String? storeId;
  final String? departmentId;
  final String? storeName;
  final String? departmentName;

  WorkflowStepItem({
    this.stepTitle,
    this.workflowType,
    this.teamId,
    this.facilityId,
    this.teamName,
    this.facilityName,
    this.storeId,
    this.departmentId,
    this.storeName,
    this.departmentName,
  });

  factory WorkflowStepItem.fromJson(Map<String, dynamic> json) {
    return WorkflowStepItem(
      stepTitle: json["step_title"],
      workflowType: json["workflow_type"],
      teamId: json["team_id"],
      facilityId: json["facility_id"],
      teamName: json["team_name"],
      facilityName: json["facility_name"],
      storeId: json["store_id"]?.toString(),
      departmentId: json["department_id"]?.toString(),
      storeName: json["store_name"],
      departmentName: json["department_name"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (stepTitle != null) "step_title": stepTitle,
      "workflow_type": workflowType,
      if (teamId != null) "team_id": teamId,
      if (facilityId != null) "facility_id": facilityId,
      if (teamName != null) "team_name": teamName,
      if (facilityName != null) "facility_name": facilityName,
      if (storeId != null) "store_id": storeId,
      if (departmentId != null) "department_id": departmentId,
      if (storeName != null) "store_name": storeName,
      if (departmentName != null) "department_name": departmentName,
    };
  }
}

class WorkflowChecklistStep {
  final int? step;
  final List<ChecklistItem>? checklist;

  WorkflowChecklistStep({
    this.step,
    this.checklist,
  });

  factory WorkflowChecklistStep.fromJson(Map<String, dynamic> json) {
    return WorkflowChecklistStep(
      step: json["step"],
      checklist: json["checklist"] != null
          ? List<ChecklistItem>.from(
              json["checklist"].map((x) => ChecklistItem.fromJson(x)))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "step": step,
      if (checklist != null)
        "checklist": checklist?.map((x) => x.toJson()).toList(),
    };
  }
}

class ChecklistItem {
  final String? name;
  final bool? completed;

  ChecklistItem({
    this.name,
    this.completed,
  });

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      name: json["name"],
      completed: json["completed"] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "completed": completed ?? false,
    };
  }
}

class WorkflowMeta {
  final int? page;
  final int? pageSize;
  final int? total;
  final int? totalPages;

  WorkflowMeta({
    this.page,
    this.pageSize,
    this.total,
    this.totalPages,
  });

  factory WorkflowMeta.fromJson(Map<String, dynamic> json) {
    return WorkflowMeta(
      page: json["page"],
      pageSize: json["pageSize"],
      total: json["total"],
      totalPages: json["totalPages"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "page": page,
      "pageSize": pageSize,
      "total": total,
      "totalPages": totalPages,
    };
  }
}
