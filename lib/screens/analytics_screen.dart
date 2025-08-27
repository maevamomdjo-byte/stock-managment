import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:store_and_sales_system/services/database_helper.dart';
import 'package:store_and_sales_system/widgets/analytics_card.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> with TickerProviderStateMixin {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  late TabController _tabController;
  
  bool _isLoading = true;
  Map<String, double> _todaysSales = {};
  Map<String, double> _weeklySales = {};
  Map<String, double> _monthlySales = {};
  List<Map<String, dynamic>> _topProducts = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAnalyticsData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAnalyticsData() async {
    setState(() => _isLoading = true);
    
    try {
      // Load different time period analytics
      final today = DateTime.now();
      final weekStart = today.subtract(Duration(days: today.weekday - 1));
      final monthStart = DateTime(today.year, today.month, 1);

      // Today's sales
      final todaySales = await _dbHelper.getDailySales(date: today);
      
      // Weekly sales
      final weeklySales = await _dbHelper.getSalesWithProducts(
        startDate: weekStart,
        endDate: today,
      );
      
      // Monthly sales
      final monthlySales = await _dbHelper.getSalesWithProducts(
        startDate: monthStart,
        endDate: today,
      );

      // Top selling products
      final topProducts = await _dbHelper.getTopSellingProducts(limit: 10);

      // Calculate totals
      double weeklyRevenue = 0;
      double weeklyProfit = 0;
      int weeklyTransactions = weeklySales.length;

      for (var sale in weeklySales) {
        weeklyRevenue += sale['total_amount'];
        weeklyProfit += (sale['unit_price'] - sale['purchase_price']) * sale['quantity'];
      }

      double monthlyRevenue = 0;
      double monthlyProfit = 0;
      int monthlyTransactions = monthlySales.length;

      for (var sale in monthlySales) {
        monthlyRevenue += sale['total_amount'];
        monthlyProfit += (sale['unit_price'] - sale['purchase_price']) * sale['quantity'];
      }

      setState(() {
        _todaysSales = todaySales;
        _weeklySales = {
          'transaction_count': weeklyTransactions.toDouble(),
          'total_revenue': weeklyRevenue,
          'total_profit': weeklyProfit,
        };
        _monthlySales = {
          'transaction_count': monthlyTransactions.toDouble(),
          'total_revenue': monthlyRevenue,
          'total_profit': monthlyProfit,
        };
        _topProducts = topProducts;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading analytics data: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadAnalyticsData,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Theme.of(context).colorScheme.onPrimary,
          unselectedLabelColor: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.7),
          indicatorColor: Theme.of(context).colorScheme.onPrimary,
          tabs: const [
            Tab(text: 'Overview', icon: Icon(Icons.dashboard_rounded)),
            Tab(text: 'Sales', icon: Icon(Icons.trending_up_rounded)),
            Tab(text: 'Products', icon: Icon(Icons.inventory_rounded)),
          ],
        ),
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : TabBarView(
            controller: _tabController,
            children: [
              _buildOverviewTab(),
              _buildSalesTab(),
              _buildProductsTab(),
            ],
          ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Business Overview',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          // Today's metrics
          _buildTimeMetrics('Today', _todaysSales),
          const SizedBox(height: 16),
          
          // This week's metrics
          _buildTimeMetrics('This Week', _weeklySales),
          const SizedBox(height: 16),
          
          // This month's metrics
          _buildTimeMetrics('This Month', _monthlySales),
          const SizedBox(height: 24),
          
          // Quick insights
          _buildQuickInsights(),
        ],
      ),
    );
  }

  Widget _buildTimeMetrics(String period, Map<String, double> data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              period,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildMetricItem(
                    'Transactions',
                    '${data['transaction_count']?.toInt() ?? 0}',
                    Icons.receipt_long_rounded,
                    Colors.blue,
                  ),
                ),
                Expanded(
                 child: _buildMetricItem(
                    'Revenue',
                    '${formatAmountFCFA(data['total_revenue'] ?? 0)}',
                    Icons.attach_money_rounded,
                    Colors.green,
                  ),
                ),
                Expanded(
                  child: _buildMetricItem(
                    'Profit',
                    '${formatAmountFCFA(data['total_profit'] ?? 0)}',
                    Icons.trending_up_rounded,
                    Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 32),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickInsights() {
    final todayRevenue = _todaysSales['total_revenue'] ?? 0;
    final weeklyRevenue = _weeklySales['total_revenue'] ?? 0;
    final monthlyRevenue = _monthlySales['total_revenue'] ?? 0;
    
    final avgDailyRevenue = weeklyRevenue / 7;
    final avgWeeklyRevenue = monthlyRevenue / 4;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Text(
                  'Quick Insights',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16) ,
            SizedBox(width: 8),
            _buildInsightItem(
              'Daily Average Revenue',
              '${formatAmountFCFA(avgDailyRevenue)}',
              todayRevenue > avgDailyRevenue ? Icons.trending_up_rounded : Icons.trending_down_rounded,
              todayRevenue > avgDailyRevenue ? Colors.green : Colors.red,
            ),
            const Divider(),
            _buildInsightItem(
              'Weekly Average Revenue',
              '${formatAmountFCFA(avgWeeklyRevenue)}',
              weeklyRevenue > avgWeeklyRevenue ? Icons.trending_up_rounded : Icons.trending_down_rounded,
              weeklyRevenue > avgWeeklyRevenue ? Colors.green : Colors.red,
            ),
            const Divider(),
            _buildInsightItem(
              'Total Products Sold',
              '${_topProducts.fold<int>(0, (sum, product) => sum + (product['total_sold'] as int? ?? 0))}',
              Icons.inventory_rounded,
              Colors.blue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightItem(String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSalesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sales Performance',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          // Revenue comparison
          AnalyticsCard(
            title: 'Revenue Comparison',
            icon: Icons.bar_chart_rounded,
            color: Colors.green,
            child: Column(
              children: [
                _buildComparisonRow('Today', _todaysSales['total_revenue'] ?? 0),
                const SizedBox(height: 8),
                _buildComparisonRow('This Week', _weeklySales['total_revenue'] ?? 0),
                const SizedBox(height: 8),
                _buildComparisonRow('This Month', _monthlySales['total_revenue'] ?? 0),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Profit comparison
          AnalyticsCard(
            title: 'Profit Comparison',
            icon: Icons.trending_up_rounded,
            color: Colors.orange,
            child: Column(
              children: [
                _buildComparisonRow('Today', _todaysSales['total_profit'] ?? 0),
                const SizedBox(height: 8),
                _buildComparisonRow('This Week', _weeklySales['total_profit'] ?? 0),
                const SizedBox(height: 8),
                _buildComparisonRow('This Month', _monthlySales['total_profit'] ?? 0),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonRow(String period, double amount) {
    final maxAmount = [
      _todaysSales['total_revenue'] ?? 0,
      _weeklySales['total_revenue'] ?? 0,
      _monthlySales['total_revenue'] ?? 0,
    ].reduce((a, b) => a > b ? a : b);
    
    final percentage = maxAmount > 0 ? (amount / maxAmount) : 0.0;
    
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            period,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Expanded(
          child: Container(
            height: 20,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: percentage,
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 100,
          child: Text(
            'F${formatAmountFCFA(amount)}',
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProductsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Top Selling Products',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          if (_topProducts.isEmpty)
            const Center(
              child: Column(
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No sales data available',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            )
          else
            ...(_topProducts.asMap().entries.map((entry) {
              final index = entry.key;
              final product = entry.value;
              return _buildTopProductCard(index + 1, product);
            }).toList()),
        ],
      ),
    );
  }

  Widget _buildTopProductCard(int rank, Map<String, dynamic> product) {
    final profitMargin = (product['selling_price'] as double) - (product['purchase_price'] as double);
    final profitPercentage = profitMargin / (product['purchase_price'] as double) * 100;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _getRankColor(rank).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  '$rank',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _getRankColor(rank),
                    fontSize: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['name'],
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Sold: ${product['total_sold']} ${product['unit']}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${formatAmountFCFA(product['total_revenue'])}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                Text(
                  '${profitPercentage.toStringAsFixed(1)}% profit',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getRankColor(int rank) {
    switch (rank) {
      case 1:
        return Colors.amber;
      case 2:
        return Colors.grey[400]!;
      case 3:
        return Colors.brown;
      default:
        return Colors.blue;
    }
  }

  String formatAmountFCFA(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      return NumberFormat('#,##0.00').format(amount);
    }
  }
}