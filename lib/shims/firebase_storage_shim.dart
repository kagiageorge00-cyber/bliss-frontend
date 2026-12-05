import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

class UploadTaskSnapshot {
  final String url;
  UploadTaskSnapshot(this.url);
  Future<String> getDownloadURL() async => url;
}

class Reference {
  final String path;
  Reference(this.path);

  Reference child(String childPath) => Reference('$path/$childPath');

  Future<UploadTaskSnapshot> putFile(File file,
      {Map<String, String>? metadata}) async {
    final uri = Uri.parse('${AppConfig.backendUrl}/api/upload');
    final req = http.MultipartRequest('POST', uri);
    req.files.add(await http.MultipartFile.fromPath('image', file.path));
    if (metadata != null) req.fields.addAll(metadata);
    final streamed = await req.send();
    final resp = await http.Response.fromStream(streamed);
    if (resp.statusCode == 200) {
      final body = jsonDecode(resp.body);
      return UploadTaskSnapshot(body['url'] ?? '');
    }
    throw Exception('Upload failed: ${resp.statusCode}');
  }

  Future<String> getDownloadURL() async {
    // If path already looks like a URL, return it
    if (path.startsWith('http')) return path;
    return '${AppConfig.backendUrl}/$path';
  }
}

class FirebaseStorage {
  FirebaseStorage._();
  static final FirebaseStorage instance = FirebaseStorage._();

  Reference ref([String? path]) => Reference(path ?? '');
}
