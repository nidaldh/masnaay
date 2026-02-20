import 'package:flutter/material.dart';

class BaseScreen extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget> actions;
  final List<Widget> floatingActionButtons;
  final Widget? drawer;

  const BaseScreen({
    required this.title,
    required this.body,
    this.actions = const [],
    this.floatingActionButtons = const [],
    this.drawer,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.blueGrey,
        actions: actions,
        centerTitle: true,
      ),
      drawer: drawer,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: body,
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: floatingActionButtons,
      ),
    );
  }
}
