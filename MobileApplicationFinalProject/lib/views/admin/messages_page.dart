// Admin Messages Page
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../controllers/admin/admin_message_controller.dart';
import '../../common_widgets/loading_widget.dart';
import '../../common_widgets/empty_state_widget.dart';

class AdminMessagesPage extends StatelessWidget {
  const AdminMessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    AdminMessageController controller;
    try {
      controller = Get.find<AdminMessageController>();
    } catch (e) {
      controller = Get.put(AdminMessageController());
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const LoadingWidget();
        }

        if (controller.threads.isEmpty) {
          return EmptyStateWidget(
            icon: Icons.message,
            title: 'No messages yet',
            message: 'Customer messages will appear here',
          );
        }

        return RefreshIndicator(
          onRefresh: controller.loadThreads,
          child: ListView.builder(
            itemCount: controller.threads.length,
            itemBuilder: (context, index) {
              final thread = controller.threads[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(thread.displayCustomerName),
                  subtitle: Text(
                    thread.lastMessageAt != null
                        ? 'Last message: ${_formatDate(thread.lastMessageAt!)}'
                        : 'No messages yet',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Get.toNamed(
                    AppRoutes.adminChat.replaceAll(':threadId', thread.id),
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
