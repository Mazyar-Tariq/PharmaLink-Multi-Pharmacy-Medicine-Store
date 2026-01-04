// Admin Message Controller
import 'package:get/get.dart';
import '../../services/api_service.dart';
import '../../models/message_model.dart';

class AdminMessageController extends GetxController {
  final ApiService _apiService = Get.find();

  final RxBool isLoading = false.obs;
  final RxList<MessageThread> threads = <MessageThread>[].obs;
  final RxList<Message> messages = <Message>[].obs;
  final RxString currentThreadId = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadThreads();
  }

  Future<void> loadThreads() async {
    try {
      isLoading.value = true;
      final response = await _apiService.getPharmacyThreads();
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['threads'] ?? response.data;
        threads.value = data
            .map((json) => MessageThread.fromJson(json))
            .toList();
      }
      isLoading.value = false;
    } catch (e) {
      print('Error loading threads: $e');
      isLoading.value = false;
    }
  }

  Future<void> loadMessages(String threadId) async {
    try {
      isLoading.value = true;
      currentThreadId.value = threadId;
      print('AdminMessageController: Loading messages for thread $threadId');
      final response = await _apiService.getThreadMessages(threadId);
      print('AdminMessageController: Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        List<dynamic> data;
        if (response.data is Map && response.data['messages'] != null) {
          data = response.data['messages'] as List<dynamic>;
        } else if (response.data is List) {
          data = response.data as List<dynamic>;
        } else {
          data = [];
        }
        print('AdminMessageController: Parsing ${data.length} messages');
        messages.value = data
            .map((json) => Message.fromJson(json as Map<String, dynamic>))
            .toList();
        messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        print(
          'AdminMessageController: Successfully loaded ${messages.length} messages',
        );
      }
      isLoading.value = false;
    } catch (e) {
      print('AdminMessageController: Error loading messages: $e');
      isLoading.value = false;
    }
  }

  Future<bool> sendMessage(String text) async {
    if (currentThreadId.value.isEmpty) {
      return false;
    }

    try {
      final response = await _apiService.sendMessage(
        currentThreadId.value,
        text,
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        await loadMessages(currentThreadId.value);
        return true;
      }
      return false;
    } catch (e) {
      print('Error sending message: $e');
      return false;
    }
  }

  void refreshMessages() {
    if (currentThreadId.value.isNotEmpty) {
      loadMessages(currentThreadId.value);
    }
  }
}
