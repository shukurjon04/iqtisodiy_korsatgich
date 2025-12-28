import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hududlar Iqtisodiy Ko\'rsatkichlari',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const EconomicIndicatorsPage(),
    );
  }
}

class EconomicIndicatorsPage extends StatefulWidget {
  const EconomicIndicatorsPage({Key? key}) : super(key: key);

  @override
  State<EconomicIndicatorsPage> createState() => _EconomicIndicatorsPageState();
}

class _EconomicIndicatorsPageState extends State<EconomicIndicatorsPage> {
  List<Map<String, dynamic>> data = [];
  List<Map<String, dynamic>> filteredData = [];
  bool isLoading = true;
  String? errorMessage;
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadData();
    searchController.addListener(_filterData);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    try {
      // JSON faylni assets papkasidan o'qish
      final String response = await rootBundle.loadString('assets/data.json');
      final List<dynamic> jsonData = json.decode(response);

      setState(() {
        data = jsonData.cast<Map<String, dynamic>>();
        filteredData = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Xatolik yuz berdi: $e';
        isLoading = false;
      });
    }
  }

  void _filterData() {
    final query = searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        filteredData = data;
      } else {
        filteredData = data.where((item) {
          final region = item['Hududlar']?.toString().toLowerCase() ?? '';
          return region.contains(query);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hududlar Iqtisodiy Ko\'rsatkichlari'),
        elevation: 2,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 60, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    isLoading = true;
                    errorMessage = null;
                  });
                  loadData();
                },
                child: const Text('Qayta urinish'),
              ),
            ],
          ),
        ),
      )
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Hudud nomi bo\'yicha qidirish...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    searchController.clear();
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Jami: ${filteredData.length} ta yozuv',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filteredData.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 60, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Ma\'lumot topilmadi',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: filteredData.length,
              itemBuilder: (context, index) {
                return RegionCard(regionData: filteredData[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class RegionCard extends StatelessWidget {
  final Map<String, dynamic> regionData;

  const RegionCard({Key? key, required this.regionData}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          child: Icon(Icons.location_city, color: Colors.blue.shade700),
        ),
        title: Text(
          regionData['Hududlar'] ?? 'Noma\'lum',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Row(
            children: [
              Icon(Icons.straighten, size: 14, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(
                '${regionData['Olchovbirligi'] ?? 'Noma\'lum'}',
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
            ],
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildYearSection(
                  '2024-yil',
                  [
                    {'label': 'Yanvar-Sentyabr', 'value': regionData['2024yanvarsentabr']},
                    {'label': 'Yanvar-Oktyabr', 'value': regionData['2024yanvaroktabr']},
                    {'label': 'Yanvar-Noyabr', 'value': regionData['2024yanvarnoyabr']},
                    {'label': 'Yanvar-Dekabr', 'value': regionData['2024yanvardekabr']},
                  ],
                  Colors.blue,
                ),
                const SizedBox(height: 20),
                _buildYearSection(
                  '2025-yil',
                  [
                    {'label': 'Yanvar', 'value': regionData['2025yanvar']},
                    {'label': 'Yanvar-Fevral', 'value': regionData['2025yanvarfevral']},
                    {'label': 'Yanvar-Mart', 'value': regionData['2025yanvarMart']},
                    {'label': 'Yanvar-Aprel', 'value': regionData['2025yanvaraprel']},
                    {'label': 'Yanvar-May', 'value': regionData['2025yanvarmay']},
                    {'label': 'Yanvar-Iyun', 'value': regionData['2025yanvariyun']},
                    {'label': 'Yanvar-Iyul', 'value': regionData['2025yanvariyul']},
                  ],
                  Colors.green,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildYearSection(String title, List<Map<String, dynamic>> items, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.calendar_today, size: 18, color: color),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...items.map((item) => _buildDataRow(
          item['label'] as String,
          item['value'],
          color,
        )),
      ],
    );
  }

  Widget _buildDataRow(String period, dynamic value, Color accentColor) {
    final numValue = int.tryParse(value?.toString() ?? '0') ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              period,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accentColor.withOpacity(0.1), accentColor.withOpacity(0.2)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: accentColor.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bar_chart, size: 14, color: accentColor),
                const SizedBox(width: 6),
                Text(
                  _formatNumber(numValue),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: accentColor.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}k';
    }
    return number.toString();
  }
}