import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_theme.dart';
import '../../services/mock_service.dart';

class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primary,
        title: Text(
          'Financial Analysis',
          style: AppTextStyles.h2.copyWith(color: Colors.white),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Metrics'),
            Tab(text: 'Inventory'),
            Tab(text: 'Top Stock'),
            Tab(text: 'Top Value'),
          ],
        ),
      ),
      body: Consumer<MockDataService>(
        builder: (context, service, _) {
          final items = service.items;
          final sales = service.sales;
          final purchases = service.purchases;

          // Calculate financial metrics
          final totalProducts = items.length;
          final totalStockValue = items.fold<double>(
            0,
            (sum, item) => sum + (item.price * item.stockQty),
          );
          final totalInStock = items.fold<int>(
            0,
            (sum, item) => sum + item.stockQty,
          );

          int totalSoldQuantity = 0;
          double totalSalesRevenue = 0;
          for (var sale in sales) {
            for (var item in sale.items) {
              totalSoldQuantity += item.quantity;
              totalSalesRevenue += (item.price * item.quantity);
            }
          }

          int totalPurchasedQuantity = 0;
          double totalPurchaseCost = 0;
          for (var purchase in purchases) {
            for (var item in purchase.items) {
              totalPurchasedQuantity += item.quantity;
              totalPurchaseCost += (item.costPrice * item.quantity);
            }
          }

          final profitMargin = totalSalesRevenue - totalPurchaseCost;
          final profitPercentage = totalSalesRevenue > 0
              ? (profitMargin / totalSalesRevenue * 100)
              : 0.0;

          return TabBarView(
            controller: _tabController,
            children: [
              // Tab 1: Financial Metrics
              _buildMetricsTab(
                totalProducts,
                totalInStock,
                totalSoldQuantity,
                totalStockValue,
                totalSalesRevenue,
                totalPurchaseCost,
                profitMargin,
                profitPercentage,
              ),
              // Tab 2: Inventory Summary
              _buildInventorySummaryTab(
                items,
                totalInStock,
                totalProducts,
                totalPurchasedQuantity,
              ),
              // Tab 3: Top 3 by Stock
              _buildTopByStockTab(items),
              // Tab 4: Top 3 by Value
              _buildTopByValueTab(items),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMetricsTab(
    int totalProducts,
    int totalInStock,
    int totalSoldQuantity,
    double totalStockValue,
    double totalSalesRevenue,
    double totalPurchaseCost,
    double profitMargin,
    double profitPercentage,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: FadeInLeft(
                  delay: const Duration(milliseconds: 100),
                  child: _buildMetricCard(
                    title: 'Total Products',
                    value: totalProducts.toString(),
                    icon: Icons.inventory_2,
                    color: AppColors.info,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FadeInRight(
                  delay: const Duration(milliseconds: 100),
                  child: _buildMetricCard(
                    title: 'In Stock',
                    value: totalInStock.toString(),
                    icon: Icons.warehouse,
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FadeInLeft(
                  delay: const Duration(milliseconds: 200),
                  child: _buildMetricCard(
                    title: 'Total Sold',
                    value: totalSoldQuantity.toString(),
                    icon: Icons.shopping_cart,
                    color: Colors.orange,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FadeInRight(
                  delay: const Duration(milliseconds: 200),
                  child: _buildMetricCard(
                    title: 'Stock Value',
                    value: 'ZMW ${totalStockValue.toStringAsFixed(0)}',
                    icon: Icons.trending_up,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Financial Summary', style: AppTextStyles.h2),
                const SizedBox(height: 16),
                // Row 1: Revenue and Cost
                Row(
                  children: [
                    Expanded(
                      child: _buildFinancialCard(
                        title: 'Total Sales Revenue',
                        amount: totalSalesRevenue,
                        icon: Icons.trending_up,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildFinancialCard(
                        title: 'Purchase Cost',
                        amount: totalPurchaseCost,
                        icon: Icons.shopping_cart,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Row 2: Profit and Margin
                Row(
                  children: [
                    Expanded(
                      child: _buildFinancialCard(
                        title: 'Gross Profit',
                        amount: profitMargin,
                        icon: Icons.attach_money,
                        color: profitMargin >= 0
                            ? AppColors.success
                            : AppColors.error,
                        isProfit: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildProfitMarginCard(
                        title: 'Profit Margin',
                        percentage: profitPercentage,
                        color: profitPercentage >= 0
                            ? AppColors.success
                            : AppColors.error,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInventorySummaryTab(
    List<Item> items,
    int totalInStock,
    int totalProducts,
    int totalPurchasedQuantity,
  ) {
    final lowStockCount = items.where((i) => i.stockQty < 10).length;
    final avgStockPerProduct =
        totalInStock / (totalProducts > 0 ? totalProducts : 1);
    final outOfStockCount = items.where((i) => i.stockQty == 0).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Main Metrics Row 1
          Row(
            children: [
              Expanded(
                child: FadeInLeft(
                  delay: const Duration(milliseconds: 100),
                  child: _buildMetricCard(
                    title: 'Total Items',
                    value: totalInStock.toString(),
                    icon: Icons.inventory_2,
                    color: AppColors.success,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FadeInRight(
                  delay: const Duration(milliseconds: 100),
                  child: _buildMetricCard(
                    title: 'Total Products',
                    value: totalProducts.toString(),
                    icon: Icons.inventory_2,
                    color: AppColors.info,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Main Metrics Row 2
          Row(
            children: [
              Expanded(
                child: FadeInLeft(
                  delay: const Duration(milliseconds: 200),
                  child: _buildMetricCard(
                    title: 'Low Stock Items',
                    value: lowStockCount.toString(),
                    icon: Icons.warning_amber,
                    color: Colors.orange,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FadeInRight(
                  delay: const Duration(milliseconds: 200),
                  child: _buildMetricCard(
                    title: 'Out of Stock',
                    value: outOfStockCount.toString(),
                    icon: Icons.block,
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Main Metrics Row 3
          Row(
            children: [
              Expanded(
                child: FadeInLeft(
                  delay: const Duration(milliseconds: 300),
                  child: _buildMetricCard(
                    title: 'Avg Stock/Product',
                    value: avgStockPerProduct.toStringAsFixed(1),
                    icon: Icons.show_chart,
                    color: AppColors.secondary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FadeInRight(
                  delay: const Duration(milliseconds: 300),
                  child: _buildMetricCard(
                    title: 'Purchased Items',
                    value: totalPurchasedQuantity.toString(),
                    icon: Icons.shopping_bag,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Inventory Status Section
          FadeInUp(
            delay: const Duration(milliseconds: 400),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Inventory Status', style: AppTextStyles.h3),
                  const SizedBox(height: 16),
                  _buildStatusIndicator(
                    label: 'Healthy Stock',
                    count: totalProducts - lowStockCount - outOfStockCount,
                    color: AppColors.success,
                    total: totalProducts,
                  ),
                  const SizedBox(height: 12),
                  _buildStatusIndicator(
                    label: 'Low Stock',
                    count: lowStockCount,
                    color: Colors.orange,
                    total: totalProducts,
                  ),
                  const SizedBox(height: 12),
                  _buildStatusIndicator(
                    label: 'Out of Stock',
                    count: outOfStockCount,
                    color: AppColors.error,
                    total: totalProducts,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Top Categories Section
          FadeInUp(
            delay: const Duration(milliseconds: 500),
            child: _buildSection(
              title: 'Stock Distribution',
              child: Column(
                children: [
                  _buildDistributionRow(
                    label: 'Overstocked (>50 units)',
                    count: items.where((i) => i.stockQty > 50).length,
                    total: totalProducts,
                  ),
                  const SizedBox(height: 12),
                  _buildDistributionRow(
                    label: 'Good Stock (10-50 units)',
                    count: items
                        .where((i) => i.stockQty >= 10 && i.stockQty <= 50)
                        .length,
                    total: totalProducts,
                  ),
                  const SizedBox(height: 12),
                  _buildDistributionRow(
                    label: 'Critical (<10 units)',
                    count: items.where((i) => i.stockQty < 10).length,
                    total: totalProducts,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopByStockTab(List<Item> items) {
    final topItems = _getTopProductsByStock(items, 3);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Top 3 Products by Stock', style: AppTextStyles.h2),
          const SizedBox(height: 16),
          ...topItems.asMap().entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: FadeInUp(
                delay: Duration(milliseconds: 100 * (entry.key + 1)),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: entry.key == 0
                              ? Colors.amber.withOpacity(0.15)
                              : entry.key == 1
                              ? Colors.grey.withOpacity(0.15)
                              : Colors.brown.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Center(
                          child: Text(
                            '#${entry.key + 1}',
                            style: AppTextStyles.h3.copyWith(
                              color: entry.key == 0
                                  ? Colors.amber[700]
                                  : entry.key == 1
                                  ? Colors.grey[700]
                                  : Colors.brown[700],
                              fontWeight: FontWeight.bold,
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
                              entry.value.name,
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.success.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${entry.value.stockQty} units in stock',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Price: ZMW ${entry.value.price.toStringAsFixed(2)}',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopByValueTab(List<Item> items) {
    final topItems = _getTopProductsByValue(items, 3);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Top 3 Products by Value', style: AppTextStyles.h2),
          const SizedBox(height: 16),
          ...topItems.asMap().entries.map((entry) {
            double value = entry.value.price * entry.value.stockQty;
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: FadeInUp(
                delay: Duration(milliseconds: 100 * (entry.key + 1)),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: entry.key == 0
                              ? Colors.amber.withOpacity(0.15)
                              : entry.key == 1
                              ? Colors.grey.withOpacity(0.15)
                              : Colors.brown.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Center(
                          child: Text(
                            '#${entry.key + 1}',
                            style: AppTextStyles.h3.copyWith(
                              color: entry.key == 0
                                  ? Colors.amber[700]
                                  : entry.key == 1
                                  ? Colors.grey[700]
                                  : Colors.brown[700],
                              fontWeight: FontWeight.bold,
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
                              entry.value.name,
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Qty: ${entry.value.stockQty} | Price: ZMW ${entry.value.price.toStringAsFixed(2)}',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Total Value: ZMW ${value.toStringAsFixed(2)}',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: AppTextStyles.h2.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.h3),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  List<Item> _getTopProductsByStock(List<Item> items, int limit) {
    final sorted = List<Item>.from(items);
    sorted.sort((a, b) => b.stockQty.compareTo(a.stockQty));
    return sorted.take(limit).toList();
  }

  List<Item> _getTopProductsByValue(List<Item> items, int limit) {
    final sorted = List<Item>.from(items);
    sorted.sort((a, b) {
      double valueA = a.price * a.stockQty;
      double valueB = b.price * b.stockQty;
      return valueB.compareTo(valueA);
    });
    return sorted.take(limit).toList();
  }

  Widget _buildStatusIndicator({
    required String label,
    required int count,
    required Color color,
    required int total,
  }) {
    final percentage = total > 0 ? (count / total * 100) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTextStyles.bodyMedium),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '$count items (${percentage.toStringAsFixed(0)}%)',
                style: AppTextStyles.bodySmall.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percentage / 100,
            minHeight: 6,
            backgroundColor: color.withOpacity(0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildDistributionRow({
    required String label,
    required int count,
    required int total,
  }) {
    final percentage = total > 0 ? (count / total * 100) : 0.0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodyMedium),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            '$count (${percentage.toStringAsFixed(1)}%)',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFinancialCard({
    required String title,
    required double amount,
    required IconData icon,
    required Color color,
    bool isProfit = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ZMW ${amount.toStringAsFixed(2)}',
            style: AppTextStyles.h3.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (isProfit) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  amount >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                  color: amount >= 0 ? AppColors.success : AppColors.error,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Text(
                  amount >= 0 ? 'Positive' : 'Negative',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: amount >= 0 ? AppColors.success : AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProfitMarginCard({
    required String title,
    required double percentage,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.percent, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${percentage.toStringAsFixed(1)}%',
            style: AppTextStyles.h3.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (percentage / 100).clamp(0.0, 1.0),
              minHeight: 4,
              backgroundColor: color.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}
