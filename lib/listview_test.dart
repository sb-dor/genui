import 'package:flutter/material.dart';

void main() {
  runApp(ListviewTestApp());
}

class ListviewTestApp extends StatefulWidget {
  const ListviewTestApp({super.key});

  @override
  State<ListviewTestApp> createState() => _ListviewTestAppState();
}

class _ListviewTestAppState extends State<ListviewTestApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(showPerformanceOverlay: true, home: _ListViewTest());
  }
}

class _ListViewTest extends StatefulWidget {
  const _ListViewTest();

  @override
  State<_ListViewTest> createState() => _ListViewTestState();
}

class _ListViewTestState extends State<_ListViewTest> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      // Example 1:
      // body: CustomScrollView(
      //         slivers: [
      //           SliverFixedExtentList.builder(
      //             itemExtent: 50,
      //             itemCount: 1000,
      //             itemBuilder: (context, index) => _ListItem(index: index),
      //           ),
      //           SliverList.builder(itemBuilder: (context, index) => _ListItem(index: index)),
      //           SliverList.list(children: [...List.generate(1000, (index) => _ListItem(index: index))]),
      //         ],
      //       ),

      // Example 2:
      // body: ListView(children: [...List.generate(100, (index) => _ListItem(index: index))]),

      // Example 3:
      body: ListView.builder(
        itemCount: 1000,
        itemBuilder: (context, index) => _ListItem(index: index),
      ),
    );
  }
}

class _ListItem extends StatelessWidget {
  const _ListItem({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return ListTile(title: Text("ListTile number: $index"));
  }
}
