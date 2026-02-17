import 'package:flutter/material.dart';

AppBar buildMyAppBar({
  required String title,
  bool implyLeading = true,
  List<Widget>? actions,
}) {
  return AppBar(
    automaticallyImplyLeading: implyLeading,
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    centerTitle: true,
    actionsPadding: const EdgeInsets.only(right: 6),
    actions: actions,
  );
}