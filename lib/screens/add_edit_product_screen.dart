import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:store_and_sales_system/models/product.dart';
import 'package:store_and_sales_system/models/category.dart';
import 'package:store_and_sales_system/services/database_helper.dart';

class AddEditProductScreen extends StatefulWidget {
  final Product? product;

  const AddEditProductScreen({super.key, this.product});

  bool get isEditing => product != null;

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Form controllers
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _purchasePriceController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _stockController = TextEditingController();
  final _minStockController = TextEditingController();

  // Form state
  List<Category> _categories = [];
  int? _selectedCategoryId;
  String _selectedUnit = 'pieces';
  bool _isLoading = false;

  final List<String> _units = [
    'pieces',
    'kg',
    'g',
    'liters',
    'ml',
    'meters',
    'cm',
    'boxes',
    'packs',
    'bottles',
    'bags',
    'cartons'
  ];

  @override
  void initState() {
    super.initState();
    _loadCategories();
    if (widget.isEditing) {
      _populateFormFields();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _barcodeController.dispose();
    _purchasePriceController.dispose();
    _sellingPriceController.dispose();
    _stockController.dispose();
    _minStockController.dispose();
    super.dispose();
  }

  void _populateFormFields() {
    final product = widget.product!;
    _nameController.text = product.name;
    _descriptionController.text = product.description;
    _barcodeController.text = product.barcode ?? '';
    _purchasePriceController.text = product.purchasePrice.toString();
    _sellingPriceController.text = product.sellingPrice.toString();
    _stockController.text = product.currentStock.toString();
    _minStockController.text = product.minStockLevel.toString();
    _selectedCategoryId = product.categoryId;
    _selectedUnit = product.unit;
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await _dbHelper.getCategories();
      setState(() {
        _categories = categories;
        if (_categories.isNotEmpty && _selectedCategoryId == null) {
          _selectedCategoryId = _categories.first.id;
        }
      });
    } catch (e) {
      _showErrorSnackBar('Failed to load categories');
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategoryId == null) {
      _showErrorSnackBar('Please select a category');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final product = Product(
        id: widget.product?.id,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        barcode: _barcodeController.text.trim().isEmpty ? null : _barcodeController.text.trim(),
        purchasePrice: double.parse(_purchasePriceController.text),
        sellingPrice: double.parse(_sellingPriceController.text),
        unit: _selectedUnit,
        currentStock: int.parse(_stockController.text),
        minStockLevel: int.parse(_minStockController.text),
        categoryId: _selectedCategoryId!,
      );

      if (widget.isEditing) {
        await _dbHelper.updateProduct(product);
        _showSuccessSnackBar('Product updated successfully');
      } else {
        await _dbHelper.insertProduct(product);
        _showSuccessSnackBar('Product added successfully');
      }

      Navigator.pop(context, true);
    } catch (e) {
      _showErrorSnackBar('Failed to save product: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Product' : 'Add Product'),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            TextButton(
              onPressed: _saveProduct,
              child: Text(
                widget.isEditing ? 'UPDATE' : 'SAVE',
                style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
      body: SafeArea( // ✅ empêche les chevauchements avec barre système
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildBasicInfoSection(),
                const SizedBox(height: 16),
                _buildPricingSection(),
                const SizedBox(height: 16),
                _buildInventorySection(),
                const SizedBox(height: 16),
                _buildAdditionalInfoSection(),
                const SizedBox(height: 24),
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Basic Information', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Product Name *', prefixIcon: Icon(Icons.inventory_rounded)),
            validator: (value) => value == null || value.trim().isEmpty ? 'Product name is required' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _descriptionController,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Description *', prefixIcon: Icon(Icons.description_rounded)),
            validator: (value) => value == null || value.trim().isEmpty ? 'Description is required' : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            value: _categories.any((c) => c.id == _selectedCategoryId) ? _selectedCategoryId : null,
            decoration: const InputDecoration(labelText: 'Category *', prefixIcon: Icon(Icons.category_rounded)),
            items: _categories.map((c) => DropdownMenuItem<int>(value: c.id, child: Text(c.name))).toList(),
            onChanged: (val) => setState(() => _selectedCategoryId = val),
            validator: (value) => value == null ? 'Please select a category' : null,
          ),
        ]),
      ),
    );
  }

  Widget _buildPricingSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Pricing', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Flexible(
                child: TextFormField(
                  controller: _purchasePriceController,
                  decoration: const InputDecoration(labelText: 'Purchase Price *', prefixIcon: Icon(Icons.money_off_rounded)),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: TextFormField(
                  controller: _sellingPriceController,
                  decoration: const InputDecoration(labelText: 'Selling Price *', prefixIcon: Icon(Icons.attach_money_rounded)),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildProfitIndicator(),
        ]),
      ),
    );
  }

  Widget _buildProfitIndicator() {
    final purchasePrice = double.tryParse(_purchasePriceController.text) ?? 0;
    final sellingPrice = double.tryParse(_sellingPriceController.text) ?? 0;
    final profit = sellingPrice - purchasePrice;
    final profitPercentage = purchasePrice > 0 ? (profit / purchasePrice) * 100 : 0;

    return Text(
      'Profit: ${profit.toStringAsFixed(2)} (${profitPercentage.toStringAsFixed(1)}%)',
      style: TextStyle(color: profit > 0 ? Colors.green : Colors.grey, fontWeight: FontWeight.w600),
    );
  }

  Widget _buildInventorySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Inventory', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _units.contains(_selectedUnit) ? _selectedUnit : null,
            decoration: const InputDecoration(labelText: 'Unit *', prefixIcon: Icon(Icons.straighten_rounded)),
            items: _units.map((u) => DropdownMenuItem(value: u, child: Text(u.toUpperCase()))).toList(),
            onChanged: (val) => setState(() => _selectedUnit = val ?? 'pieces'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Flexible(
                child: TextFormField(
                  controller: _stockController,
                  decoration: const InputDecoration(labelText: 'Current Stock *', prefixIcon: Icon(Icons.inventory_rounded)),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: TextFormField(
                  controller: _minStockController,
                  decoration: const InputDecoration(labelText: 'Min Stock Level *', prefixIcon: Icon(Icons.warning_rounded)),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) => value == null || value.isEmpty ? 'Required' : null,
                ),
              ),
            ],
          ),
        ]),
      ),
    );
  }

  Widget _buildAdditionalInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Additional Information', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextFormField(
            controller: _barcodeController,
            decoration: const InputDecoration(labelText: 'Barcode (Optional)', prefixIcon: Icon(Icons.qr_code_rounded)),
          ),
        ]),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(children: [
      SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          onPressed: _isLoading ? null : _saveProduct,
          icon: _isLoading ? const CircularProgressIndicator(strokeWidth: 2) : Icon(widget.isEditing ? Icons.update : Icons.save),
          label: Text(widget.isEditing ? 'UPDATE PRODUCT' : 'SAVE PRODUCT'),
        ),
      ),
      if (widget.isEditing) ...[
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            onPressed: _isLoading ? null : () => _showDeleteDialog(),
            icon: const Icon(Icons.delete, color: Colors.red),
            label: const Text('DELETE PRODUCT', style: TextStyle(color: Colors.red)),
          ),
        ),
      ]
    ]);
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete "${widget.product?.name}" ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteProduct();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteProduct() async {
    setState(() => _isLoading = true);
    try {
      await _dbHelper.deleteProduct(widget.product!.id!);
      _showSuccessSnackBar('Product deleted');
      Navigator.pop(context, true);
    } catch (e) {
      _showErrorSnackBar('Failed to delete');
    } finally {
      setState(() => _isLoading = false);
    }
  }
}
