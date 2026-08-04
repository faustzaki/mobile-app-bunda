import 'package:equatable/equatable.dart';
import '../../domain/entities/chat_message.dart';

abstract class AiChatState extends Equatable {
  final List<ChatMessage> messages;
  final bool isLoading;

  const AiChatState({required this.messages, this.isLoading = false});

  @override
  List<Object?> get props => [messages, isLoading];
}

class AiChatInitial extends AiChatState {
  AiChatInitial() : super(messages: []);
}

class AiChatLoaded extends AiChatState {
  const AiChatLoaded({required super.messages, super.isLoading});
}
