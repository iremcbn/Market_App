import 'package:flutter/material.dart';
import '../models/sale.dart';
import '../services/firestore_service.dart';

enum ReportPeriod { today, thisWeek, thisMonth, thisYear }

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  ReportPeriod _selectedPeriod = ReportPeriod.thisMonth; 
  DateTime _calculateStartDate(ReportPeriod period) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    switch (period) {
      case ReportPeriod.today:
        return today; 
      case ReportPeriod.thisWeek:
        return today.subtract(Duration(days: now.weekday - 1));
      case ReportPeriod.thisMonth:
        return DateTime(now.year, now.month, 1); 
      case ReportPeriod.thisYear:
        return DateTime(now.year, 1, 1); 
    }
  }

  DateTime _calculateEndDate(ReportPeriod period) {
    final now = DateTime.now();
    
    switch (period) {
      case ReportPeriod.today:
        return DateTime(now.year, now.month, now.day, 23, 59, 59);
      case ReportPeriod.thisWeek:
        final startOfWeek = _calculateStartDate(ReportPeriod.thisWeek);
        return startOfWeek.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
      case ReportPeriod.thisMonth:
        final nextMonth = DateTime(now.year, now.month + 1, 1);
        final lastDay = nextMonth.subtract(const Duration(seconds: 1));
        return DateTime(lastDay.year, lastDay.month, lastDay.day, 23, 59, 59);
      case ReportPeriod.thisYear:
        return DateTime(now.year, 12, 31, 23, 59, 59);
    }
  }

  Stream<List<Sale>> _getSalesStream() {
    final startDate = _calculateStartDate(_selectedPeriod);
    final endDate = _calculateEndDate(_selectedPeriod);
    
    return _firestoreService.getSalesByDateRange(
      startDate: startDate,
      endDate: endDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ciro & Kâr Raporu'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: DropdownButton<ReportPeriod>(
              value: _selectedPeriod,
              dropdownColor: Colors.white,
              icon: const Icon(Icons.calendar_today, color: Colors.white),
              underline: const SizedBox(),
              onChanged: (ReportPeriod? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedPeriod = newValue;
                  });
                }
              },
              items: ReportPeriod.values.map((ReportPeriod period) {
                return DropdownMenuItem<ReportPeriod>(
                  value: period,
                  child: Text(_periodName(period)),
                );
              }).toList(),
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<Sale>>(
        stream: _getSalesStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Rapor verisi yüklenirken hata oluştu: ${snapshot.error}'));
          }
          
          final sales = snapshot.data ?? [];
          
          final totalRevenue = sales.fold(0.0, (sum, sale) => sum + sale.totalRevenue);
          final totalProfit = sales.fold(0.0, (sum, sale) => sum + sale.profit);
          final totalQuantity = sales.fold(0, (sum, sale) => sum + sale.quantity);
          
          return Column(
            children: [
              _ReportSummaryCards(
                period: _periodName(_selectedPeriod),
                totalRevenue: totalRevenue,
                totalProfit: totalProfit,
                totalQuantity: totalQuantity,
              ),
              
              const Divider(),
              
              Expanded(
                child: sales.isEmpty
                    ? Center(child: Text('${_periodName(_selectedPeriod)} için satış kaydı bulunamadı.'))
                    : ListView.builder(
                        itemCount: sales.length,
                        itemBuilder: (context, index) {
                          final sale = sales[index];
                          return _SaleListItem(sale: sale);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
  
  String _periodName(ReportPeriod period) {
    switch (period) {
      case ReportPeriod.today:
        return 'Bugün';
      case ReportPeriod.thisWeek:
        return 'Bu Hafta';
      case ReportPeriod.thisMonth:
        return 'Bu Ay';
      case ReportPeriod.thisYear:
        return 'Bu Yıl';
    }
  }
}

class _ReportSummaryCards extends StatelessWidget {
  final String period;
  final double totalRevenue;
  final double totalProfit;
  final int totalQuantity;

  const _ReportSummaryCards({
    required this.period,
    required this.totalRevenue,
    required this.totalProfit,
    required this.totalQuantity,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$period Raporu', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _MetricCard(
                title: 'Toplam Ciro',
                value: '${totalRevenue.toStringAsFixed(2)} TL',
                color: Colors.indigo,
              ),
              _MetricCard(
                title: 'Toplam Kâr',
                value: '${totalProfit.toStringAsFixed(2)} TL',
                color: Colors.green,
              ),
              _MetricCard(
                title: 'Satış Adedi',
                value: '$totalQuantity adet',
                color: Colors.orange,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _MetricCard({required this.title, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.withOpacity(0.1),
      child: Container(
        padding: const EdgeInsets.all(12),
        width: MediaQuery.of(context).size.width / 3.5,
        child: Column(
          children: [
            Text(title, style: TextStyle(color: color, fontSize: 12)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

class _SaleListItem extends StatelessWidget {
  final Sale sale;

  const _SaleListItem({required this.sale});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text('${sale.productName} (${sale.quantity} adet)'),
      subtitle: Text('Ciro: ${sale.totalRevenue.toStringAsFixed(2)} TL | Kâr: ${sale.profit.toStringAsFixed(2)} TL'),
      trailing: Text(
        '${sale.saleDate.day}.${sale.saleDate.month}.${sale.saleDate.year}',
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),
    );
  }
}