import 'package:flutter/material.dart';

class ZoneStoreDetailModelClass {
  int? status;
  int? responseCode;
  bool? success;
  String? message;
  List<ZoneData>? data;
  dynamic err;

  ZoneStoreDetailModelClass(
      {this.status,
      this.responseCode,
      this.success,
      this.message,
      this.data,
      this.err});

  ZoneStoreDetailModelClass.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    responseCode = json['responseCode'];
    success = json['success'];
    message = json['message'];
    if (json['data'] != null) {
      data = <ZoneData>[];
      json['data'].forEach((v) {
        data!.add(new ZoneData.fromJson(v));
      });
    }
    err = json['err'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['responseCode'] = this.responseCode;
    data['success'] = this.success;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['err'] = this.err;
    return data;
  }
}

class ZoneData {
  Store? store;
  bool? isLoad;
  List<Grid>? grid;

  ZoneData({this.store, this.grid, this.isLoad});

  ZoneData.fromJson(Map<String, dynamic> json) {
    store = json['store'] != null ? new Store.fromJson(json['store']) : null;
    isLoad = json['isLoad'] ?? false;
    if (json['grid'] != null) {
      grid = <Grid>[];
      json['grid'].forEach((v) {
        grid!.add(new Grid.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['isLoad'] = this.isLoad;
    if (this.store != null) {
      data['store'] = this.store!.toJson();
    }
    if (this.grid != null) {
      data['grid'] = this.grid!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Store {
  int? id;
  String? storeId;
  String? storeName;
  bool? isPrimary;

  Store({this.id, this.storeId, this.storeName,this.isPrimary});

  Store.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    storeId = json['store_id'];
    storeName = json['store_name'];
    isPrimary = json['is_primary'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['store_id'] = this.storeId;
    data['store_name'] = this.storeName;
    data['is_primary'] = this.isPrimary;
    return data;
  }
}

class Grid {
  String? key;
  int? value;

  Grid({this.key, this.value});

  Grid.fromJson(Map<String, dynamic> json) {
    key = json['key'];
    value = json['value'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['key'] = this.key;
    data['value'] = this.value;
    return data;
  }
}
