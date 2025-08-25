import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_admin_portal/models/sale.dart';
import 'package:shop_admin_portal/services/sale_service.dart';
import 'package:shop_admin_portal/services/auth_service.dart';
import 'package:shop_admin_portal/widgets/loading_indicator.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({Key? key}) : super(key: key);

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  List<Sale> _sales = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSales();
  }
  String _productNameFromId(int? productId) {
    if (productId == 1) return 'Sugarcane Juice';
    if (productId == 2) return 'Buttermilk';
    return productId != null ? 'Product #$productId' : 'Unknown';
  }

  Future<void> _loadSales() async {
    try {
      if (mounted) {
        setState(() {
          _isLoading = true;
          _error = null;
        });
      }

      final saleService = Provider.of<SaleService>(context, listen: false);
      final sales = await saleService.getAllSales();
      
      if (mounted) {
        setState(() {
          _sales = sales;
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

  Future<void> _deleteSale(Sale sale) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Are you sure you want to delete this sale?'),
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
        final saleService = Provider.of<SaleService>(context, listen: false);
        await saleService.deleteSale(sale.id!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sale deleted successfully')),
          );
          _loadSales();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete sale: $e')),
          );
        }
      }
    }
  }

  void _editSale(Sale sale) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SaleEditScreen(sale: sale),
      ),
    ).then((_) => _loadSales());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales Management'),
        backgroundColor: Colors.green[800],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadSales,
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingIndicator()
          : _error != null
              ? _buildErrorWidget()
              : _buildSalesList(),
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
            'Error loading sales',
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
            onPressed: _loadSales,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildSalesList() {
    if (_sales.isEmpty) {
      return const Center(
        child: Text(
          'No sales found',
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      );
    }

    final auth = Provider.of<AuthService>(context, listen: false);
    final canEdit = auth.isLoggedIn;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _sales.length,
      itemBuilder: (context, index) {
        final sale = _sales[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(
              'Product: ${_productNameFromId(sale.productId)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (sale.flavourId != null)
                  Text('Flavour Id: ${sale.flavourId}'),
                Text('Quantity: ${sale.quantity ?? '-'}'),
                Text('Sale Price: ₹${sale.salePrice?.toStringAsFixed(2) ?? '0.00'}'),
                Text('Amount: ₹${sale.amount?.toStringAsFixed(2) ?? '0.00'}'),
                if (sale.parcel != null)
                  Text('Parcel: ${sale.parcel == true ? 'Yes' : 'No'}'),
                Text('Date: ${sale.createdAt?.toString().split(' ')[0] ?? 'Unknown'}'),
              ],
            ),
            trailing: canEdit
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _editSale(sale),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteSale(sale),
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

class SaleEditScreen extends StatefulWidget {
  final Sale sale;

  const SaleEditScreen({Key? key, required this.sale}) : super(key: key);

  @override
  State<SaleEditScreen> createState() => _SaleEditScreenState();
}

class _SaleEditScreenState extends State<SaleEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _productIdController;
  late TextEditingController _quantityController;
  late TextEditingController _salePriceController;
  late TextEditingController _amountController;
  late DateTime _createdAt;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _productIdController = TextEditingController(text: widget.sale.productId?.toString() ?? '');
    _quantityController = TextEditingController(text: widget.sale.quantity?.toString() ?? '');
    _salePriceController = TextEditingController(text: widget.sale.salePrice?.toString() ?? '');
    _amountController = TextEditingController(text: widget.sale.amount?.toString() ?? '');
    _createdAt = widget.sale.createdAt ?? DateTime.now();
  }

  @override
  void dispose() {
    _productIdController.dispose();
    _quantityController.dispose();
    _salePriceController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _saveSale() async {
    if (!_formKey.currentState!.validate()) return;

    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final saleService = Provider.of<SaleService>(context, listen: false);
      final updatedSale = widget.sale.copyWith(
        productId: int.tryParse(_productIdController.text),
        quantity: int.tryParse(_quantityController.text),
        salePrice: double.tryParse(_salePriceController.text),
        amount: double.tryParse(_amountController.text),
        createdAt: _createdAt,
      );

      await saleService.updateSale(widget.sale.id!, updatedSale);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sale updated successfully')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update sale: $e')),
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
        title: const Text('Edit Sale'),
        backgroundColor: Colors.green[800],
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
                controller: _productIdController,
                decoration: const InputDecoration(
                  labelText: 'Product Id',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _quantityController,
                decoration: const InputDecoration(
                  labelText: 'Quantity',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter quantity';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _salePriceController,
                decoration: const InputDecoration(
                  labelText: 'Sale Price',
                  border: OutlineInputBorder(),
                  prefixText: '₹',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter sale price';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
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
                  onPressed: _isLoading ? null : _saveSale,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[800],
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
