import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class ViewImage extends StatelessWidget {
  const ViewImage({
    required this.url,
    super.key});
  final String url;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(child: Image.network(url, fit: BoxFit.fill,))
        ],
      ),
    );
  }
}