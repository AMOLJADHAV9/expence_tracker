import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/transaction_card.dart';
import '../../providers/auth_provider.dart';
import '../../providers/expense_provider.dart';
import '../expense/add_expense_screen.dart';
import '../expense/expense_history_screen.dart';
import '../auth/landing_screen.dart';
import '../profile/profile_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userName = authProvider.user?.displayName ?? 'User';
    return Scaffold(
      appBar: AppBar(
        title: Text('dashboard.title'.tr()),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Show notifications
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
       child: Consumer<ExpenseProvider>(
         builder: (context, expenseProvider, _) {
           return Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               // Welcome section
              Row(
                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                 children: [
                   Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       Text(
                         'dashboard.welcome_back'.tr(),
                        style: const TextStyle(
                        color: AppColors.textSecondary,
                           fontSize: 14,
                         ),
                       ),
                     const SizedBox(height: 4),
                     Text(
                         userName,
                         style: TextStyle(
                           fontSize: 24,
                           fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                         ),
                       ),
                     ],
                   ),
                   GestureDetector(
                     onTap: () {
                       Navigator.push(
                         context,
                         MaterialPageRoute(builder: (_) => const ProfileScreen()),
                       );
                     },
                     child: Container(
                       padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                       color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                       child: const Icon(
                         Icons.person,
                       color: AppColors.primary,
                       ),
                     ),
                   ),
                 ],
               ),
              
            const SizedBox(height: 30),
               
               // Total Balance Card
              Container(
                 padding: const EdgeInsets.all(24),
                 decoration: BoxDecoration(
                   gradient: AppColors.primaryGradient,
                   borderRadius: BorderRadius.circular(20),
                   boxShadow: [
                     BoxShadow(
                     color: AppColors.primary.withOpacity(0.3),
                       blurRadius: 20,
                       offset: const Offset(0, 10),
                     ),
                   ],
                 ),
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                    Row(
                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                       children: [
                       Text(
                           'dashboard.total_balance'.tr(),
                           style: const TextStyle(
                           color: Colors.white70,
                             fontSize: 14,
                           ),
                         ),
                         Container(
                           padding: const EdgeInsets.symmetric(
                             horizontal: 12,
                             vertical: 6,
                           ),
                          decoration: BoxDecoration(
                           color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                           child: Text(
                             'dashboard.active'.tr(),
                             style: const TextStyle(
                             color: Colors.white,
                               fontSize: 12,
                               fontWeight: FontWeight.bold,
                             ),
                           ),
                         ),
                       ],
                     ),
                   const SizedBox(height: 12),
                   Text(
                       '₹${expenseProvider.totalBalance.toStringAsFixed(2)}',
                       style: const TextStyle(
                       color: Colors.white,
                         fontSize: 36,
                         fontWeight: FontWeight.bold,
                       ),
                     ),
                  const SizedBox(height: 20),
                    Row(
                       children: [
                         Expanded(
                       child: GestureDetector(
                         onTap: () {
                           Navigator.push(
                             context,
                             MaterialPageRoute(
                               builder: (context) => const AddExpenseScreen(),
                             ),
                           );
                         },
                         child: _buildBalanceButton(
                           icon: Icons.add,
                           label: 'dashboard.add_money'.tr(),
                         ),
                       ),
                     ),
                      const SizedBox(width: 12),
                         Expanded(
                           child: _buildBalanceButton(
                             icon: Icons.send,
                             label: 'dashboard.send'.tr(),
                           ),
                         ),
                       ],
                     ),
                   ],
                 ),
               ),
              
            const SizedBox(height: 30),
               
               // Income and Expense Cards
              Row(
                 children: [
                   Expanded(
                     child: StatCard(
                       title: 'dashboard.income'.tr(),
                       amount: '₹${expenseProvider.totalIncome.toStringAsFixed(2)}',
                       icon: Icons.arrow_downward,
                       gradientStart: AppColors.income,
                       gradientEnd: const Color(0xFF00A880),
                     ),
                   ),
                 const SizedBox(width: 16),
                   Expanded(
                     child: StatCard(
                       title: 'dashboard.expense'.tr(),
                       amount: '₹${expenseProvider.totalExpense.toStringAsFixed(2)}',
                       icon: Icons.arrow_upward,
                       gradientStart: AppColors.expense,
                       gradientEnd: const Color(0xFFEE5D5D),
                     ),
                   ),
                 ],
               ),
              
            const SizedBox(height: 30),
               
               // Recent Transactions
              Row(
                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                 children: [
                 Text(
                     'dashboard.recent_transactions'.tr(),
                     style: TextStyle(
                       fontSize: 18,
                       fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                     ),
                   ),
                   TextButton(
                     onPressed: () {
                       Navigator.push(
                         context,
                         MaterialPageRoute(
                           builder: (context) => const ExpenseHistoryScreen(),
                         ),
                       );
                     },
                     child: Text(
                       'dashboard.see_all'.tr(),
                      style: const TextStyle(color: AppColors.primary),
                     ),
                   ),
                 ],
               ),
              
            const SizedBox(height: 16),
               
               // Transaction List
               if (expenseProvider.transactions.isEmpty)
                 Center(
                   child: Padding(
                     padding: const EdgeInsets.all(20.0),
                     child: Text(
                       'dashboard.no_transactions'.tr(),
                       style: const TextStyle(color: AppColors.textSecondary),
                     ),
                   ),
                 )
               else
                 ListView.builder(
                   shrinkWrap: true,
                   physics: const NeverScrollableScrollPhysics(),
                   itemCount: expenseProvider.transactions.length > 5 
                       ? 5 
                       : expenseProvider.transactions.length,
                   itemBuilder: (context, index) {
                     final tx = expenseProvider.transactions[index];
                     return TransactionCard(
                       title: tx.title,
                       subtitle: tx.category,
                       amount: '${tx.isExpense ? '-' : '+'}₹${tx.amount.toStringAsFixed(2)}',
                       icon: tx.isExpense ? Icons.shopping_bag : Icons.attach_money,
                       date: tx.date,
                       isExpense: tx.isExpense,
                       onEdit: () {
                         Navigator.push(
                           context,
                           MaterialPageRoute(
                             builder: (context) => AddExpenseScreen(existingTransaction: tx),
                           ),
                         );
                       },
                     );
                   },
                 ),
             ],
           );
         }
       ),
      ),
    );
  }

  Widget _buildBalanceButton({
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
     decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.2),
       borderRadius: BorderRadius.circular(12),
     ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
          color: Colors.white,
            size: 18,
          ),
       const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
            color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
