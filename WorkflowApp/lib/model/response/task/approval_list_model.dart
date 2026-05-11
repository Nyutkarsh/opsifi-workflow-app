class ApprovalListModel {
  bool? success;
  String? msg;
  ApprovalData? data;

  ApprovalListModel({this.success, this.msg, this.data});

  ApprovalListModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    msg = json['msg'];
    data = json['data'] != null ? ApprovalData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['msg'] = msg;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class ApprovalData {
  List<ApprovalItem>? approvals;
  Pagination? pagination;

  ApprovalData({this.approvals, this.pagination});

  ApprovalData.fromJson(Map<String, dynamic> json) {
    if (json['approvals'] != null) {
      approvals = <ApprovalItem>[];
      json['approvals'].forEach((v) {
        approvals!.add(ApprovalItem.fromJson(v));
      });
    }
    pagination = json['pagination'] != null
        ? Pagination.fromJson(json['pagination'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (approvals != null) {
      data['approvals'] = approvals!.map((v) => v.toJson()).toList();
    }
    if (pagination != null) {
      data['pagination'] = pagination!.toJson();
    }
    return data;
  }
}

class ApprovalItem {
  int? id;
  int? teamId;
  int? status;
  int? isDeleted;
  String? createdAt;
  TeamDetails? teamDetails;

  ApprovalItem({
    this.id,
    this.teamId,
    this.status,
    this.isDeleted,
    this.createdAt,
    this.teamDetails,
  });

  ApprovalItem.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    teamId = json['team_id'];
    status = json['status'];
    isDeleted = json['is_deleted'];
    createdAt = json['created_at'];
    teamDetails = json['team_details'] != null
        ? TeamDetails.fromJson(json['team_details'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['team_id'] = teamId;
    data['status'] = status;
    data['is_deleted'] = isDeleted;
    data['created_at'] = createdAt;
    if (teamDetails != null) {
      data['team_details'] = teamDetails!.toJson();
    }
    return data;
  }
}

class TeamDetails {
  String? userId;
  String? name;
  String? username;
  String? userType;
  String? role;

  TeamDetails({
    this.userId,
    this.name,
    this.username,
    this.userType,
    this.role,
  });

  TeamDetails.fromJson(Map<String, dynamic> json) {
    userId = json['user_id']?.toString();
    name = json['name'];
    username = json['username'];
    userType = json['user_type']?.toString();
    role = json['role'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['user_id'] = userId;
    data['name'] = name;
    data['username'] = username;
    data['user_type'] = userType;
    data['role'] = role;
    return data;
  }
}

class Pagination {
  int? total;
  int? page;
  int? pageSize;
  int? totalPages;

  Pagination({this.total, this.page, this.pageSize, this.totalPages});

  Pagination.fromJson(Map<String, dynamic> json) {
    total = json['total'];
    page = json['page'];
    pageSize = json['pageSize'];
    totalPages = json['totalPages'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['total'] = total;
    data['page'] = page;
    data['pageSize'] = pageSize;
    data['totalPages'] = totalPages;
    return data;
  }
}
