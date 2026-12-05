import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ReleasedCandidateDocumentsScreen extends StatelessWidget {
  final String candidateName;
  final Map<String, dynamic> data;

  const ReleasedCandidateDocumentsScreen({
    super.key,
    required this.candidateName,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final documents = <String, String>{
      'Passport': _value(data['passportUrl']),
      'Medical certificate': _value(data['medicalUrl']),
      'Resume': _value(data['resumeUrl']),
      'Additional document': _value(data['additionalUrl']),
      'Good conduct certificate': _value(data['goodConductUrl']),
      'Other document': _value(data['otherDocumentUrl']),
      'National ID front': _value(data['nationalIdFrontUrl']),
      'National ID back': _value(data['nationalIdBackUrl']),
    };
    final nestedDocuments = data['documents'];
    if (nestedDocuments is Map) {
      documents['Candidate CV'] = _value(nestedDocuments['cv']);
      documents['National ID'] = _value(nestedDocuments['nationalId']);
      documents['Passport photo'] = _value(nestedDocuments['passportPhoto']);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Candidate Documents')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['fullName']?.toString().isNotEmpty == true
                        ? data['fullName'].toString()
                        : candidateName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Candidate code: ${_value(data['candidateId'])}'),
                  Text('Email: ${_value(data['email'])}'),
                  Text('Phone: ${_value(data['phone'])}'),
                  Text('Nationality: ${_value(data['nationality'])}'),
                  Text('ID number: ${_value(data['idNumber'])}'),
                  Text('Date of birth: ${_value(data['dateOfBirth'])}'),
                  Text('Gender: ${_value(data['gender'])}'),
                  Text('Education: ${_value(data['education'])}'),
                  Text('County: ${_value(data['county'])}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Released documents',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...documents.entries
              .map((entry) => _documentTile(context, entry.key, entry.value)),
        ],
      ),
    );
  }

  Widget _documentTile(BuildContext context, String label, String url) {
    final available = url.isNotEmpty;
    return Card(
      child: ListTile(
        leading:
            Icon(available ? Icons.description : Icons.description_outlined),
        title: Text(label),
        subtitle:
            Text(available ? 'Available for visa processing' : 'Not provided'),
        trailing: available
            ? IconButton(
                tooltip: 'Open document',
                icon: const Icon(Icons.open_in_new),
                onPressed: () async {
                  final uri = Uri.tryParse(url);
                  if (uri != null && await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  } else if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Unable to open this document')),
                    );
                  }
                },
              )
            : null,
      ),
    );
  }

  static String _value(dynamic value) => value?.toString().trim() ?? '';
}
