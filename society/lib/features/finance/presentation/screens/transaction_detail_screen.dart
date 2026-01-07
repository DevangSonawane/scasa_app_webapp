import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/detail_page_template.dart';
import '../../../../shared/widgets/error_state_widget.dart';
import '../../data/models/transaction_model.dart';
import '../../providers/finance_provider.dart';

class TransactionDetailScreen extends ConsumerWidget {
  final String transactionId;

  const TransactionDetailScreen({
    super.key,
    required this.transactionId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(allTransactionsProvider);
    
    return transactionsAsync.when(
      data: (transactions) {
        final transaction = transactions.firstWhere(
          (t) => t.id == transactionId,
          orElse: () => transactions.first, // Fallback if not found
        );
        
        if (transaction.id != transactionId) {
          return Scaffold(
            backgroundColor: AppColors.backgroundLight,
            appBar: AppBar(
              backgroundColor: AppColors.white,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: AppColors.errorRed),
                    const SizedBox(height: 16),
                    Text(
                      'Transaction not found',
                      style: AppTextStyles.h3,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        
        return _buildTransactionDetail(context, transaction);
      },
      loading: () => Scaffold(
        backgroundColor: AppColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: AppColors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => Scaffold(
        backgroundColor: AppColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: AppColors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: ErrorStateWidget(
          message: _getErrorMessage(error),
          onRetry: () => ref.invalidate(allTransactionsProvider),
        ),
      ),
    );
  }

  Widget _buildSourceIcon(TransactionSource? source) {
    if (source == null) return const Icon(Icons.receipt, color: AppColors.textSecondary);
    
    switch (source) {
      case TransactionSource.maintenance:
        return const Icon(Icons.home, color: AppColors.primaryPurple);
      case TransactionSource.vendor:
        return const Icon(Icons.business, color: AppColors.infoBlue);
      case TransactionSource.deposit:
        return const Icon(Icons.account_balance_wallet, color: AppColors.warningYellow);
      case TransactionSource.roomCharge:
        return const Icon(Icons.room, color: AppColors.successGreen);
      case TransactionSource.manual:
        return const Icon(Icons.payment, color: AppColors.textSecondary);
    }
  }

  Widget _buildSourceBadge(TransactionSource source) {
    final labels = {
      TransactionSource.maintenance: 'Maintenance',
      TransactionSource.vendor: 'Vendor',
      TransactionSource.deposit: 'Deposit',
      TransactionSource.roomCharge: 'Room Charge',
      TransactionSource.manual: 'Manual',
    };
    
    final colors = {
      TransactionSource.maintenance: AppColors.primaryPurple,
      TransactionSource.vendor: AppColors.infoBlue,
      TransactionSource.deposit: AppColors.warningYellow,
      TransactionSource.roomCharge: AppColors.successGreen,
      TransactionSource.manual: AppColors.textSecondary,
    };
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colors[source]!.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors[source]!.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSourceIcon(source),
          const SizedBox(width: 8),
          Text(
            labels[source]!,
            style: TextStyle(
              color: colors[source],
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionDetail(BuildContext context, TransactionModel transaction) {
    final dateFormat = AppFormatters.dateShort;

    return DetailPageTemplate(
      title: 'Transaction Details',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          // Type Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: transaction.type == TransactionType.credit
                  ? AppColors.successGreen.withOpacity(0.1)
                  : AppColors.errorRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: transaction.type == TransactionType.credit
                    ? AppColors.successGreen.withOpacity(0.3)
                    : AppColors.errorRed.withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  transaction.type == TransactionType.credit
                      ? Icons.trending_up
                      : Icons.trending_down,
                  size: 16,
                  color: transaction.type == TransactionType.credit
                      ? AppColors.successGreen
                      : AppColors.errorRed,
                ),
                const SizedBox(width: 8),
                Text(
                  transaction.type == TransactionType.credit ? 'CREDIT' : 'DEBIT',
                  style: TextStyle(
                    color: transaction.type == TransactionType.credit
                        ? AppColors.successGreen
                        : AppColors.errorRed,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Transaction Information
          DetailSection(
            title: 'Transaction Information',
            icon: Icons.receipt_long,
            children: [
              DetailInfoRow(
                label: 'Description',
                value: Text(transaction.description),
                isHighlighted: true,
              ),
              DetailInfoRow(
                label: 'Amount',
                value: Text(
                  AppFormatters.currency(transaction.amount),
                  style: AppTextStyles.h3.copyWith(
                    color: transaction.type == TransactionType.credit
                        ? AppColors.successGreen
                        : AppColors.errorRed,
                  ),
                ),
                isHighlighted: true,
              ),
              DetailInfoRow(
                label: 'Date',
                value: Text(dateFormat(transaction.createdAt)),
              ),
              if (transaction.category != null)
                DetailInfoRow(
                  label: 'Category',
                  value: Text(transaction.category!.replaceAll('_', ' ').toUpperCase()),
                ),
              if (transaction.referenceNumber != null)
                DetailInfoRow(
                  label: 'Reference Number',
                  value: Text(transaction.referenceNumber!),
                ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Source Information
          if (transaction.source != null)
            DetailSection(
              title: 'Source Information',
              icon: Icons.info,
              children: [
                DetailInfoRow(
                  label: 'Source',
                  value: _buildSourceBadge(transaction.source!),
                ),
                if (transaction.sourceId != null)
                  DetailInfoRow(
                    label: 'Source ID',
                    value: Text(transaction.sourceId!),
                  ),
              ],
            ),
          if (transaction.source != null) const SizedBox(height: 16),
          
          // Payment Information
          if (transaction.paidBy != null || transaction.paidTo != null)
            DetailSection(
              title: 'Payment Information',
              icon: Icons.payment,
              children: [
                if (transaction.paidBy != null)
                  DetailInfoRow(
                    label: 'Paid By',
                    value: Text(transaction.paidBy!),
                  ),
                if (transaction.paidTo != null)
                  DetailInfoRow(
                    label: 'Paid To',
                    value: Text(transaction.paidTo!),
                  ),
              ],
            ),
          if (transaction.paidBy != null || transaction.paidTo != null) const SizedBox(height: 16),
          
          // Transaction ID
          DetailSection(
            title: 'System Information',
            icon: Icons.settings,
            children: [
              DetailInfoRow(
                label: 'Transaction ID',
                value: Text(
                  transaction.id,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
  
  static String _getErrorMessage(Object error) {
    final errorStr = error.toString().toLowerCase();
    if (errorStr.contains('authentication') || errorStr.contains('login')) {
      return 'Authentication error. Please check your login status.';
    } else if (errorStr.contains('network') || errorStr.contains('connection')) {
      return 'Network error. Please check your internet connection.';
    } else if (errorStr.contains('not found')) {
      return 'Transaction not found. It may have been deleted.';
    } else if (errorStr.length > 100) {
      return '${errorStr.substring(0, 100)}...';
    }
    return error.toString();
  }
}

