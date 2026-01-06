class DepartmentDetailModel {
  int? status;
  int? responseCode;
  bool? success;
  String? message;
  Data? data;
  dynamic err;

  DepartmentDetailModel(
      {this.status,
        this.responseCode,
        this.success,
        this.message,
        this.data,
        this.err});

  DepartmentDetailModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    responseCode = json['responseCode'];
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
    err = json['err'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['responseCode'] = this.responseCode;
    data['success'] = this.success;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['err'] = this.err;
    return data;
  }
}

class Data {
  int? departmentId;
  String? name;
  String? uniqueId;
  bool? activeFlag;
  bool? isHeadOffice;
  int? deleteFlag;
  String? createtime;
  String? updatetime;
  String? mysqltime;
  List<SubDepartment>? subDepartment;

  Data(
      {this.departmentId,
        this.name,
        this.uniqueId,
        this.activeFlag,
        this.isHeadOffice,
        this.deleteFlag,
        this.createtime,
        this.updatetime,
        this.mysqltime,
        this.subDepartment});

  Data.fromJson(Map<String, dynamic> json) {
    departmentId = json['department_id'];
    name = json['name'];
    uniqueId = json['unique_id'];
    activeFlag = json['active_flag'];
    isHeadOffice = json['is_head_office'];
    deleteFlag = json['delete_flag'];
    createtime = json['createtime'];
    updatetime = json['updatetime'];
    mysqltime = json['mysqltime'];
    if (json['sub_department'] != null) {
      subDepartment = <SubDepartment>[];
      json['sub_department'].forEach((v) {
        subDepartment!.add(new SubDepartment.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['department_id'] = this.departmentId;
    data['name'] = this.name;
    data['unique_id'] = this.uniqueId;
    data['active_flag'] = this.activeFlag;
    data['is_head_office'] = this.isHeadOffice;
    data['delete_flag'] = this.deleteFlag;
    data['createtime'] = this.createtime;
    data['updatetime'] = this.updatetime;
    data['mysqltime'] = this.mysqltime;
    if (this.subDepartment != null) {
      data['sub_department'] =
          this.subDepartment!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class SubDepartment {
  int? subDepartmentId;
  String? name;
  int? departmentId;
  int? isDelete;
  String? createdAt;
  String? updatedAt;
  String? mysqltime;

  SubDepartment(
      {this.subDepartmentId,
        this.name,
        this.departmentId,
        this.isDelete,
        this.createdAt,
        this.updatedAt,
        this.mysqltime});

  SubDepartment.fromJson(Map<String, dynamic> json) {
    subDepartmentId = json['sub_department_id'];
    name = json['name'];
    departmentId = json['department_id'];
    isDelete = json['is_delete'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    mysqltime = json['mysqltime'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['sub_department_id'] = this.subDepartmentId;
    data['name'] = this.name;
    data['department_id'] = this.departmentId;
    data['is_delete'] = this.isDelete;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['mysqltime'] = this.mysqltime;
    return data;
  }
}