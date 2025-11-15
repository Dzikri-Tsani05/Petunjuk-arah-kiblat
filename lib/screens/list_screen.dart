import 'package:flutter/material.dart';

class ListScreen extends StatelessWidget {
  const ListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = List.generate(20, (i) => "Informasi #${i + 1}");

    return Scaffold(
      appBar: AppBar(title: const Text("List Informasi")),
      body: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, i) => ListTile(title: Text(items[i])),
      ),
    );
  }
}
