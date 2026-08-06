import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../dashboard/presentation/cubit/dashboard_cubit.dart';
import '../../../stock/presentation/cubit/stock_cubit.dart';
import '../../domain/entities/chat_message.dart';
import '../cubit/ai_chat_cubit.dart';
import '../cubit/ai_chat_state.dart';
import '../widgets/ai_help_modal.dart';

class AiChatPage extends StatefulWidget {
  final void Function(int tabIndex)? onSelectTab;

  const AiChatPage({super.key, this.onSelectTab});

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _lastHandledSnackBarMsgId;
  bool _isOnline = true;
  bool _hasShownOfflineDialog = false;
  Timer? _connectivityTimer;

  final List<String> _quickChips = [
    'Produk paling laris minggu ini?',
    'Barang apa yang stoknya habis?',
    'Berapa untung bersih saya minggu ini?',
    'Bantu hitungkan modal & porsi',
  ];

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
    _connectivityTimer = Timer.periodic(const Duration(seconds: 10), (_) => _checkConnectivity());
  }

  @override
  void dispose() {
    _connectivityTimer?.cancel();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _checkConnectivity() async {
    try {
      final result = await InternetAddress.lookup('google.com').timeout(const Duration(seconds: 3));
      final online = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      if (mounted && _isOnline != online) {
        setState(() {
          _isOnline = online;
        });
      }
      if (!online) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showOfflineDialog();
        });
      }
    } catch (_) {
      if (mounted && _isOnline != false) {
        setState(() {
          _isOnline = false;
        });
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showOfflineDialog();
      });
    }
  }

  void _showOfflineDialog() {
    if (!mounted || _hasShownOfflineDialog) return;
    _hasShownOfflineDialog = true;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          icon: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.wifi_off_rounded,
              color: Colors.orange.shade800,
              size: 32,
            ),
          ),
          title: const Text(
            'HP Sedang Offline',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Silakan nyalakan Wi-Fi atau Data Seluler untuk menggunakan fitur cerdas Bunda AI.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.textMuted),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Fitur Kasir Cepat, Kelola Stok, & Kalkulator tetap 100% aktif offline.',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Mengerti', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              ),
            ),
          ],
        );
      },
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleSend([String? presetText]) {
    final text = presetText ?? _textController.text;
    if (text.trim().isEmpty) return;

    if (presetText == null) {
      _textController.clear();
    }

    context.read<AiChatCubit>().sendMessage(text);
    _scrollToBottom();
  }

  void _showAiHelpModal(BuildContext context) {
    AiHelpModal.show(context, onSelectPrompt: _handleSend);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary.withValues(alpha: 0.1),
              AppColors.background,
            ],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Bunda AI',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _isOnline ? Colors.green : Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _isOnline ? 'Online (Gemini)' : 'Offline (Kasir Tetap Aktif)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: _isOnline ? AppColors.primary : Colors.orange.shade900,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.info_outline_rounded, color: AppColors.primary),
                tooltip: 'Panduan & Perintah Bunda AI',
                onPressed: () => _showAiHelpModal(context),
              ),
              IconButton(
                icon: const Icon(Icons.cleaning_services_rounded, color: AppColors.textMuted),
                tooltip: 'Bersihkan Percakapan',
                onPressed: () {
                  context.read<AiChatCubit>().clearChat();
                },
              ),
            ],
          ),
          body: Column(
            children: [
              // List Percakapan
              Expanded(
                child: BlocConsumer<AiChatCubit, AiChatState>(
                  listener: (context, state) {
                    _scrollToBottom();

                    // Check for SnackBar Floating Notification
                    if (state.messages.isNotEmpty) {
                      final lastMsg = state.messages.last;
                      if (lastMsg.isSuccessCard &&
                          lastMsg.payload != null &&
                          lastMsg.payload!['snackBar'] != null &&
                          _lastHandledSnackBarMsgId != lastMsg.id) {
                        _lastHandledSnackBarMsgId = lastMsg.id;

                        final snackText = lastMsg.payload!['snackBar'] as String;

                        // Trigger Background Sync for Stock and Dashboard Cubits
                        context.read<StockCubit>().loadProducts();
                        context.read<DashboardCubit>().loadDashboard();

                        // Show Floating Green SnackBar
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    snackText,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                            backgroundColor: AppColors.success,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            duration: const Duration(seconds: 3),
                          ),
                        );
                      }
                    }
                  },
                  builder: (context, state) {
                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: state.messages.length + (state.isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index < state.messages.length) {
                          final msg = state.messages[index];
                          return _buildMessageBubble(msg);
                        } else {
                          return _buildLoadingBubble();
                        }
                      },
                    );
                  },
                ),
              ),

              // Baris Quick Chips
              Container(
                height: 44,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _quickChips.length,
                  itemBuilder: (context, index) {
                    final chipText = _quickChips[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ActionChip(
                        label: Text(
                          chipText,
                          style: const TextStyle(fontSize: 12, color: AppColors.primaryDark),
                        ),
                        backgroundColor: AppColors.surface,
                        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.3)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        onPressed: () => _handleSend(chipText),
                      ),
                    );
                  },
                ),
              ),

              // Input Field & Tombol Kirim (Multiline ke bawah, maxLines: 4)
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _textController,
                          minLines: 1,
                          maxLines: 4,
                          keyboardType: TextInputType.multiline,
                          textInputAction: TextInputAction.newline,
                          decoration: const InputDecoration(
                            hintText: 'Tanya Bunda AI...',
                            hintStyle: TextStyle(fontSize: 14, color: AppColors.textMuted),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: InkWell(
                        onTap: () => _handleSend(),
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg) {
    final isUser = msg.sender == MessageSender.user;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isUser ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
          border: isUser ? null : Border.all(color: AppColors.border.withValues(alpha: 0.6)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFormattedMarkdownText(
              msg.text,
              isUser ? Colors.white : AppColors.text,
            ),

            // Kartu Konfirmasi Hapus / Sold Out
            if (msg.isConfirmationCard) ...[
              const SizedBox(height: 12),
              _buildConfirmationCardWidget(msg),
            ],

            // Kartu Hasil Sukses Produk
            if (msg.isSuccessCard && msg.payload != null) ...[
              const SizedBox(height: 12),
              _buildSuccessCardWidget(msg),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessCardWidget(ChatMessage msg) {
    final payload = msg.payload ?? {};
    final productName = payload['productName'] as String? ?? 'Barang';
    final qty = payload['quantity'] as num?;
    final unit = payload['unit'] as String? ?? 'pcs';
    final purchasePrice = payload['purchasePrice'] as int?;
    final sellingPrice = payload['sellingPrice'] as int?;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  productName,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.text),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (qty != null)
            Text(
              'Stok: $qty $unit',
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          if (purchasePrice != null && sellingPrice != null) ...[
            const SizedBox(height: 2),
            Text(
              'Modal: ${CurrencyFormatter.formatRupiah(purchasePrice)} • Jual: ${CurrencyFormatter.formatRupiah(sellingPrice)}',
              style: AppTheme.monoTextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                if (widget.onSelectTab != null) {
                  widget.onSelectTab!(1); // Jump to Stok tab
                }
              },
              icon: const Icon(Icons.inventory_2_outlined, size: 14),
              label: const Text('Lihat di Tab Stok'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: 6),
                textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationCardWidget(ChatMessage msg) {
    final isDelete = msg.confirmationType == ConfirmationType.deleteProduct;
    final payload = msg.payload ?? {};
    final productName = payload['productName'] as String? ?? 'Barang';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDelete ? AppColors.error.withValues(alpha: 0.08) : AppColors.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDelete ? AppColors.error.withValues(alpha: 0.3) : AppColors.success.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isDelete ? Icons.warning_amber_rounded : Icons.monetization_on_rounded,
                color: isDelete ? AppColors.error : AppColors.success,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                isDelete ? 'Konfirmasi Hapus Produk' : 'Konfirmasi Terjual Habis',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isDelete ? AppColors.error : AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (!isDelete && payload['estimatedIncome'] != null)
            Text(
              'Potensi Pendapatan: ${CurrencyFormatter.formatRupiah(payload['estimatedIncome'] as int)}',
              style: AppTheme.monoTextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (isDelete) {
                      final id = payload['productId'] as int;
                      context.read<AiChatCubit>().confirmDeleteProduct(id, productName);
                    } else {
                      final id = payload['productId'] as int;
                      final qty = (payload['quantity'] as num).toDouble();
                      context.read<AiChatCubit>().confirmQuickSoldOut(id, productName, qty);
                    }
                  },
                  icon: Icon(isDelete ? Icons.delete_outline : Icons.check_circle_outline, size: 14),
                  label: Text(isDelete ? 'Ya, Hapus' : 'Ya, Terjual Habis'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDelete ? AppColors.error : AppColors.success,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () {
                  context.read<AiChatCubit>().cancelConfirmationCard(productName);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textMuted,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  textStyle: const TextStyle(fontSize: 12),
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Batal'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFormattedMarkdownText(String text, Color textColor) {
    final lines = text.split('\n');
    final List<Widget> lineWidgets = [];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trimRight();
      if (line.isEmpty) {
        lineWidgets.add(const SizedBox(height: 4));
        continue;
      }

      // 1. Headers (# , ## , ### )
      if (line.startsWith('#')) {
        final headerText = line.replaceAll(RegExp(r'^#+\s*'), '');
        lineWidgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 6.0, bottom: 4.0),
            child: _buildInlineRichText(
              headerText,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: textColor == Colors.white ? Colors.white : AppColors.primaryDark,
                height: 1.3,
              ),
            ),
          ),
        );
        continue;
      }

      // 2. Unordered List Items (* or - )
      if (RegExp(r'^[\*\-]\s+').hasMatch(line)) {
        final itemText = line.replaceFirst(RegExp(r'^[\*\-]\s+'), '');
        lineWidgets.add(
          Padding(
            padding: const EdgeInsets.only(left: 2.0, bottom: 3.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '• ',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: textColor == Colors.white ? Colors.white70 : AppColors.primary,
                    height: 1.4,
                  ),
                ),
                Expanded(
                  child: _buildInlineRichText(
                    itemText,
                    style: TextStyle(fontSize: 14, color: textColor, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        );
        continue;
      }

      // 3. Numbered List Items (1. , 2. )
      final numMatch = RegExp(r'^(\d+\.)\s+').firstMatch(line);
      if (numMatch != null) {
        final prefix = numMatch.group(1)!;
        final itemText = line.substring(numMatch.end);
        lineWidgets.add(
          Padding(
            padding: const EdgeInsets.only(left: 2.0, bottom: 3.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$prefix ',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: textColor == Colors.white ? Colors.white70 : AppColors.primary,
                    height: 1.4,
                  ),
                ),
                Expanded(
                  child: _buildInlineRichText(
                    itemText,
                    style: TextStyle(fontSize: 14, color: textColor, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        );
        continue;
      }

      // 4. Normal Line
      lineWidgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 2.0),
          child: _buildInlineRichText(
            line,
            style: TextStyle(fontSize: 14, color: textColor, height: 1.4),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lineWidgets,
    );
  }

  Widget _buildInlineRichText(String text, {required TextStyle style}) {
    final RegExp exp = RegExp(r'(\*\*(.*?)\*\*|\*(.*?)\*|`(.*?)`)');
    final matches = exp.allMatches(text);

    if (matches.isEmpty) {
      return Text(text, style: style);
    }

    final List<InlineSpan> spans = [];
    int currentIndex = 0;

    for (final match in matches) {
      if (match.start > currentIndex) {
        spans.add(TextSpan(
          text: text.substring(currentIndex, match.start),
          style: style,
        ));
      }

      final fullMatch = match.group(0)!;
      if (fullMatch.startsWith('**') && fullMatch.endsWith('**')) {
        spans.add(TextSpan(
          text: match.group(2),
          style: style.copyWith(fontWeight: FontWeight.bold),
        ));
      } else if (fullMatch.startsWith('*') && fullMatch.endsWith('*')) {
        spans.add(TextSpan(
          text: match.group(3),
          style: style.copyWith(fontStyle: FontStyle.italic),
        ));
      } else if (fullMatch.startsWith('`') && fullMatch.endsWith('`')) {
        spans.add(TextSpan(
          text: match.group(4),
          style: AppTheme.monoTextStyle(
            fontSize: style.fontSize ?? 13,
            color: style.color ?? AppColors.text,
            fontWeight: FontWeight.bold,
          ),
        ));
      }

      currentIndex = match.end;
    }

    if (currentIndex < text.length) {
      spans.add(TextSpan(
        text: text.substring(currentIndex),
        style: style,
      ));
    }

    return RichText(text: TextSpan(children: spans));
  }

  Widget _buildLoadingBubble() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
            ),
            SizedBox(width: 10),
            Text(
              'Bunda AI sedang berpikir...',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }
}
