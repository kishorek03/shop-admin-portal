import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_admin_portal/models/expense.dart';
import 'package:shop_admin_portal/services/expense_service.dart';
import 'package:shop_admin_portal/services/auth_service.dart';
import 'package:shop_admin_portal/widgets/loading_indicator.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({Key? key}) : super(key: key);

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  List<Expense> _expenses = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    try {
      if (mounted) {
        setState(() {
          _isLoading = true;
          _error = null;
        });
      }

      final expenseService = Provider.of<ExpenseService>(context, listen: false);
      // Fixed range for June 2025
      final DateTime start = DateTime(2025, 6, 1, 0, 0, 0);
      final DateTime end = DateTime(2025, 6, 30, 23, 59, 59);
      final expenses = await expenseService.getAllExpenses(start: start, end: end);
      
      if (mounted) {
        setState(() {
          _expenses = expenses;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _deleteExpense(Expense expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Are you sure you want to delete this expense?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final expenseService = Provider.of<ExpenseService>(context, listen: false);
        await expenseService.deleteExpense(expense.id!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Expense deleted successfully')),
          );
          _loadExpenses();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete expense: $e')),
          );
        }
      }
    }
  }

  void _editExpense(Expense expense) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ExpenseEditScreen(expense: expense),
      ),
    ).then((_) => _loadExpenses());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses Management'),
        backgroundColor: Colors.orange[800],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadExpenses,
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingIndicator()
          : _error != null
              ? _buildErrorWidget()
              : _buildExpensesList(),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error, size: 64, color: Colors.red[300]),
          const SizedBox(height: 16),
          Text(
            'Error loading expenses',
            style: TextStyle(fontSize: 18, color: Colors.red[700]),
          ),
          const SizedBox(height: 8),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadExpenses,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildExpensesList() {
    if (_expenses.isEmpty) {
      return const Center(
        child: Text(
          'No expenses found',
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      );
    }

    final auth = Provider.of<AuthService>(context, listen: false);
    final canEdit = auth.isLoggedIn;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _expenses.length,
      itemBuilder: (context, index) {
        final expense = _expenses[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(
              expense.item ?? 'Unknown Expense',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Quantity: ${expense.quantity?.toStringAsFixed(2) ?? '-'} ${expense.unitName ?? ''}'),
                Text('Category: ${expense.categoryName ?? 'N/A'} (ID: ${expense.categoryId ?? '-'} )'),
                Text('Payment: ${expense.paymentMethodName ?? 'N/A'}'),
                Text('Amount: ₹${expense.amount?.toStringAsFixed(2) ?? '0.00'}'),
                Text('Date: ${expense.createdAt?.toString().split(' ')[0] ?? 'Unknown'}'),
                if (expense.remarks != null && expense.remarks!.isNotEmpty)
                  Text('Remarks: ${expense.remarks}'),
              ],
            ),
            trailing: canEdit
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _editExpense(expense),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteExpense(expense),
                      ),
                    ],
                  )
                : null,
          ),
        );
      },
    );
  }
}

class ExpenseEditScreen extends StatefulWidget {
  final Expense expense;

  const ExpenseEditScreen({Key? key, required this.expense}) : super(key: key);

  @override
  State<ExpenseEditScreen> createState() => _ExpenseEditScreenState();
}

class _ExpenseEditScreenState extends State<ExpenseEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _itemController;
  late TextEditingController _quantityController;
  late TextEditingController _amountController;
  late TextEditingController _unitNameController;
  late TextEditingController _categoryNameController;
  late TextEditingController _paymentMethodNameController;
  late TextEditingController _remarksController;
  late DateTime _createdAt;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _itemController = TextEditingController(text: widget.expense.item ?? '');
    _quantityController = TextEditingController(text: widget.expense.quantity?.toString() ?? '');
    _amountController = TextEditingController(text: widget.expense.amount?.toString() ?? '');
    _unitNameController = TextEditingController(text: widget.expense.unitName ?? '');
    _categoryNameController = TextEditingController(text: widget.expense.categoryName ?? '');
    _paymentMethodNameController = TextEditingController(text: widget.expense.paymentMethodName ?? '');
    _remarksController = TextEditingController(text: widget.expense.remarks ?? '');
    _createdAt = widget.expense.createdAt ?? DateTime.now();
  }

  @override
  void dispose() {
    _itemController.dispose();
    _quantityController.dispose();
    _unitNameController.dispose();
    _categoryNameController.dispose();
    _paymentMethodNameController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _saveExpense() async {
    if (!_formKey.currentState!.validate()) return;

    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final expenseService = Provider.of<ExpenseService>(context, listen: false);
      final updatedExpense = widget.expense.copyWith(
        item: _itemController.text,
        quantity: double.tryParse(_quantityController.text),
        amount: double.tryParse(_amountController.text),
        unitName: _unitNameController.text,
        categoryName: _categoryNameController.text,
        paymentMethodName: _paymentMethodNameController.text,
        remarks: _remarksController.text,
        createdAt: _createdAt,
      );

      await expenseService.updateExpense(widget.expense.id!, updatedExpense);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Expense updated successfully')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update expense: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Expense'),
        backgroundColor: Colors.orange[800],
        foregroundColor: Colors.white,
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _itemController,
                decoration: const InputDecoration(
                  labelText: 'Item',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter item';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _quantityController,
                decoration: const InputDecoration(
                  labelText: 'Quantity',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  border: OutlineInputBorder(),
                  prefixText: '₹',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter amount';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _unitNameController,
                decoration: const InputDecoration(
                  labelText: 'Unit Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _categoryNameController,
                decoration: const InputDecoration(
                  labelText: 'Category Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _paymentMethodNameController,
                decoration: const InputDecoration(
                  labelText: 'Payment Method',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _remarksController,
                decoration: const InputDecoration(
                  labelText: 'Remarks',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('Created At'),
                subtitle: Text(_createdAt.toString().split(' ')[0]),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _createdAt,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (date != null && mounted) {
                    setState(() {
                      _createdAt = date;
                    });
                  }
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveExpense,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange[800],
                    foregroundColor: Colors.white,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
