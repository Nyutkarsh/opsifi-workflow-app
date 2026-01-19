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
  final int? id;
  final String? workflowName;
  final int? status;
  final int? deleteFlag;
  final String? createtime;
  final String? updatetime;

  WorkflowItem({
    this.flow,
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
  final String? workflowType;
  final String? teamId;
  final String? facilityId;

  WorkflowStepItem({
    this.workflowType,
    this.teamId,
    this.facilityId,
  });

  factory WorkflowStepItem.fromJson(Map<String, dynamic> json) {
    return WorkflowStepItem(
      workflowType: json["workflow_type"],
      teamId: json["team_id"],
      facilityId: json["facility_id"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "workflow_type": workflowType,
      if (teamId != null) "team_id": teamId,
      if (facilityId != null) "facility_id": facilityId,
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
