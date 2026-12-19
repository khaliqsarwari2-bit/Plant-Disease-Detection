import 'package:flutter/material.dart';

class NewsPage extends StatelessWidget {
  const NewsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Agriculture News')),
      body: const Center(
          child: Padding(
              padding: EdgeInsets.all(28),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.newspaper_outlined, size: 64, color: Colors.green),
                SizedBox(height: 16),
                Text('Agriculture news',
                    style:
                        TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text(
                    'This module is ready for a news provider. Configure a trusted agriculture news API to load live articles.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54))
              ]))));
}
