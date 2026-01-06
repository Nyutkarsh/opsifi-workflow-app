import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../../../utils/strings.dart';
import '../../../utils/styles.dart';

class PDFScreen extends StatefulWidget {
  const PDFScreen({super.key});

  @override
  State<PDFScreen> createState() => _PDFScreenState();
}

class _PDFScreenState extends State<PDFScreen> {
  var imgArgument;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if (Get.arguments != null) {
      imgArgument = Get.arguments;
      print(imgArgument);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text(
          imgArgument!.split("/").last ?? "Pdf",maxLines: 2,
          style: MyStyles.semiBold14,
        ),
      ),
      body: SizedBox(
          height: MediaQuery.of(context).size.height - 200,
          child: SfPdfViewer.network(imgArgument)),
    );
  }
}
