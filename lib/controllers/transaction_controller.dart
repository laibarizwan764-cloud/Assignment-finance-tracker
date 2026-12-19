import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/transaction_model.dart';

class TransactionController extends GetxController {
  final GetStorage storage = GetStorage();

  final RxList<TransactionModel> transactions =
      <TransactionModel>[].obs;

  final RxList<String> expenseCategories = <String>[
    'Food',
    'Transport',
    'Shopping',
    'Bills',
    'Health',
    'Education',
    'Other',
  ].obs;

  final RxList<String> incomeCategories = <String>[
    'Salary',
    'Business',
    'Freelance',
    'Gift',
    'Other',
  ].obs;

  @override
  void onInit() {
    super.onInit();
    loadTransactions();
    loadCategories();
  }

  void loadTransactions() {
    final List? savedData = storage.read('transactions');

    if (savedData != null) {
      transactions.assignAll(
        savedData.map(
              (item) => TransactionModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        ).toList(),
      );
    }
  }

  void saveTransactions() {
    storage.write(
      'transactions',
      transactions.map((item) => item.toJson()).toList(),
    );
  }

  void loadCategories() {
    final List? savedExpenses =
    storage.read('expenseCategories');

    final List? savedIncomes =
    storage.read('incomeCategories');

    if (savedExpenses != null) {
      expenseCategories.assignAll(
        savedExpenses.map((item) => item.toString()).toList(),
      );
    }

    if (savedIncomes != null) {
      incomeCategories.assignAll(
        savedIncomes.map((item) => item.toString()).toList(),
      );
    }
  }

  bool addCategory(String type, String category) {
    final name = category.trim();

    if (name.isEmpty) return false;

    final categories = type == 'Income'
        ? incomeCategories
        : expenseCategories;

    final alreadyExists = categories.any(
          (item) => item.toLowerCase() == name.toLowerCase(),
    );

    if (alreadyExists) return false;

    categories.add(name);

    storage.write(
      type == 'Income' ? 'incomeCategories' : 'expenseCategories',
      categories.toList(),
    );

    return true;
  }

  double get totalIncome {
    return transactions
        .where((item) => item.isIncome)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get totalExpenses {
    return transactions
        .where((item) => !item.isIncome)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get balance => totalIncome - totalExpenses;

  void addTransaction(TransactionModel transaction) {
    transactions.add(transaction);
    saveTransactions();
  }

  void editTransaction(TransactionModel updatedTransaction) {
    final index = transactions.indexWhere(
          (item) => item.id == updatedTransaction.id,
    );

    if (index != -1) {
      transactions[index] = updatedTransaction;
      saveTransactions();
    }
  }

  void deleteTransaction(String id) {
    transactions.removeWhere((item) => item.id == id);
    saveTransactions();
  }
}