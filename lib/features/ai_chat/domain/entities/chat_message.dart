enum MessageSender { user, ai }

enum ConfirmationType { deleteProduct, soldOutProduct, none }

class ChatMessage {
  final String id;
  final MessageSender sender;
  final String text;
  final DateTime timestamp;
  final bool isConfirmationCard;
  final bool isSuccessCard;
  final ConfirmationType confirmationType;
  final Map<String, dynamic>? payload;

  ChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
    this.isConfirmationCard = false,
    this.isSuccessCard = false,
    this.confirmationType = ConfirmationType.none,
    this.payload,
  });
}
