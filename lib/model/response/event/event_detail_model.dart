import 'dart:convert';

EventDetailModel eventDetailModelFromJson(String str) =>
    EventDetailModel.fromJson(json.decode(str));

String eventDetailModelToJson(EventDetailModel data) =>
    json.encode(data.toJson());

class EventDetailModel {
  int? status;
  int? responseCode;
  bool? success;
  String? message;
  Data? data;
  dynamic err;

  EventDetailModel({
    this.status,
    this.responseCode,
    this.success,
    this.message,
    this.data,
    this.err,
  });

  factory EventDetailModel.fromJson(Map<String, dynamic> json) =>
      EventDetailModel(
        status: json["status"],
        responseCode: json["responseCode"],
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
        err: json["err"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "responseCode": responseCode,
        "success": success,
        "message": message,
        "data": data?.toJson(),
        "err": err,
      };
}

class Data {
  List<EventFile>? eventFile;
  int? id;
  String? eventName;
  String? eventDescription;
  String? finalReportLink;
  DateTime? eventStartDate;
  DateTime? eventEndDate;
  String? status;
  bool? isMrpRequired;
  int? storeId;
  int? is_qrenabled;
  Authority? authority;

  Data(
      {this.eventFile,
      this.id,
      this.isMrpRequired,
      this.eventName,
      this.eventDescription,
      this.finalReportLink,
      this.eventStartDate,
      this.eventEndDate,
      this.status,
      this.storeId,
      this.authority,
      this.is_qrenabled});

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        eventFile: json["event_file"] == null
            ? []
            : List<EventFile>.from(
                json["event_file"]!.map((x) => EventFile.fromJson(x))),
        id: json["id"],
        eventName: json["event_name"],
        eventDescription: json["event_description"],
        finalReportLink: json["final_report_link"],
        eventStartDate: json["event_start_date"] == null
            ? null
            : DateTime.parse(json["event_start_date"]),
        eventEndDate: json["event_end_date"] == null
            ? null
            : DateTime.parse(json["event_end_date"]),
        status: json["status"],
        storeId: json["store_id"],
        isMrpRequired: json["is_mrp_required"] == 1,
        is_qrenabled: json["is_qrenabled"],
        authority: json["authority"] == null
            ? null
            : Authority.fromJson(json["authority"]),
      );

  Map<String, dynamic> toJson() => {
        "event_file": eventFile == null
            ? []
            : List<dynamic>.from(eventFile!.map((x) => x.toJson())),
        "id": id,
        "event_name": eventName,
        "event_description": eventDescription,
        "final_report_link": finalReportLink,
        "event_start_date": eventStartDate?.toIso8601String(),
        "event_end_date": eventEndDate?.toIso8601String(),
        "status": status,
        "store_id": storeId,
        "isMrpRequired": isMrpRequired,
        "is_qrenabled": is_qrenabled,
        "authority": authority?.toJson(),
      };
}

class Authority {
  int? userId;
  String? eventAuthority;

  Authority({
    this.userId,
    this.eventAuthority,
  });

  factory Authority.fromJson(Map<String, dynamic> json) => Authority(
        userId: json["user_id"],
        eventAuthority: json["event_authority"],
      );

  Map<String, dynamic> toJson() => {
        "user_id": userId,
        "event_authority": eventAuthority,
      };
}

class EventFile {
  String? eventFile;

  EventFile({
    this.eventFile,
  });

  factory EventFile.fromJson(Map<String, dynamic> json) => EventFile(
        eventFile: json["event_file"],
      );

  Map<String, dynamic> toJson() => {
        "event_file": eventFile,
      };
}
