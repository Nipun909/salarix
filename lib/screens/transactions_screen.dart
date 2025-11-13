import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../main.dart';
import '../main.dart' show rootScaffoldMessengerKey;
import '../widgets/transaction_card.dart';
import '../widgets/glass_navbar.dart';
import '../screens/profile.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen>
    with TickerProviderStateMixin {
  int _currentIndex = 1;
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  List<Map<String, dynamic>> allTransactions = [];

  double totalIncome = 0;
  double totalExpense = 0;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('transactions');
    if (data != null) {
      final List decoded = json.decode(data);
      setState(() {
        allTransactions = decoded.map((e) {
          e['date'] = DateTime.parse(e['date']);
          return Map<String, dynamic>.from(e);
        }).toList();
        allTransactions.sort((a, b) => b['date'].compareTo(a['date']));
        _calculateTotals();
      });
    } else {
      setState(() => allTransactions = []);
    }
  }

  Future<void> _saveTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = json.encode(allTransactions.map((e) {
      return {
        ...e,
        'date': e['date'].toString(),
      };
    }).toList());
    await prefs.setString('transactions', encoded);
  }

  void _calculateTotals() {
    totalIncome = 0;
    totalExpense = 0;
    for (var tx in allTransactions) {
      if (tx['type'] == 'income') {
        totalIncome += tx['amount'];
      } else {
        totalExpense += tx['amount'];
      }
    }
  }

  void _deleteTransaction(int index) async {
    if (index < 0 || index >= allTransactions.length) return; // ✅ safe guard

    final removedTx = allTransactions[index];

    // ✅ 1. Animate out *before* removing from list
    _listKey.currentState?.removeItem(
      index,
          (context, animation) => SlideTransition(
        position: Tween<Offset>(
          begin: Offset.zero,
          end: const Offset(1.5, 0), // move right and fade out
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        )),
        child: FadeTransition(
          opacity: animation,
          child: TransactionCard(
            title: removedTx['title'],
            date: DateFormat('MMM dd, yyyy').format(removedTx['date']),
            amount: removedTx['amount'].toDouble(),
            type: removedTx['type'],
            onDelete: () {},
          ),
        ),
      ),
      duration: const Duration(milliseconds: 350),
    );

    // ✅ 2. Wait slightly for animation start
    await Future.delayed(const Duration(milliseconds: 50));

    // ✅ 3. Then remove from the list and save
    setState(() {
      allTransactions.removeAt(index);
      _calculateTotals();
    });

    await _saveTransactions();

    // ✅ 4. Wait for rebuild
    await Future.delayed(const Duration(milliseconds: 100));

    // ✅ 5. Show snackbar globally (safe from context errors)
    rootScaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text("Transaction deleted: ${removedTx['title']}"),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(milliseconds: 1500), // ✅ show only 1.5 seconds
      ),
    );

  }


  Future<void> _handleRefresh() async {
    await _loadTransactions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("All Transactions"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color(0xFF1261D1),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // === Summary ===
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.blueAccent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(18),
              border:
              Border.all(color: Colors.blueAccent.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem("Income", totalIncome, Colors.green),
                _buildSummaryItem("Expense", totalExpense, Colors.redAccent),
                _buildSummaryItem(
                    "Balance", totalIncome - totalExpense, Colors.blueAccent),
              ],
            ),
          ),

          // === Transactions List ===
          Expanded(
            child: RefreshIndicator(
              onRefresh: _handleRefresh,
              color: Colors.blueAccent,
              child: allTransactions.isEmpty
                  ? const Center(
                child: Text(
                  "No transactions yet.",
                  style: TextStyle(color: Colors.black54, fontSize: 16),
                ),
              )
                  : AnimatedList(
                key: _listKey,
                initialItemCount: allTransactions.length,
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 14),
                itemBuilder: (context, index, animation) {
                  final tx = allTransactions[index];
                  final formattedDate =
                  DateFormat('MMM dd, yyyy').format(tx['date']);

                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(1, 0),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    )),
                    child: FadeTransition(
                      opacity: animation,
                      child: TransactionCard(
                        title: tx['title'],
                        date: formattedDate,
                        amount: tx['amount'].toDouble(),
                        type: tx['type'],
                        onDelete: () => _deleteTransaction(index),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: GlassNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 0) {
            Navigator.pop(context);
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
          } else {
            setState(() => _currentIndex = index);
          }
        },
      ),
    );
  }

  Widget _buildSummaryItem(String title, double value, Color color) {
    return Column(
      children: [
        Text(title,
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700])),
        const SizedBox(height: 5),
        Text("Rs ${value.toStringAsFixed(2)}",
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}
