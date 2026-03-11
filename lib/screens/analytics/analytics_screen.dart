import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../providers/expense_provider.dart';
import '../../models/transaction_model.dart';
import 'package:intl/intl.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('analytics.title'.tr()),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () {
              // TODO: Show date range picker
            },
          ),
        ],
      ),
      body: Consumer<ExpenseProvider>(
        builder: (context, expenseProvider, _) {
          final totalIncome = expenseProvider.totalIncome;
          final totalExpense = expenseProvider.totalExpense;
          
          // Basic budget calculation (using income as budget)
          final budgetUsedPercentage = totalIncome > 0 ? (totalExpense / totalIncome).clamp(0.0, 1.0) : 0.0;
          
          // Calculate category breakdown
          final categoryTotals = <String, double>{};
          for (var tx in expenseProvider.transactions.where((tx) => tx.isExpense)) {
            categoryTotals[tx.category] = (categoryTotals[tx.category] ?? 0.0) + tx.amount;
          }
          
          final sortedCategories = categoryTotals.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildSummaryCard(
                        context: context,
                        title: 'analytics.total_income'.tr(),
                        amount: '₹${totalIncome.toStringAsFixed(2)}',
                        color: AppColors.income,
                        icon: Icons.trending_up,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildSummaryCard(
                        context: context,
                        title: 'analytics.total_expense'.tr(),
                        amount: '₹${totalExpense.toStringAsFixed(2)}',
                        color: AppColors.expense,
                        icon: Icons.trending_down,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Monthly Overview
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: AppShadows.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'analytics.overview'.tr(),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'This Month', // Keep this or translate later if needed
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      
                      // Progress Bar
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'analytics.budget_usage'.tr(),
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).scaffoldBackgroundColor,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: budgetUsedPercentage,
                                      backgroundColor: Colors.transparent,
                                      valueColor: const AlwaysStoppedAnimation<Color>(
                                        AppColors.primary,
                                      ),
                                      minHeight: 8,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${(budgetUsedPercentage * 100).toStringAsFixed(0)}%',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              Text(
                                'analytics.budget_of'.tr(args: ['₹${totalIncome.toStringAsFixed(0)}']),
                                style: const TextStyle(
                                  color: AppColors.textLight,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Category Breakdown
                if (sortedCategories.isNotEmpty) ...[
                  Text(
                    'analytics.spending_by_category'.tr(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Top Categories List
                  ...sortedCategories.map((entry) {
                    final isFood = entry.key.toLowerCase().contains('food');
                    final isTravel = entry.key.toLowerCase().contains('transport') || entry.key.toLowerCase().contains('travel');
                    final isShopping = entry.key.toLowerCase().contains('shop');
                    final isEntertainment = entry.key.toLowerCase().contains('entertai');
                    
                    Color color = Colors.grey;
                    IconData icon = Icons.category;
                    
                    if (isFood) { color = AppColors.expense; icon = Icons.restaurant; }
                    else if (isTravel) { color = Colors.orange; icon = Icons.directions_car; }
                    else if (isShopping) { color = Colors.purple; icon = Icons.shopping_bag; }
                    else if (isEntertainment) { color = Colors.pink; icon = Icons.movie; }
                    
                    final percentage = totalExpense > 0 ? entry.value / totalExpense : 0.0;
                    
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: _buildCategoryItem(
                        context: context,
                        name: 'categories.${entry.key.toLowerCase()}'.tr(), // translated category
                        amount: '₹${entry.value.toStringAsFixed(2)}',
                        percentage: percentage,
                        color: color,
                        icon: icon,
                      ),
                    );
                  }).toList(),
                ] else ...[
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Text(
                        'analytics.no_expenses'.tr(),
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard({
    required BuildContext context,
    required String title,
    required String amount,
    required Color color,
    required IconData icon,
  }) {
    return Container(
     padding: const EdgeInsets.all(20),
     decoration: BoxDecoration(
    color: color.withOpacity(0.1),
       borderRadius: BorderRadius.circular(16),
       border: Border.all(color: color.withOpacity(0.2)),
     ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
      const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
          color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
      const SizedBox(height: 4),
          Text(
            amount,
            style: TextStyle(
          color: color,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem({
    required BuildContext context,
    required String name,
    required String amount,
    required double percentage,
    required Color color,
    required IconData icon,
  }) {
    return Container(
     padding: const EdgeInsets.all(16),
     decoration: BoxDecoration(
    color: Theme.of(context).colorScheme.surface,
       borderRadius: BorderRadius.circular(12),
       boxShadow: AppShadows.subtleShadow,
     ),
      child: Row(
        children: [
          Container(
           padding: const EdgeInsets.all(10),
           decoration: BoxDecoration(
          color: color.withOpacity(0.1),
             borderRadius: BorderRadius.circular(10),
           ),
            child: Icon(icon, color: color, size: 22),
          ),
      const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            const SizedBox(height: 4),
                Container(
                 height: 6,
                 decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                   borderRadius: BorderRadius.circular(3),
                 ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                     value: percentage,
                      backgroundColor: Colors.transparent,
                     valueColor: AlwaysStoppedAnimation<Color>(color),
                      minHeight: 6,
                    ),
                  ),
                ),
              ],
            ),
          ),
      const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
          const SizedBox(height: 2),
              Text(
                '${(percentage * 100).toInt()}%',
                style: const TextStyle(
                color: AppColors.textLight,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

}
