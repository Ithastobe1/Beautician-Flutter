import 'package:flutter/material.dart';
import '../core/color.dart';
import 'Model/chat_model.dart';
import 'chat_api_service.dart';

class ChatScreen extends StatefulWidget {
  final int recpId;
  final int senderId;

  ChatScreen({required this.recpId, required this.senderId});

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  ChatApiService chatApiService = ChatApiService();
  List<AdminBeautician> messages = [];
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController =
      ScrollController(); // Scroll controller for auto-scroll

  @override
  void initState() {
    super.initState();
    _fetchMessages();
  }

  void _fetchMessages() async {
    try {
      final fetchedMessages =
          await chatApiService.fetchMessages(widget.recpId, widget.senderId);
      setState(() {
        messages = fetchedMessages;
      });
      _scrollToBottom(); // Scroll to the bottom after fetching messages
    } catch (error) {
      print('Error fetching messages: $error');
    }
  }

  void _sendMessage() async {
    if (_messageController.text.isEmpty) {
      return; // Prevent sending empty messages
    }

    // Add the message locally first
    final newMessage = AdminBeautician(
      senderId: widget.senderId,
      message: _messageController.text,
      recpId: widget.recpId,
    );
    setState(() {
      messages.add(newMessage);
    });
    _scrollToBottom(); // Scroll to the bottom to show the new message
    _messageController.clear(); // Clear the input field

    // Send the message to the server
    try {
      await chatApiService.sendMessage(
          widget.senderId, widget.recpId, newMessage.message!);
      // Optionally, you can refresh messages from the server
      _fetchMessages();
    } catch (error) {
      print('Error sending message: $error');
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Chat Screen',
          style: TextStyle(
              fontSize: 24,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.bold,
              color: Colors.white),
        ),
        backgroundColor: AppColors.themecolors,
      ),
      body: Column(
        children: [
          const SizedBox(height: 15),
          Expanded(
            child: ListView.builder(
              controller: _scrollController, // Attach the scroll controller
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];
                bool isSender = message.senderId == widget.senderId;
                return Align(
                  alignment:
                      isSender ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isSender ? Colors.blue : Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      message.message ?? '',
                      style: TextStyle(
                        color: isSender ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                SizedBox(width: 5),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
