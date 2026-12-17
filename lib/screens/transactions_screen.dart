import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/transaction_controller.dart';
import '../models/transaction_model.dart';
import 'add_transaction_screen.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TransactionController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text(
          'Transactions',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFF5F6FA),
      ),
      body: Obx(() {
        if (controller.transactions.isEmpty) {
          return const Center(
            child: Text('No transactions added yet'),
          );
        }

        final Map<String, List<TransactionModel>> grouped = {};

        for (final transaction in controller.transactions) {
          grouped.putIfAbsent(transaction.category, () => []);
          grouped[transaction.category]!.add(transaction);
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: grouped.entries.map((entry) {
            return Card(
              color: Colors.white,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 12),
              child: ExpansionTile(
                title: Text(
                  entry.key,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  '${entry.value.length} transaction(s)',
                ),
                children: entry.value.map((transaction) {
                  final isIncome = transaction.isIncome;

                  return ListTile(
                    title: Text(transaction.title),
                    subtitle: Text(
                      '${DateFormat('dd MMM yyyy').format(transaction.date)}'
                          ' • ${transaction.type}',
                    ),
                    leading: Icon(
                      isIncome
                          ? Icons.arrow_downward
                          : Icons.arrow_upward,
                      color: isIncome ? Colors.green : Colors.red,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${isIncome ? '+' : '-'} Rs. '
                              '${NumberFormat('#,##0.##').format(transaction.amount)}',
                          style: TextStyle(
                            color: isIncome ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.edit,
                            color: Colors.blue,
                          ),
                          onPressed: () {
                            Get.to(
                                  () => AddTransactionScreen(
                                transaction: transaction,
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            Get.dialog(
                              AlertDialog(
                                title: const Text('Delete Transaction'),
                                content: const Text(
                                  'Are you sure you want to delete this transaction?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Get.back(),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      controller.deleteTransaction(
                                        transaction.id,
                                      );
                                      Get.back();
                                    },
                                    child: const Text(
                                      'Delete',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            );
          }).toList(),
        );
      }),
    );
  }
}