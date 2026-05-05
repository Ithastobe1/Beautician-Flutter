import 'dart:convert';
import 'package:http/http.dart' as http;
import 'Model/chat_model.dart';

class ChatApiService {
  final String baseUrl = 'https://admin.glamcode.in/api/chat';

  // Send Message (POST API)
  Future<ChatModel?> sendMessage(
      int senderId, int recpId, String message) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'sender_id': senderId,
        'recp_id': recpId,
        'message': message,
      }),
    );

    if (response.statusCode == 200) {
      return ChatModel.fromJson(json.decode(response.body));
    } else {
      // Handle error
      throw Exception('Failed to send message');
    }
  }

  // Get Messages (GET API)
  Future<List<AdminBeautician>> fetchMessages(int recpId, int senderId) async {
    final url = 'https://admin.glamcode.in/api/chat-retrive/$senderId/$recpId';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final List<dynamic> jsonData =
          json.decode(response.body)['admin_beautician'];
      return jsonData.map((json) => AdminBeautician.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load messages');
    }
  }
}
