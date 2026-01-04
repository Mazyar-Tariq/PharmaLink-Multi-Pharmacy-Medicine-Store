// Chat Page
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/customer/message_controller.dart';
import '../../../services/auth_service.dart';
import '../../common_widgets/loading_widget.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  late MessageController controller;
  late AuthService authService;
  final messageTextController = TextEditingController();
  String threadId = '';
  String? pharmacyId;

  @override
  void initState() {
    super.initState();
    try {
      controller = Get.find<MessageController>();
    } catch (e) {
      controller = Get.put(MessageController());
    }
    authService = Get.find<AuthService>();
    threadId = Get.parameters['threadId'] ?? '';
    pharmacyId = Get.arguments?['pharmacyId'];

    // Defer loading to after build to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (threadId == 'new' && pharmacyId != null) {
        controller.createOrFindThread(pharmacyId!);
      } else if (threadId.isNotEmpty) {
        controller.loadMessages(threadId);
      }
    });
  }

  @override
  void dispose() {
    messageTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const LoadingWidget();
              }

              if (controller.messages.isEmpty) {
                return const Center(child: Text('No messages yet'));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  final message = controller.messages[index];
                  final isMe =
                      message.senderRole == authService.getUser()?.role;

                  return Align(
                    alignment: isMe
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isMe
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey[300],
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        message.text,
                        style: TextStyle(
                          color: isMe ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageTextController,
                      decoration: const InputDecoration(
                        hintText: 'Type a message...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: () async {
                      if (messageTextController.text.isNotEmpty) {
                        final success = await controller.sendMessage(
                          messageTextController.text,
                        );
                        if (success) {
                          messageTextController.clear();
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
