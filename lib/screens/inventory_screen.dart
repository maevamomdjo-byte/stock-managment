import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:store_and_sales_system/models/product.dart';
import 'package:store_and_sales_system/models/stock_log.dart';
import 'package:store_and_sales_system/models/category.dart';
import 'package:store_and_sales_system/services/database_helper.dart';
import 'package:store_and_sales_system/utils.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> with TickerProviderStateMixin {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  late TabController _tabController;

  List<Product> _products = [];
  List<Product> _lowStockProducts = [];
  List<StockLog> _stockLogs = [];
  List<Category> _categories = [];
  bool _isLoading = true;

  int? _selectedCategoryId;
  String _selectedFilter = 'all';
  final List<String> _filterOptions = ['all', 'low_stock', 'out_of_stock'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadInventoryData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadInventoryData() async {
    setState(() => _isLoading = true);

    try {
      final products = await _dbHelper.getProducts();
      final lowStockProducts = await _dbHelper.getLowStockProducts();
      final stockLogs = await _dbHelper.getStockLogs();
      final categories = await _dbHelper.getCategories();

      setState(() {
        _products = products;
        _lowStockProducts = lowStockProducts;
        _stockLogs = stockLogs;
        _categories = categories;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading inventory data: $e');
      setState(() => _isLoading = false);
    }
  }

  List<Product> get _filteredProducts {
    List<Product> filtered = List.from(_products);

    if (_selectedCategoryId != null) {
      filtered = filtered.where((p) => p.categoryId == _selectedCategoryId).toList();
    }

    switch (_selectedFilter) {
      case 'low_stock':
        filtered = filtered.where((p) => p.isLowStock && p.currentStock > 0).toList();
        break;
      case 'out_of_stock':
        filtered = filtered.where((p) => p.currentStock <= 0).toList();
        break;
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadInventoryData,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Theme.of(context).colorScheme.onPrimary,
          unselectedLabelColor: Theme.of(context).colorScheme.onPrimary.withOpacity(0.7),
          indicatorColor: Theme.of(context).colorScheme.onPrimary,
          tabs: const [
            Tab(text: 'Stock Overview', icon: Icon(Icons.inventory_rounded)),
            Tab(text: 'Stock Logs', icon: Icon(Icons.history_rounded)),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildStockOverviewTab(),
                _buildStockLogsTab(),
              ],
            ),
    );
  }

  Widget _buildStockOverviewTab() {
    return Column(
      children: [
        _buildInventorySummary(),
        _buildFiltersBar(),
        Expanded(
          child: _filteredProducts.isEmpty
              ? _buildEmptyState()
              : _buildProductsList(),
        ),
      ],
    );
  }

  Widget _buildInventorySummary() {
    final totalProducts = _products.length;
    final lowStockCount = _lowStockProducts.length;
    final outOfStockCount = _products.where((p) => p.currentStock <= 0).length;
    final totalValue = _products.fold<double>(0, (sum, p) => sum + (p.currentStock * p.purchasePrice));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Inventory Summary',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12.0,
            runSpacing: 12.0,
            children: [
              _buildSummaryCard('Total Products', '$totalProducts', Icons.inventory_2_rounded, Colors.blue),
              _buildSummaryCard('Low Stock', '$lowStockCount', Icons.warning_rounded, Colors.orange),
              _buildSummaryCard('Out of Stock', '$outOfStockCount', Icons.remove_circle_rounded, Colors.red),
              _buildSummaryCard('Total Value', '${formatAmountFCFA(totalValue)}', Icons.attach_money_rounded, Colors.green),
            ],
          ),
        ],
      ),
    );
  }

  /// ✅ Correction responsive
  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 120, maxWidth: 160),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// ✅ Correction responsive
  Widget _buildFiltersBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        spacing: 12.0,
        runSpacing: 12.0,
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.45,
            child: DropdownButtonFormField<String>(
              value: _selectedFilter,
              decoration: const InputDecoration(
                labelText: 'Filter by Stock',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: _filterOptions
                  .map((filter) => DropdownMenuItem(
                        value: filter,
                        child: Text(filter.replaceAll('_', ' ').toUpperCase()),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => _selectedFilter = value!),
            ),
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.45,
            child: DropdownButtonFormField<int?>(
              value: _selectedCategoryId,
              decoration: const InputDecoration(
                labelText: 'Filter by Category',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: [
                const DropdownMenuItem<int?>(value: null, child: Text('All Categories')),
                ..._categories.map((category) => DropdownMenuItem<int?>(
                      value: category.id,
                      child: Text(category.name),
                    )),
              ],
              onChanged: (value) => setState(() => _selectedCategoryId = value),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text('No products found', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.grey[600])),
          const SizedBox(height: 8),
          Text('Try adjusting your filters', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey[500])),
        ],
      ),
    );
  }

  Widget _buildProductsList() {
    return RefreshIndicator(
      onRefresh: _loadInventoryData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredProducts.length,
        itemBuilder: (context, index) {
          final product = _filteredProducts[index];
          return _buildProductCard(product);
        },
      ),
    );
  }

  /// ✅ Correction responsive
  Widget _buildProductCard(Product product) {
    final category = _categories.firstWhere(
      (cat) => cat.id == product.categoryId,
      orElse: () => Category(name: 'Unknown', description: ''),
    );

    final stockStatusColor = product.currentStock <= 0
        ? Colors.red
        : product.isLowStock
            ? Colors.orange
            : Colors.green;

    final stockStatusText = product.currentStock <= 0
        ? 'Out of Stock'
        : product.isLowStock
            ? 'Low Stock'
            : 'In Stock';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(category.name, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.primary)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: stockStatusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(stockStatusText, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: stockStatusColor, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16.0,
              runSpacing: 12.0,
              children: [
                _buildInfoColumn('Current Stock', '${product.currentStock} ${product.unit}'),
                _buildInfoColumn('Min Level', '${product.minStockLevel} ${product.unit}'),
                _buildInfoColumn('Unit Value', '₦${NumberFormat('#,###.00').format(product.purchasePrice)}'),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12.0,
              runSpacing: 12.0,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.4,
                  child: OutlinedButton.icon(
                    onPressed: () => _showStockUpdateDialog(product),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add Stock'),
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.4,
                  child: OutlinedButton.icon(
                    onPressed: () => _showStockAdjustDialog(product),
                    icon: const Icon(Icons.edit_rounded, size: 18),
                    label: const Text('Adjust'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
        Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }

  // StockLogs (inchangé)
  Widget _buildStockLogsTab() {
    return _stockLogs.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history_rounded, size: 80, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text('No stock logs yet', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.grey[600])),
                const SizedBox(height: 8),
                Text('All changes to stock will appear here', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey[500])),
              ],
            ),
          )
        : RefreshIndicator(
            onRefresh: _loadInventoryData,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _stockLogs.length,
              itemBuilder: (context, index) => _buildStockLogCard(_stockLogs[index]),
            ),
          );
  }

  Widget _buildStockLogCard(StockLog log) {
    final product = _products.firstWhere(
      (p) => p.id == log.productId,
      orElse: () => Product(
        name: 'Unknown Product',
        description: '',
        purchasePrice: 0,
        sellingPrice: 0,
        unit: 'pcs',
        currentStock: 0,
        minStockLevel: 0,
        categoryId: 1,
      ),
    );

    final logIcon = _getStockLogIcon(log.type);
    final logColor = _getStockLogColor(log.type);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: logColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Icon(logIcon, color: logColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(log.reason, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
                  const SizedBox(height: 4),
                  Text(DateFormat('MMM d, y - h:mm a').format(log.timestamp), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[500])),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${log.quantityChange > 0 ? '+' : ''}${log.quantityChange}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: log.quantityChange > 0 ? Colors.green : Colors.red),
                ),
                Text('${log.newStock} total', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getStockLogIcon(StockLogType type) {
    switch (type) {
      case StockLogType.sale:
        return Icons.shopping_cart_rounded;
      case StockLogType.restock:
        return Icons.add_box_rounded;
      case StockLogType.adjustment:
        return Icons.tune_rounded;
      case StockLogType.initialStock:
        return Icons.inventory_rounded;
    }
  }

  Color _getStockLogColor(StockLogType type) {
    switch (type) {
      case StockLogType.sale:
        return Colors.orange;
      case StockLogType.restock:
        return Colors.green;
      case StockLogType.adjustment:
        return Colors.blue;
      case StockLogType.initialStock:
        return Colors.purple;
    }
  }

  // Dialogs (inchangés)
  void _showStockUpdateDialog(Product product) { /* ... */ }
  void _showStockAdjustDialog(Product product) { /* ... */ }
}
