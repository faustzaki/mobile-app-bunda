import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:isar_community/isar.dart' hide Schema;
import '../../../../core/config/ai_config.dart';
import '../../../../core/database/models/product.dart';
import '../../../../core/database/models/stock_log.dart';
import '../../../../core/database/models/transaction.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/ai_repository.dart';

class AiRepositoryImpl implements AiRepository {
  final Isar isar;

  AiRepositoryImpl(this.isar);

  @override
  Future<ChatMessage> sendMessage(String message, List<ChatMessage> history) async {
    try {
      // 1. Build Context Injection from Isar DB
      final contextText = await _buildDatabaseContext();

      // 2. Define Gemini Tools (Function Declarations)
      final addProductTool = FunctionDeclaration(
        'addProduct',
        'Menambahkan produk atau stok baru ke katalog Bunda.',
        Schema.object(properties: {
          'name': Schema.string(description: 'Nama produk/sayur, contoh: Bayam, Wortel'),
          'purchasePrice': Schema.integer(description: 'Harga beli modal per unit dalam Rupiah'),
          'sellingPrice': Schema.integer(description: 'Harga jual per unit dalam Rupiah'),
          'stockQuantity': Schema.number(description: 'Kuantitas stok awal'),
          'unit': Schema.string(description: 'Satuan, contoh: kg, gram, pcs'),
        }, requiredProperties: ['name', 'purchasePrice', 'sellingPrice', 'stockQuantity']),
      );

      final updateStockTool = FunctionDeclaration(
        'updateStock',
        'Menambahkan atau memperbarui kuantitas stok produk yang sudah ada.',
        Schema.object(properties: {
          'productName': Schema.string(description: 'Nama produk/sayur yang ingin ditambah stoknya'),
          'addedQuantity': Schema.number(description: 'Jumlah kuantitas stok yang ditambahkan'),
        }, requiredProperties: ['productName', 'addedQuantity']),
      );

      final requestDeleteProductTool = FunctionDeclaration(
        'requestDeleteProduct',
        'Meminta konfirmasi keamanan untuk menghapus suatu produk dari katalog.',
        Schema.object(properties: {
          'productName': Schema.string(description: 'Nama produk/sayur yang ingin dihapus'),
        }, requiredProperties: ['productName']),
      );

      final requestQuickSoldOutTool = FunctionDeclaration(
        'requestQuickSoldOut',
        'Meminta konfirmasi keamanan untuk mencatat sisa stok produk sebagai terjual habis.',
        Schema.object(properties: {
          'productName': Schema.string(description: 'Nama produk/sayur yang ingin ditandai terjual habis'),
        }, requiredProperties: ['productName']),
      );

      final model = GenerativeModel(
        model: AiConfig.modelName,
        apiKey: AiConfig.geminiApiKey,
        systemInstruction: Content.system('${AiConfig.systemInstruction}\n\n[DATA LOKAL TOKO BUNDA SEKARANG]:\n$contextText'),
        tools: [
          Tool(functionDeclarations: [
            addProductTool,
            updateStockTool,
            requestDeleteProductTool,
            requestQuickSoldOutTool,
          ])
        ],
      );

      // Convert history to Content list
      final chatHistory = history.map((msg) {
        return msg.sender == MessageSender.user
            ? Content.text(msg.text)
            : Content.model([TextPart(msg.text)]);
      }).toList();

      final chat = model.startChat(history: chatHistory);
      final response = await chat.sendMessage(Content.text(message));

      // Check if response contains Function Calls
      final functionCalls = response.functionCalls.toList();
      if (functionCalls.isNotEmpty) {
        final call = functionCalls.first;
        return await _handleFunctionCall(call);
      }

      final text = response.text ?? 'Maaf Bunda, Bunda AI belum mengerti. Boleh diulang?';
      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: MessageSender.ai,
        text: text,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      final errorStr = e.toString().toLowerCase();
      final isNetworkError = errorStr.contains('socketexception') ||
          errorStr.contains('clientexception') ||
          errorStr.contains('failed host lookup') ||
          errorStr.contains('network') ||
          errorStr.contains('connection');

      final messageText = isNetworkError
          ? 'Maaf Bunda, HP sedang tidak terhubung ke internet. Bunda AI memerlukan koneksi internet untuk menjawab pesan. Namun tenang saja, fitur Kasir Cepat, Kelola Stok, & Kalkulator Porsi tetap 100% aktif dan aman digunakan secara offline! 🟢'
          : 'Maaf Bunda, terjadi kendala saat Bunda AI mencoba menjawab. Silakan coba lagi sebentar ya!';

      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: MessageSender.ai,
        text: messageText,
        timestamp: DateTime.now(),
      );
    }
  }

  Future<ChatMessage> _handleFunctionCall(FunctionCall call) async {
    final args = call.args;

    if (call.name == 'requestDeleteProduct') {
      final productName = args['productName'] as String? ?? '';
      final product = await isar.products.filter().nameEqualTo(productName, caseSensitive: false).findFirst();

      if (product == null) {
        return ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          sender: MessageSender.ai,
          text: 'Bunda AI tidak menemukan produk "$productName" di dalam katalog Bunda.',
          timestamp: DateTime.now(),
        );
      }

      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: MessageSender.ai,
        text: 'Apakah Bunda yakin ingin menghapus produk **${product.name}** dari katalog?',
        timestamp: DateTime.now(),
        isConfirmationCard: true,
        confirmationType: ConfirmationType.deleteProduct,
        payload: {
          'productId': product.id,
          'productName': product.name,
        },
      );
    }

    if (call.name == 'requestQuickSoldOut') {
      final productName = args['productName'] as String? ?? '';
      final product = await isar.products.filter().nameEqualTo(productName, caseSensitive: false).findFirst();

      if (product == null) {
        return ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          sender: MessageSender.ai,
          text: 'Bunda AI tidak menemukan produk "$productName" di dalam katalog Bunda.',
          timestamp: DateTime.now(),
        );
      }

      if (product.stockQuantity <= 0) {
        return ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          sender: MessageSender.ai,
          text: 'Stok **${product.name}** sudah habis (0 ${product.unit}), Bunda.',
          timestamp: DateTime.now(),
        );
      }

      final estimatedIncome = product.sellingPrice * product.stockQuantity.toInt();

      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: MessageSender.ai,
        text: 'Apakah Bunda yakin ingin mencatat sisa stok **${product.name}** (${product.stockQuantity} ${product.unit}) sebagai terjual habis?',
        timestamp: DateTime.now(),
        isConfirmationCard: true,
        confirmationType: ConfirmationType.soldOutProduct,
        payload: {
          'productId': product.id,
          'productName': product.name,
          'quantity': product.stockQuantity,
          'estimatedIncome': estimatedIncome,
        },
      );
    }

    if (call.name == 'addProduct') {
      final name = args['name'] as String? ?? 'Produk Baru';
      final purchasePrice = (args['purchasePrice'] as num? ?? 0).toInt();
      final sellingPrice = (args['sellingPrice'] as num? ?? 0).toInt();
      final stockQuantity = (args['stockQuantity'] as num? ?? 0).toDouble();
      final unit = args['unit'] as String? ?? 'pcs';

      double updatedStock = stockQuantity;

      await isar.writeTxn(() async {
        final existing = await isar.products.filter().nameEqualTo(name, caseSensitive: false).findFirst();
        if (existing != null) {
          existing.stockQuantity += stockQuantity;
          existing.purchasePrice = purchasePrice;
          existing.sellingPrice = sellingPrice;
          existing.unit = unit;
          await isar.products.put(existing);
          updatedStock = existing.stockQuantity;

          final log = StockLog()
            ..product.value = existing
            ..timestamp = DateTime.now()
            ..type = StockLogType.stockIn
            ..quantity = stockQuantity
            ..purchasePrice = purchasePrice
            ..notes = 'Tambah Stok via Bunda AI';
          await isar.stockLogs.put(log);
          await log.product.save();
        } else {
          final newProduct = Product()
            ..name = name
            ..purchasePrice = purchasePrice
            ..sellingPrice = sellingPrice
            ..stockQuantity = stockQuantity
            ..unit = unit
            ..createdAt = DateTime.now();
          await isar.products.put(newProduct);

          final log = StockLog()
            ..product.value = newProduct
            ..timestamp = DateTime.now()
            ..type = StockLogType.stockIn
            ..quantity = stockQuantity
            ..purchasePrice = purchasePrice
            ..notes = 'Produk Baru via Bunda AI';
          await isar.stockLogs.put(log);
          await log.product.save();
        }
      });

      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: MessageSender.ai,
        text: 'Siap Bunda! Produk **$name** berhasil disimpan ke katalog stok Bunda.',
        timestamp: DateTime.now(),
        isSuccessCard: true,
        payload: {
          'productName': name,
          'quantity': updatedStock,
          'unit': unit,
          'purchasePrice': purchasePrice,
          'sellingPrice': sellingPrice,
          'snackBar': 'Stok "$name" berhasil disimpan ke katalog!',
        },
      );
    }

    if (call.name == 'updateStock') {
      final productName = args['productName'] as String? ?? '';
      final addedQuantity = (args['addedQuantity'] as num? ?? 0).toDouble();

      final product = await isar.products.filter().nameEqualTo(productName, caseSensitive: false).findFirst();
      if (product == null) {
        return ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          sender: MessageSender.ai,
          text: 'Bunda AI tidak menemukan produk "$productName" untuk ditambah stoknya.',
          timestamp: DateTime.now(),
        );
      }

      await isar.writeTxn(() async {
        product.stockQuantity += addedQuantity;
        await isar.products.put(product);

        final log = StockLog()
          ..product.value = product
          ..timestamp = DateTime.now()
          ..type = StockLogType.stockIn
          ..quantity = addedQuantity
          ..purchasePrice = product.purchasePrice
          ..notes = 'Tambah Stok via Bunda AI';
        await isar.stockLogs.put(log);
        await log.product.save();
      });

      return ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: MessageSender.ai,
        text: 'Stok **${product.name}** berhasil ditambah +$addedQuantity ${product.unit}.',
        timestamp: DateTime.now(),
        isSuccessCard: true,
        payload: {
          'productName': product.name,
          'quantity': product.stockQuantity,
          'unit': product.unit,
          'purchasePrice': product.purchasePrice,
          'sellingPrice': product.sellingPrice,
          'snackBar': 'Stok "${product.name}" berhasil ditambah +$addedQuantity ${product.unit}!',
        },
      );
    }

    return ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sender: MessageSender.ai,
      text: 'Bunda AI telah memproses permintaan Bunda.',
      timestamp: DateTime.now(),
    );
  }

  Future<String> _buildDatabaseContext() async {
    final products = await isar.products.where().findAll();
    final now = DateTime.now();
    final startOfWeek = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
    final transactions = await isar.transactions.filter().timestampGreaterThan(startOfWeek).findAll();

    int weeklyOmzet = 0;
    int weeklyProfit = 0;
    for (var tx in transactions) {
      weeklyOmzet += tx.totalAmount;
      weeklyProfit += tx.totalProfit;
    }

    final productBuffer = StringBuffer();
    productBuffer.writeln('=== STOK SAAT INI ===');
    if (products.isEmpty) {
      productBuffer.writeln('- Belum ada produk di katalog.');
    } else {
      for (var p in products) {
        final status = p.stockQuantity <= 0 ? ' [STOK HABIS]' : '';
        productBuffer.writeln('- ${p.name}: ${p.stockQuantity} ${p.unit} (Modal: Rp${p.purchasePrice}, Jual: Rp${p.sellingPrice})$status');
      }
    }

    productBuffer.writeln('\n=== METRIK MINGGU INI ===');
    productBuffer.writeln('- Total Omzet Minggu Ini: Rp$weeklyOmzet');
    productBuffer.writeln('- Total Laba Bersih Minggu Ini: Rp$weeklyProfit');

    return productBuffer.toString();
  }
}
