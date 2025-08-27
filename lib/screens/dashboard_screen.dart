import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:store_and_sales_system/services/database_helper.dart';
import 'package:store_and_sales_system/models/product.dart';
import 'package:store_and_sales_system/widgets/metric_card.dart';
import 'package:store_and_sales_system/widgets/quick_action_card.dart';
import 'package:store_and_sales_system/utils.dart';
import 'package:store_and_sales_system/screens/products_screen.dart';
import 'package:store_and_sales_system/screens/sales_screen.dart';
import 'package:store_and_sales_system/screens/inventory_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  bool _isLoading = true;
  
  // Dashboard metrics
  Map<String, double> _todaySales = {};
  List<Product> _lowStockProducts = [];
  int _totalProducts = 0;
  int _totalCategories = 0;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    
    try {
      // Load today's sales data
      final todaySales = await _dbHelper.getDailySales();
      
      // Load low stock products
      final lowStockProducts = await _dbHelper.getLowStockProducts();
      
      // Get total products count
      final products = await _dbHelper.getProducts();
      
      // Get total categories count
      final categories = await _dbHelper.getCategories();
      
      setState(() {
        _todaySales = todaySales;
        _lowStockProducts = lowStockProducts;
        _totalProducts = products.length;
        _totalCategories = categories.length;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading dashboard data: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.store_rounded, color: Theme.of(context).colorScheme.onPrimary),
            const SizedBox(width: 12),
            const Text('Store Manager'),
          ],
        ),
        actions: [
          if (_lowStockProducts.isNotEmpty)
            IconButton(
              icon: Stack(
                children: [
                  const Icon(Icons.warning_rounded),
                  if (_lowStockProducts.isNotEmpty)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '${_lowStockProducts.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              onPressed: () {
                _showLowStockDialog();
              },
            ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadDashboardData,
          ),
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _loadDashboardData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome section
                  _buildWelcomeSection(),
                  const SizedBox(height: 24),
                  
                  // Today's metrics
                  _buildTodayMetrics(),
                  const SizedBox(height: 24),
                  
                  // Quick actions
                  _buildQuickActions(),
                  const SizedBox(height: 24),
                  
                  // Business overview
                  _buildBusinessOverview(),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildWelcomeSection() {
    final now = DateTime.now();
    final formatter = DateFormat('EEEE, MMMM d, y');
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome Back! 👋',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            formatter.format(now),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayMetrics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Today\'s Performance',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: MetricCard(
                title: 'Sales',
                value: '${_todaySales['transaction_count']?.toInt() ?? 0}',
                subtitle: 'transactions',
                icon: Icons.shopping_cart_rounded,
                color: const Color(0xFF4CAF50),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MetricCard(
                title: 'Revenue',
                value: '${formatAmountFCFA(_todaySales['total_revenue'] ?? 0)}',
                subtitle: 'today',
                icon: Icons.attach_money_rounded,
                color: const Color(0xFF2196F3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        MetricCard(
          title: 'Profit',
          value: '${formatAmountFCFA(_todaySales['total_profit'] ?? 0)}',
          subtitle: 'today\'s profit',
          icon: Icons.trending_up_rounded,
          color: const Color(0xFFFF9800),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                title: 'New Sale',
                subtitle: 'Process a sale',
                icon: Icons.add_shopping_cart_rounded,
                color: const Color(0xFF4CAF50),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => SalesScreen()),);

                  // Navigate to sales screen
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickActionCard(
                title: 'Add Product',
                subtitle: 'Register new item',
                icon: Icons.add_box_rounded,
                color: const Color(0xFF2196F3),
                
                
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => ProductsScreen( )),);
                  // Navigate to add product
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                title: 'Scan Product',
                subtitle: 'QR/Barcode scan',
                icon: Icons.qr_code_scanner_rounded,
                color: const Color(0xFFFF9800),
                onTap: () {
                  // Navigate to scanner
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickActionCard(
                title: 'Stock Update',
                subtitle: 'Manage inventory',
                icon: Icons.inventory_rounded,
                color: const Color(0xFF9C27B0),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => InventoryScreen()),);
                
                  // Navigate to inventory
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBusinessOverview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Business Overview',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildOverviewRow('Total Products', '$_totalProducts', Icons.inventory_2_rounded),
                const Divider(),
                _buildOverviewRow('Categories', '$_totalCategories', Icons.category_rounded),
                const Divider(),
                _buildOverviewRow('Low Stock Items', '${_lowStockProducts.length}', Icons.warning_rounded, 
                  isWarning: _lowStockProducts.isNotEmpty),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewRow(String title, String value, IconData icon, {bool isWarning = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            icon, 
            color: isWarning ? Colors.orange : Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: isWarning ? Colors.orange : null,
            ),
          ),
        ],
      ),
    );
  }

  void _showLowStockDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.warning_rounded, color: Colors.orange),
                const SizedBox(width: 12),
                Text(
                  'Low Stock Alert',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_lowStockProducts.isEmpty)
              const Text('No low stock items')
            else
              ...(_lowStockProducts.take(5).map((product) => ListTile(
                leading: const Icon(Icons.inventory_rounded, color: Colors.orange),
                title: Text(product.name),
                subtitle: Text('Stock: ${product.currentStock} ${product.unit}'),
                trailing: Text(
                  'Min: ${product.minStockLevel}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )).toList()),
            if (_lowStockProducts.length > 5)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'and ${_lowStockProducts.length - 5} more items...',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}