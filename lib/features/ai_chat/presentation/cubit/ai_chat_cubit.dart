import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:isar_community/isar.dart';
import '../../../../core/database/models/product.dart';
import '../../../../core/database/models/stock_log.dart';
import '../../../../core/database/models/transaction.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/ai_repository.dart';
import 'ai_chat_state.dart';

class AiChatCubit extends Cubit<AiChatState> {
  final AiRepository aiRepository;
  final Isar isar;

  AiChatCubit({required this.aiRepository, required this.isar})
      : super(AiChatInitial()) {
    _initGreeting();
  }

  void _initGreeting() {
    final greetingMsg = ChatMessage(
      id: 'greeting',
      sender: MessageSender.ai,
      text: 'Halo Bunda! 👋 Sapa Bunda AI di sini. Bunda mau tanya soal produk laris, mau minta hitungkan modal, atau mau minta tambah stok barang?',
      timestamp: DateTime.now(),
    );
    emit(AiChatLoaded(messages: [greetingMsg]));
  }

  void sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sender: MessageSender.user,
      text: text.trim(),
      timestamp: DateTime.now(),
    );

    final currentMessages = List<ChatMessage>.from(state.messages)..add(userMsg);
    emit(AiChatLoaded(messages: currentMessages, isLoading: true));

    final aiMsg = await aiRepository.sendMessage(text, currentMessages);

    final updatedMessages = List<ChatMessage>.from(state.messages)..add(aiMsg);
    emit(AiChatLoaded(messages: updatedMessages, isLoading: false));
  }

  void confirmDeleteProduct(int productId, String productName) async {
    try {
      await isar.writeTxn(() async {
        await isar.products.delete(productId);
      });

      final successMsg = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: MessageSender.ai,
        text: 'Produk **$productName** telah dihapus dari katalog stok Bunda.',
        timestamp: DateTime.now(),
        isSuccessCard: true,
        payload: {
          'productName': productName,
          'snackBar': '🗑️ Produk "$productName" berhasil dihapus dari katalog!',
        },
      );

      final updatedMessages = List<ChatMessage>.from(state.messages)..add(successMsg);
      emit(AiChatLoaded(messages: updatedMessages, isLoading: false));
    } catch (e) {
      final errorMsg = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: MessageSender.ai,
        text: 'Gagal menghapus produk "$productName": ${e.toString()}',
        timestamp: DateTime.now(),
      );
      final updatedMessages = List<ChatMessage>.from(state.messages)..add(errorMsg);
      emit(AiChatLoaded(messages: updatedMessages, isLoading: false));
    }
  }

  void confirmQuickSoldOut(int productId, String productName, double quantity) async {
    try {
      final product = await isar.products.get(productId);
      if (product != null && product.stockQuantity > 0) {
        final stockToSell = product.stockQuantity;
        final totalAmount = (product.sellingPrice * stockToSell).toInt();
        final totalProfit = ((product.sellingPrice - product.purchasePrice) * stockToSell).toInt();

        await isar.writeTxn(() async {
          final item = TransactionItem()
            ..productId = product.id
            ..productName = product.name
            ..purchasePrice = product.purchasePrice
            ..sellingPrice = product.sellingPrice
            ..quantity = stockToSell
            ..subtotalAmount = totalAmount
            ..subtotalProfit = totalProfit;

          final transaction = Transaction()
            ..timestamp = DateTime.now()
            ..totalAmount = totalAmount
            ..totalProfit = totalProfit
            ..items = [item];

          await isar.transactions.put(transaction);

          // Update product stock to 0
          product.stockQuantity = 0;
          await isar.products.put(product);

          // Log
          final log = StockLog()
            ..product.value = product
            ..timestamp = DateTime.now()
            ..type = StockLogType.stockOut
            ..quantity = stockToSell
            ..purchasePrice = product.purchasePrice
            ..notes = 'Stok Habis Terjual';
          await isar.stockLogs.put(log);
          await log.product.save();
        });

        final successMsg = ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          sender: MessageSender.ai,
          text: 'Sisa stok **$productName** ($quantity ${product.unit}) telah dicatat sebagai terjual habis!',
          timestamp: DateTime.now(),
          isSuccessCard: true,
          payload: {
            'productName': productName,
            'quantity': 0.0,
            'unit': product.unit,
            'purchasePrice': product.purchasePrice,
            'sellingPrice': product.sellingPrice,
            'snackBar': '🛍️ Penjualan "$productName" terjual habis berhasil dicatat!',
          },
        );

        final updatedMessages = List<ChatMessage>.from(state.messages)..add(successMsg);
        emit(AiChatLoaded(messages: updatedMessages, isLoading: false));
      }
    } catch (e) {
      final errorMsg = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: MessageSender.ai,
        text: 'Gagal mencatat terjual habis: ${e.toString()}',
        timestamp: DateTime.now(),
      );
      final updatedMessages = List<ChatMessage>.from(state.messages)..add(errorMsg);
      emit(AiChatLoaded(messages: updatedMessages, isLoading: false));
    }
  }

  void cancelConfirmationCard(String productName) {
    final cancelMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sender: MessageSender.ai,
      text: 'Siap Bunda, tindakan untuk **$productName** dibatalkan.',
      timestamp: DateTime.now(),
    );
    final updatedMessages = List<ChatMessage>.from(state.messages)..add(cancelMsg);
    emit(AiChatLoaded(messages: updatedMessages, isLoading: false));
  }

  void clearChat() {
    _initGreeting();
  }
}
