import 'dart:convert';

import 'package:http/http.dart' as http;

class ChatApiService {
  ChatApiService({required this.apiUrl, required this.apiKey});

  final String apiUrl;
  final String apiKey;

  Future<String> sendMessage(String text) async {
    final uri = Uri.parse(apiUrl).replace(
      queryParameters: {'key': apiKey, 'input': text},
    );

    final response = await http
        .get(uri)
        .timeout(const Duration(seconds: 15));

    final data = jsonDecode(response.body);
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Format respons PHP tidak valid.');
    }

    if (response.statusCode == 200 && data['message'] == 'OK') {
      final reply = data['response'];
      if (reply is String && reply.trim().isNotEmpty) {
        return reply;
      }
      return 'Abot tidak memberikan jawaban.';
    }

    return data['message']?.toString() ?? 'Permintaan gagal.';
  }
}
