import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/decision_service.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = Provider.of<DecisionService>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFBB9EF3),
      appBar: AppBar(
        title: const Text('DECISION HISTORY'),
      ),
      body: service.history.isEmpty
          ? const Center(
        child: Text(
          'No decisions recorded yet.',
          style: TextStyle(color: Color(0xFFBB9EF3)),
        ),
      )
          : ListView.builder(
        itemCount: service.history.length,
        itemBuilder: (context, index) {
          final item = service.history[index];

          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text(item.prompt),
            ),
          );
        },
      ),
    );
  }
}