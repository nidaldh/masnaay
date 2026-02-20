import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

class BaseScreen extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget> actions;
  final List<Widget> floatingActionButtons;
  final Widget? drawer;
  final bool paddingTop;
  final bool paddingBottom;

  const BaseScreen({
    required this.title,
    required this.body,
    this.actions = const [],
    this.floatingActionButtons = const [],
    this.paddingTop = false,
    this.paddingBottom = false,
    this.drawer,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: TextStyle(
            fontSize: Sizes.textSize_20,
            color: Colors.white,
            fontWeight: FontWeight.w400,
          ),
        ),
        backgroundColor: Colors.blueGrey,
        actions: actions,
        centerTitle: true,
      ),
      drawer: drawer,
      body: Padding(
        padding: EdgeInsets.only(
          top: paddingTop ? Sizes.paddingAll_8 : 0,
          left: Sizes.paddingAll_8,
          right: Sizes.paddingAll_8,
          bottom: paddingBottom ? Sizes.paddingAll_8 : 0,
        ),
        child: body,
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: floatingActionButtons,
      ),
    );
  }
}
