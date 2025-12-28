import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/economic_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool loading = true;
  List<EconomicModel> list = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    list = await ApiService.fetchEconomicData();
    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Iqtisodiy ko‘rsatkichlar")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : list.isEmpty
          ? const Center(child: Text("Ma’lumot topilmadi"))
          : ListView.builder(
        itemCount: list.length,
        itemBuilder: (context, index) {
          return Card(
            child: ListTile(
              title: Text(list[index].region),
              trailing: Text(list[index].value),
            ),
          );
        },
      ),
    );
  }
}
