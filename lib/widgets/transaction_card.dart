import 'package:flutter/material.dart';

class TransactionCard extends StatelessWidget {
  final String title;
  final String date;
  final double amount;
  final String type;
  final VoidCallback onDelete; // ✅ Callback to handle deletion

  const TransactionCard({
    super.key,
    required this.title,
    required this.date,
    required this.amount,
    required this.type,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = type.toLowerCase() == "income";

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        child: ListTile(
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          leading: CircleAvatar(
            backgroundColor: isIncome ? Colors.green : Colors.redAccent,
            radius: 25,
            child: Icon(
              isIncome ? Icons.arrow_downward : Icons.arrow_upward,
              color: Colors.white,
              size: 22,
            ),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          subtitle: Text(
            date,
            style: const TextStyle(color: Colors.black54, fontSize: 13),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 💰 Amount
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Text(
                  "Rs ${amount.toStringAsFixed(2)}",
                  style: TextStyle(
                    color: isIncome ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),

              // 🗑️ Delete Button
              IconButton(
                tooltip: "Delete transaction",
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      title: const Text(
                        "Delete Transaction?",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      content: const Text(
                        "Are you sure you want to delete this transaction? This action cannot be undone.",
                        style: TextStyle(fontSize: 15),
                      ),
                      actionsPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: const Text(
                            "Cancel",
                            style: TextStyle(color: Colors.grey, fontSize: 15),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            "Delete",
                            style:
                            TextStyle(color: Colors.white, fontSize: 15),
                          ),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    onDelete(); // ✅ Trigger delete only once
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
