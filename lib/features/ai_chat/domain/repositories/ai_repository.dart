import '../entities/chat_message.dart';

abstract class AiRepository {
  Future<ChatMessage> sendMessage(String message, List<ChatMessage> history);
}
