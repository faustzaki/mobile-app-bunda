import 'package:isar_community/isar.dart';

part 'chat_message.g.dart';

@collection
class ChatMessage {
  Id id = Isar.autoIncrement;

  late String sender;
  late String text;

  @Index()
  late DateTime timestamp;
}
