import 'package:flutter/material.dart';

class TravelDocumentsScreen extends StatelessWidget {
  const TravelDocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Travel documents')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _DocumentItem(title: 'Passport copy', subtitle: 'Verified'),
          _DocumentItem(title: 'E-ticket', subtitle: 'Ready for download'),
          _DocumentItem(
              title: 'Visa approval letter', subtitle: 'Pending review'),
        ],
      ),
    );
  }
}

class _DocumentItem extends StatelessWidget {
  const _DocumentItem({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const Icon(Icons.file_present_outlined),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.download_outlined),
      ),
    );
  }
}
