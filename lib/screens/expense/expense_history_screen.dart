import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/transaction_card.dart';

import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../providers/expense_provider.dart';
import '../../models/transaction_model.dart';
import '../expense/add_expense_screen.dart';

class ExpenseHistoryScreen extends StatefulWidget {
  const ExpenseHistoryScreen({super.key});

  @override
  State<ExpenseHistoryScreen> createState() => _ExpenseHistoryScreenState();
}

class _ExpenseHistoryScreenState extends State<ExpenseHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';
  DateTimeRange? _selectedDateRange;

  final List<String> _filters = [
    'All',
    'Income',
    'Expense',
    'Food',
    'Travel',
    'Shopping',
    'Entertainment',
    'Others'
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      initialDateRange: _selectedDateRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              brightness: Theme.of(context).brightness,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDateRange) {
      setState(() {
        _selectedDateRange = picked;
      });
    }
  }

  void _confirmDelete(BuildContext context, ExpenseProvider provider, TransactionModel tx) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('history.delete_title'.tr()),
        content: Text('history.delete_content'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('history.cancel'.tr()),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              provider.deleteTransaction(tx.id).catchError((e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('history.failed_delete'.tr())),
                );
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('history.success_delete'.tr()),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: Text('history.delete'.tr(), style: const TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  String _getTranslatedFilter(String filter) {
    if (filter == 'All') return 'history.filter_all'.tr();
    if (filter == 'Income') return 'history.filter_income'.tr();
    if (filter == 'Expense') return 'history.filter_expense'.tr();
    return 'categories.${filter.toLowerCase()}'.tr();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('history.title'.tr()),
        actions: [
          IconButton(
            icon: Icon(
              Icons.calendar_month,
              color: _selectedDateRange != null ? AppColors.primary : AppColors.textSecondary,
            ),
            onPressed: _selectDateRange,
          ),
          if (_selectedDateRange != null)
            IconButton(
              icon: const Icon(Icons.clear, color: AppColors.error),
              onPressed: () {
                setState(() {
                  _selectedDateRange = null;
                });
              },
            ),
        ],
      ),
      body: Consumer<ExpenseProvider>(
        builder: (context, expenseProvider, _) {
          final transactions = expenseProvider.transactions;

          if (expenseProvider.isLoading && transactions.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          // Apply filters
          final filteredTransactions = transactions.where((tx) {
            // 1. Search Query
            final query = _searchController.text.toLowerCase();
            if (query.isNotEmpty) {
              if (!tx.title.toLowerCase().contains(query) &&
                  !tx.category.toLowerCase().contains(query)) {
                return false;
              }
            }

            // 2. Category / Type Filter
            if (_selectedFilter != 'All') {
              if (_selectedFilter == 'Income' && tx.isExpense) return false;
              if (_selectedFilter == 'Expense' && !tx.isExpense) return false;
              if (_selectedFilter != 'Income' &&
                  _selectedFilter != 'Expense' &&
                  tx.category != _selectedFilter) {
                    
                // For custom categories like "Food & Dining", do a soft match
                if (!tx.category.toLowerCase().contains(_selectedFilter.toLowerCase())) {
                   return false;
                }
              }
            }

            // 3. Date Range
            if (_selectedDateRange != null) {
              if (tx.date.isBefore(_selectedDateRange!.start) ||
                  tx.date.isAfter(_selectedDateRange!.end.add(const Duration(days: 1)))) {
                return false;
              }
            }

            return true;
          }).toList();

          return Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.all(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF2D3748)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {});
                    },
                    decoration: InputDecoration(
                      hintText: 'history.search_hint'.tr(),
                      prefixIcon: const Icon(Icons.search, color: AppColors.textLight),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            )
                          : null,
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),

              // Filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: _filters.map((filter) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedFilter = filter;
                          });
                        },
                        child: _buildFilterChip(_getTranslatedFilter(filter), _selectedFilter == filter),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 16),
              
              if (_selectedDateRange != null)
                Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20, bottom: 16),
                  child: Text(
                    'history.showing_date'.tr(args: [
                      DateFormat.yMMMd().format(_selectedDateRange!.start),
                      DateFormat.yMMMd().format(_selectedDateRange!.end)
                    ]),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

              // Transactions List
              Expanded(
                child: filteredTransactions.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.search_off,
                              size: 64,
                              color: AppColors.textLight,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'history.no_matching'.tr(),
                              style: const TextStyle(
                                fontSize: 18,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(left: 20, right: 20, bottom: 100),
                        itemCount: filteredTransactions.length,
                        itemBuilder: (context, index) {
                          final tx = filteredTransactions[index];
                          return Dismissible(
                            key: Key(tx.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: AppColors.error,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.delete_outline,
                                color: Colors.white,
                              ),
                            ),
                            confirmDismiss: (direction) async {
                              bool dismiss = false;
                              await showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: Text('history.delete_title'.tr()),
                                  content: Text('history.delete_content'.tr()),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: Text('history.cancel'.tr()),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        dismiss = true;
                                        Navigator.pop(ctx);
                                      },
                                      child: Text('history.delete'.tr(), style: const TextStyle(color: AppColors.error)),
                                    ),
                                  ],
                                ),
                              );
                              return dismiss;
                            },
                            onDismissed: (direction) {
                              expenseProvider.deleteTransaction(tx.id).catchError((e) {
                                 ScaffoldMessenger.of(context).showSnackBar(
                                   SnackBar(content: Text('history.failed_delete'.tr())),
                                 );
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('history.success_delete'.tr()),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            child: TransactionCard(
                              title: tx.title,
                              subtitle: '${'categories.${tx.category.toLowerCase()}'.tr()} • ${DateFormat.yMd().format(tx.date)}',
                              amount: '${tx.isExpense ? '-' : '+'}₹${tx.amount.toStringAsFixed(2)}',
                              icon: tx.isExpense ? Icons.shopping_bag : Icons.attach_money,
                              date: tx.date,
                              isExpense: tx.isExpense,
                              onDelete: () => _confirmDelete(context, expenseProvider, tx), 
                              onEdit: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AddExpenseScreen(existingTransaction: tx),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected 
              ? AppColors.primary 
              : (Theme.of(context).brightness == Brightness.dark 
                  ? const Color(0xFF2D3748) 
                  : const Color(0xFFE2E8F0)),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected 
              ? Colors.white 
              : Theme.of(context).colorScheme.onSurface,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }
}
