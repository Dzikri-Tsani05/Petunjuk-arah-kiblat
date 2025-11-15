import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("About")),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Qiblah App",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text("Aplikasi tugas minimal - Petunjuk Arah Kiblat"),
            SizedBox(height: 12),
            Text("© 2025 Dzikri Tsani Ramadhan Nurjamil - 23552011367"),
          ],
        ),
      ),
    );
  }
}
