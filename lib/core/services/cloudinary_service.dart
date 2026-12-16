import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

/// Uploads user profile images to Cloudinary using signed REST uploads.
class CloudinaryService {
  CloudinaryService({
    http.Client? client,
    String? cloudName,
    String? apiKey,
    String? apiSecret,
  })  : _client = client ?? http.Client(),
        _cloudName = cloudName ??
            const String.fromEnvironment(
              'CLOUDINARY_CLOUD_NAME',
              defaultValue: 'dgb5bnsfd',
            ),
        _apiKey = apiKey ??
            const String.fromEnvironment(
              'CLOUDINARY_API_KEY',
              defaultValue: '265623646246222',
            ),
        _apiSecret = apiSecret ??
            const String.fromEnvironment(
              'CLOUDINARY_API_SECRET',
              defaultValue: 'kuEcvOrvgrEv0e6KCKnnbqNVwJw',
            );

  final http.Client _client;
  final String _cloudName;
  final String _apiKey;
  final String _apiSecret;

  static const String _folder = 'totalx_users';

  /// Generates the SHA-1 signature required by Cloudinary signed uploads.
  static String generateSignature({
    required String folder,
    required String timestamp,
    required String apiSecret,
  }) {
    final payload = 'folder=$folder&timestamp=$timestamp$apiSecret';
    return sha1.convert(utf8.encode(payload)).toString();
  }

  /// Uploads [imageFile] to Cloudinary and returns the hosted `secure_url`.
  Future<String> uploadImage(File imageFile) async {
    final timestamp =
        (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString();
    final signature = generateSignature(
      folder: _folder,
      timestamp: timestamp,
      apiSecret: _apiSecret,
    );

    final uri =
        Uri.parse('https://api.cloudinary.com/v1_1/$_cloudName/image/upload');

    final request = http.MultipartRequest('POST', uri)
      ..fields['api_key'] = _apiKey
      ..fields['timestamp'] = timestamp
      ..fields['folder'] = _folder
      ..fields['signature'] = signature
      ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

    final streamedResponse = await _client.send(request);
    final response = await http.Response.fromStream(streamedResponse);

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200) {
      final error = body['error'];
      final message = error is Map<String, dynamic>
          ? error['message']
          : 'Cloudinary upload failed (${response.statusCode})';
      throw Exception(message);
    }

    final secureUrl = body['secure_url'] as String?;
    if (secureUrl == null || secureUrl.isEmpty) {
      throw Exception('Cloudinary did not return an image URL.');
    }
    return secureUrl;
  }
}
