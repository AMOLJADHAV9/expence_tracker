import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/transaction_model.dart';
import 'package:uuid/uuid.dart';

class ExpenseProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<TransactionModel> _transactions = [];
  bool _isLoading = false;

  ExpenseProvider() {
    initListener();
  }

  bool get isLoading => _isLoading;

  List<TransactionModel> get transactions {
    final sorted = [..._transactions];
    sorted.sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  double get totalBalance {
    return totalIncome - totalExpense;
  }

  double get totalIncome {
    return _transactions
        .where((tx) => !tx.isExpense)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  double get totalExpense {
    return _transactions
        .where((tx) => tx.isExpense)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  void initListener() {
    final user = _auth.currentUser;
    if (user != null) {
      _isLoading = true;
      notifyListeners();

      _firestore
          .collection('users')
          .doc(user.uid)
          .collection('transactions')
          .snapshots()
          .listen((snapshot) {
        _transactions = snapshot.docs
            .map((doc) => TransactionModel.fromMap(doc.data()))
            .toList();
        
        _isLoading = false;
        notifyListeners();
      }, onError: (error) {
        _isLoading = false;
        notifyListeners();
      });
    } else {
        _transactions = [];
        notifyListeners();
    }
  }

  Future<void> addTransaction(
      String title, double amount, DateTime date, String category, bool isExpense) async {
    
    final user = _auth.currentUser;
    if (user == null) return;

    final newTx = TransactionModel(
      id: const Uuid().v4(),
      title: title,
      amount: amount,
      date: date,
      category: category,
      isExpense: isExpense,
    );

    // Optimistically add to local state
    _transactions.add(newTx);
    notifyListeners();

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('transactions')
          .doc(newTx.id)
          .set(newTx.toMap());
    } catch (e) {
      // Revert if failed
      _transactions.removeWhere((tx) => tx.id == newTx.id);
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateTransaction(
      String id, String title, double amount, DateTime date, String category, bool isExpense) async {
    
    final user = _auth.currentUser;
    if (user == null) return;

    final updatedTx = TransactionModel(
      id: id,
      title: title,
      amount: amount,
      date: date,
      category: category,
      isExpense: isExpense,
    );

    // Save for potential rollback
    final txIndex = _transactions.indexWhere((tx) => tx.id == id);
    if (txIndex == -1) return;
    final oldTx = _transactions[txIndex];

    // Optimistically update local state
    _transactions[txIndex] = updatedTx;
    notifyListeners();

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('transactions')
          .doc(id)
          .update(updatedTx.toMap());
    } catch (e) {
      // Revert if failed
      _transactions[txIndex] = oldTx;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteTransaction(String id) async {
    final user = _auth.currentUser;
    if (user == null) return;

    // Save for potential rollback
    final txToDelete = _transactions.firstWhere((tx) => tx.id == id);

    // Optimistically remove from local state
    _transactions.removeWhere((tx) => tx.id == id);
    notifyListeners();

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('transactions')
          .doc(id)
          .delete();
    } catch (e) {
      // Revert if failed
      _transactions.add(txToDelete);
      notifyListeners();
      rethrow;
    }
  }
}
