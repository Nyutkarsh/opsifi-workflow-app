import 'package:bkd_flutter/utils/global.dart';

String addStoreIdWithApi(String url,
    {bool? isAmpersand = false, String? date}) {
  if (Globals.storeId != 0 && Globals.storeId.toString().isNotEmpty) {
    if (isAmpersand!) {
      return '$url&store_id=${Globals.storeId.toString()}&date=${date ?? Globals.date.toString()}';
    } else {
      return '$url?store_id=${Globals.storeId.toString()}&date=${Globals.date.toString()}';
    }
  } else {
    return '$url?date=${Globals.date.toString()}';
  }
}
