import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../stock/presentation/cubit/stock_cubit.dart';
import '../../../stock/presentation/cubit/stock_state.dart';
import '../cubit/transaction_cubit.dart';
import '../cubit/transaction_state.dart';

class PencatatanPenjualanPage extends StatefulWidget {
  const PencatatanPenjualanPage({super.key});

  @override
  State<PencatatanPenjualanPage> createState() => _PencatatanPenjualanPageState();
}

class _PencatatanPenjualanPageState extends State<PencatatanPenjualanPage> {
  @override
  void initState() {
    super.initState();
    context.read<StockCubit>().loadProducts();
  }

  void _tampilkanDialogKeranjang(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return BlocBuilder<TransactionCubit, TransactionState>(
              builder: (context, state) {
                if (state is TransactionCartUpdated && state.items.isNotEmpty) {
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'Daftar Jualan Saat Ini',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          controller: scrollController,
                          itemCount: state.items.length,
                          itemBuilder: (context, index) {
                            final item = state.items[index];
                            return ListTile(
                              title: Text(item.productName ?? 'Unknown'),
                              subtitle: Text(
                                '${item.quantity} x ${CurrencyFormatter.formatRupiah(item.sellingPrice ?? 0)}',
                                style: AppTheme.monoTextStyle(fontSize: 14, color: AppColors.textMuted),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline),
                                    onPressed: () {
                                      context.read<TransactionCubit>().updateItemQuantity(
                                        item.productId!, 
                                        (item.quantity ?? 1) - 1,
                                      );
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: AppColors.error),
                                    onPressed: () {
                                      context.read<TransactionCubit>().removeProductFromCart(item.productId!);
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, -5),
                            )
                          ],
                        ),
                        child: SafeArea(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text('Total:', style: TextStyle(fontSize: 16)),
                                  Text(
                                    CurrencyFormatter.formatRupiah(state.totalAmount),
                                    style: AppTheme.monoTextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  context.read<TransactionCubit>().checkout();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                                ),
                                child: Text('Simpan', style: AppTheme.bodyTextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }
                
                return const Center(
                  child: Text('Belum ada barang yang dicatat.'),
                );
              },
            );
          },
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Pencatatan Penjualan'),
      ),
      body: BlocListener<TransactionCubit, TransactionState>(
        listener: (context, state) {
          if (state is TransactionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppColors.success),
            );
            // Refresh stock after successful transaction
            context.read<StockCubit>().loadProducts();
          } else if (state is TransactionError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppColors.error),
            );
          }
        },
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: const Text(
                'Ketuk barang yang terjual:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: BlocBuilder<StockCubit, StockState>(
                builder: (context, state) {
                  if (state is StockLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is StockLoaded) {
                    final products = state.products;
                    if (products.isEmpty) {
                      return const Center(child: Text('Belum ada produk. Silakan tambah di menu Stok.'));
                    }
                    
                    return GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 1.2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return InkWell(
                          onTap: product.stockQuantity <= 0 ? () {
                            ScaffoldMessenger.of(context).removeCurrentSnackBar();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Stok ${product.name} habis!'),
                                backgroundColor: AppColors.error,
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          } : () {
                            context.read<TransactionCubit>().addProductToCart(product);
                            ScaffoldMessenger.of(context).removeCurrentSnackBar();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${product.name} ditambahkan'),
                                duration: const Duration(milliseconds: 500),
                              ),
                            );
                          },
                          child: Card(
                            color: product.stockQuantity > 0 ? AppColors.surface : Colors.grey.shade200,
                            elevation: 2,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    product.name,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.text,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    CurrencyFormatter.formatRupiah(product.sellingPrice),
                                    style: AppTheme.monoTextStyle(
                                      fontSize: 14,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    product.stockQuantity > 0 ? 'Sisa: ${product.stockQuantity} ${product.unit}' : 'Stok Habis',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: product.stockQuantity > 0 ? FontWeight.normal : FontWeight.bold,
                                      color: product.stockQuantity > 0 ? AppColors.textMuted : AppColors.error,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: BlocBuilder<TransactionCubit, TransactionState>(
        builder: (context, state) {
          int itemCount = 0;
          if (state is TransactionCartUpdated) {
            itemCount = state.items.fold(0, (sum, item) => sum + (item.quantity ?? 1).toInt());
          }
          
          if (itemCount == 0) return const SizedBox.shrink();
          
          return FloatingActionButton.extended(
            onPressed: () => _tampilkanDialogKeranjang(context),
            backgroundColor: AppColors.secondary,
            shape: const StadiumBorder(),
            icon: const Icon(Icons.shopping_cart, color: Colors.white),
            label: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '$itemCount', style: AppTheme.monoTextStyle(color: Colors.white)),
                  TextSpan(text: ' Barang', style: AppTheme.bodyTextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
