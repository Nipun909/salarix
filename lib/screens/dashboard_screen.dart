import 'package:flutter/material.dart';
import '../widgets/appbar_header.dart';
import '../widgets/balance_pie_chart.dart';
import '../widgets/category_pie_chart.dart';
import '../widgets/glass_navbar.dart';
import '../main.dart' show routeObserver;

class DashboardScreen extends StatefulWidget {
  final String userName;
  const DashboardScreen({super.key, required this.userName});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with RouteAware, SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _showAddOptions = false;

  double totalBalance = 0;
  double totalIncome = 0;
  double totalExpense = 0;

  // ✔ Only frontend data (NOT from database/back end)
  List<Map<String, dynamic>> transactions = [];

  @override
  void initState() {
    super.initState();
    _setInitialDummyData(); // remove if you want empty screen
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) routeObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  /// ✔ SIMPLE FRONTEND-ONLY DUMMY DATA
  void _setInitialDummyData() {
    transactions = [
      {
        "title": "Salary",
        "amount": 50000.0,
        "type": "income",
        "category": "Job",
        "date": DateTime.now(),
      },
      {
        "title": "Food",
        "amount": 1500.0,
        "type": "expense",
        "category": "Meals",
        "date": DateTime.now(),
      }
    ];
    _recalculateTotals();
  }

  /// ✔ Only recalculates totals (frontend)
  void _recalculateTotals() {
    totalIncome = 0;
    totalExpense = 0;

    for (final tx in transactions) {
      if (tx["type"] == "income") {
        totalIncome += tx["amount"];
      } else {
        totalExpense += tx["amount"];
      }
    }

    totalBalance = totalIncome - totalExpense;
    setState(() {});
  }

  /// ✔ Add transaction locally (no database)
  void _addTransaction(
      String title, double amount, String type, String category) {
    final newTx = {
      "title": title,
      "amount": amount,
      "type": type,
      "category": category,
      "date": DateTime.now(),
    };

    setState(() {
      transactions.insert(0, newTx);
      _recalculateTotals();
    });
  }

  /// ✔ UI bottom sheet – still works but only local
  void _openTransactionSheet(String type) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    final categoryController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 20,
          left: 20,
          right: 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 5,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              Text(
                type == 'income' ? "Add Income" : "Add Expense",
                style:
                const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: "Title",
                  prefixIcon: Icon(Icons.title_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Amount",
                  prefixIcon: Icon(
                    type == 'income' ? Icons.add : Icons.remove,
                  ),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: categoryController,
                decoration: const InputDecoration(
                  labelText: "Category (optional)",
                  prefixIcon: Icon(Icons.category_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (titleController.text.isNotEmpty &&
                        amountController.text.isNotEmpty) {
                      final amount =
                          double.tryParse(amountController.text) ?? 0;
                      final category = categoryController.text.isEmpty
                          ? "General"
                          : categoryController.text;

                      _addTransaction(
                        titleController.text,
                        amount,
                        type,
                        category,
                      );

                      Navigator.pop(context);
                    }
                  },
                  icon: const Icon(Icons.save_alt, color: Colors.white),
                  label: const Text(
                    "Add Transaction",
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  /// ✔ UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          AppBarHeader(
            userName: widget.userName,
            totalBalance: totalBalance,
            totalIncome: totalIncome,
            totalExpense: totalExpense,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(top: 20, bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  BalancePieChart(
                    income: totalIncome,
                    expense: totalExpense,
                  ),
                  const SizedBox(height: 30),
                  if (transactions.isNotEmpty)
                    CategoryPieChart(transactions: transactions),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),

      floatingActionButton: _buildFAB(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

      bottomNavigationBar: GlassNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }

  /// Floating Buttons
  Widget _buildFAB() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        AnimatedSlide(
          duration: const Duration(milliseconds: 400),
          offset: _showAddOptions ? Offset.zero : const Offset(0, 1.2),
          curve: Curves.easeOutBack,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 300),
            opacity: _showAddOptions ? 1 : 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _fabButton("Add Expense", Icons.remove_circle_outline,
                    Colors.redAccent, 'expense'),
                _fabButton("Add Income", Icons.add_circle_outline,
                    Colors.green, 'income'),
              ],
            ),
          ),
        ),

        // Main + button
        FloatingActionButton(
          onPressed: () => setState(() => _showAddOptions = !_showAddOptions),
          backgroundColor: Colors.blueAccent,
          elevation: 6,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: AnimatedRotation(
            turns: _showAddOptions ? 0.5 : 0,
            duration: const Duration(milliseconds: 300),
            child: Icon(
              _showAddOptions ? Icons.close : Icons.add,
              size: 28,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  /// Helper FAB button
  Widget _fabButton(
      String text, IconData icon, Color color, String type) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ElevatedButton.icon(
        onPressed: () {
          setState(() => _showAddOptions = false);
          _openTransactionSheet(type);
        },
        icon: Icon(icon, color: Colors.white),
        label: Text(text, style: const TextStyle(color: Colors.white)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          elevation: 6,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
