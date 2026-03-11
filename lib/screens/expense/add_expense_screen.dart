import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/expense_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

import '../../models/transaction_model.dart';

class AddExpenseScreen extends StatefulWidget {
  final TransactionModel? existingTransaction;
  final bool isTab;

  const AddExpenseScreen({super.key, this.existingTransaction, this.isTab = false});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
    
  late String _selectedCategory;
  late bool _isExpense;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final tx = widget.existingTransaction;
    _amountController = TextEditingController(text: tx != null ? tx.amount.toString() : '');
    _noteController = TextEditingController(text: tx?.title ?? '');
    _selectedCategory = tx?.category ?? 'Food';
    _isExpense = tx?.isExpense ?? true;
    _selectedDate = tx?.date ?? DateTime.now();
  }

  final List<Map<String, dynamic>> _categories = [
    {'name': 'Food', 'icon': Icons.restaurant, 'color': AppColors.expense},
    {'name': 'Transport', 'icon': Icons.directions_car, 'color': Colors.orange},
    {'name': 'Shopping', 'icon': Icons.shopping_bag, 'color': Colors.purple},
    {'name': 'Entertainment', 'icon': Icons.movie, 'color': Colors.pink},
    {'name': 'Bills', 'icon': Icons.receipt_long, 'color': Colors.red},
    {'name': 'Health', 'icon': Icons.favorite, 'color': Colors.teal},
    {'name': 'Salary', 'icon': Icons.attach_money, 'color': AppColors.income},
    {'name': 'Other', 'icon': Icons.more_horiz, 'color': Colors.grey},
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
  final DateTime? picked = await showDatePicker(
    context: context,
     initialDate: _selectedDate,
    firstDate: DateTime(2020),
     lastDate: DateTime.now(),
      builder: (context, child) {
       return Theme(
        data: Theme.of(context).copyWith(
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
         ),
        ),
        child: child!,
       );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('add_transaction.title'.tr()),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              _amountController.clear();
              _noteController.clear();
              setState(() {
                _selectedCategory = 'Food';
                _selectedDate = DateTime.now();
              });
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
       padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
       child: Form(
         key: _formKey,
         child: Column(
           crossAxisAlignment: CrossAxisAlignment.start,
           children: [
             // Transaction Type Toggle
             Container(
               padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
                 borderRadius: BorderRadius.circular(12),
                 border: Border.all(
                   color: Theme.of(context).brightness == Brightness.dark
                       ? const Color(0xFF2D3748)
                       : const Color(0xFFE2E8F0),
                 ),
               ),
               child: Row(
                 children: [
                   Expanded(
                     child: _buildTypeToggle(
                       label: 'add_transaction.expense'.tr(),
                       icon: Icons.arrow_upward,
                       isExpense: true,
                     ),
                   ),
                   Expanded(
                     child: _buildTypeToggle(
                       label: 'add_transaction.income'.tr(),
                       icon: Icons.arrow_downward,
                       isExpense: false,
                     ),
                   ),
                 ],
               ),
             ),
            
          const SizedBox(height: 30),
             
             // Amount Input
            Text(
               'add_transaction.amount'.tr(),
               style: const TextStyle(
                 fontSize: 16,
                 fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
               ),
             ),
          const SizedBox(height: 12),
             Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
                 borderRadius: BorderRadius.circular(16),
                 border: Border.all(
                   color: Theme.of(context).brightness == Brightness.dark
                       ? const Color(0xFF2D3748)
                       : const Color(0xFFE2E8F0),
                 ),
                 boxShadow: AppShadows.subtleShadow,
               ),
               child: Row(
                 children: [
                   const Text(
                     '₹',
                    style: TextStyle(
                   color: AppColors.primary,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                   ),
                 const SizedBox(width: 8),
                   Expanded(
                     child: TextField(
                      controller: _amountController,
                       keyboardType: TextInputType.number,
                       style: TextStyle(
                         fontSize: 32,
                         fontWeight: FontWeight.bold,
                       color: Theme.of(context).colorScheme.onSurface,
                       ),
                       decoration: const InputDecoration(
                         hintText: '0.00',
                         hintStyle: TextStyle(
                           fontSize: 32,
                           fontWeight: FontWeight.bold,
                         color: AppColors.textLight,
                         ),
                         border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                       ),
                     ),
                   ),
                 ],
               ),
             ),
            
          const SizedBox(height: 30),
             
             // Category Selection
            Text(
               'add_transaction.category'.tr(),
               style: const TextStyle(
                 fontSize: 16,
                 fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
               ),
             ),
          const SizedBox(height: 12),
             GridView.builder(
               shrinkWrap: true,
               physics: const NeverScrollableScrollPhysics(),
               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                 crossAxisCount: 4,
                 crossAxisSpacing: 12,
                 mainAxisSpacing: 12,
                 childAspectRatio: 1,
               ),
               itemCount: _categories.length,
               itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category['name'];
                 return _buildCategoryItem(
                   name: 'categories.${category['name'].toLowerCase()}'.tr(),
                   icon: category['icon'],
                  color: category['color'],
                   isSelected: isSelected,
                   onTap: () {
                     setState(() {
                       _selectedCategory = category['name'];
                     });
                   },
                 );
               },
             ),
            
          const SizedBox(height: 30),
             
             // Date Selector
            Text(
               'add_transaction.date'.tr(),
               style: const TextStyle(
                 fontSize: 16,
                 fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
               ),
             ),
          const SizedBox(height: 12),
             InkWell(
               onTap: () => _selectDate(context),
              child: Container(
                padding: const EdgeInsets.all(16),
               decoration: BoxDecoration(
               color: Theme.of(context).colorScheme.surface,
                 borderRadius: BorderRadius.circular(12),
                 border: Border.all(
                   color: Theme.of(context).brightness == Brightness.dark
                       ? const Color(0xFF2D3748)
                       : const Color(0xFFE2E8F0),
                 ),
               ),
                child: Row(
                  children: [
                   const Icon(
                     Icons.calendar_today,
                   color: AppColors.primary,
                    ),
                const SizedBox(width: 16),
                    Text(
                      '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                      style: TextStyle(
                        fontSize: 16,
                      color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                const Spacer(),
                   const Icon(
                     Icons.arrow_drop_down,
                   color: AppColors.textLight,
                    ),
                  ],
                ),
              ),
             ),
            
          const SizedBox(height: 30),
             
             // Note Field
            Text(
               'add_transaction.note'.tr(),
               style: const TextStyle(
                 fontSize: 16,
                 fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
               ),
             ),
          const SizedBox(height: 12),
             CustomTextField(
               hint: 'add_transaction.note_hint'.tr(),
             controller: _noteController,
               maxLines: 3,
             ),
            
          const SizedBox(height: 40),
             
             // Save Button
             CustomButton(
               text: 'add_transaction.save'.tr(),
               icon: Icons.check,
               gradient: _isExpense 
                   ? AppColors.expenseGradient 
                   : AppColors.incomeGradient,
               onPressed: () {
                 if (_formKey.currentState!.validate()) {
                   final amount = double.tryParse(_amountController.text) ?? 0.0;
                   if (amount <= 0) {
                     ScaffoldMessenger.of(context).showSnackBar(
                       SnackBar(content: Text('add_transaction.invalid_amount'.tr())),
                     );
                     return;
                   }

                   final provider = Provider.of<ExpenseProvider>(context, listen: false);
                   final title = _noteController.text.trim().isNotEmpty ? _noteController.text.trim() : _selectedCategory;

                   if (widget.existingTransaction == null) {
                     provider.addTransaction(
                       title,
                       amount,
                       _selectedDate,
                       _selectedCategory,
                       _isExpense,
                     );
                     
                     ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('add_transaction.success_save'.tr()),
                        backgroundColor: AppColors.success,
                       ),
                     );
                   } else {
                     provider.updateTransaction(
                       widget.existingTransaction!.id,
                       title,
                       amount,
                       _selectedDate,
                       _selectedCategory,
                       _isExpense,
                     );

                     ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('add_transaction.success_update'.tr()),
                        backgroundColor: AppColors.success,
                       ),
                     );
                   }
                   
                   if (widget.isTab) {
                     _amountController.clear();
                     _noteController.clear();
                     setState(() {
                       _selectedCategory = 'Food';
                       _selectedDate = DateTime.now();
                     });
                   } else {
                     Navigator.pop(context);
                   }
                 }
               },
             ),
           ],
         ),
       ),
      ),
    );
  }

  Widget _buildTypeToggle({
    required String label,
    required IconData icon,
    required bool isExpense,
  }) {
   final isSelected = _isExpense == isExpense;
    return GestureDetector(
      onTap: () {
        setState(() {
          _isExpense = isExpense;
        });
      },
      child: Container(
       padding: const EdgeInsets.symmetric(vertical: 12),
       decoration: BoxDecoration(
       color: isSelected 
            ? (isExpense ? AppColors.expense : AppColors.income)
            : Colors.transparent,
         borderRadius: BorderRadius.circular(10),
       ),
       child: Row(
         mainAxisAlignment: MainAxisAlignment.center,
         children: [
           Icon(
             icon,
           color: isSelected ? Colors.white : AppColors.textLight,
             size: 20,
           ),
       const SizedBox(width: 8),
           Text(
             label,
             style: TextStyle(
             color: isSelected ? Colors.white : AppColors.textLight,
               fontWeight: FontWeight.w600,
               fontSize: 15,
             ),
           ),
         ],
       ),
      ),
    );
  }

  Widget _buildCategoryItem({
    required String name,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
       child: Container(
        decoration: BoxDecoration(
        color: isSelected ? color.withOpacity(0.1) : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
          color: isSelected 
              ? color 
              : (Theme.of(context).brightness == Brightness.dark 
                  ? const Color(0xFF2D3748) 
                  : const Color(0xFFE2E8F0)),
           width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
            color: isSelected ? color : Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
              size: 28,
            ),
        const SizedBox(height: 6),
            Text(
              name,
              style: TextStyle(
              color: isSelected ? color : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                fontSize: 12,
               fontWeight: FontWeight.w500,
             ),
           ),
         ],
       ),
      ),
    );
  }
}
