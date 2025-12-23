import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'model/feedback_item.dart';

class FeedbackListPage extends StatefulWidget {
  const FeedbackListPage({super.key});

  @override
  State<FeedbackListPage> createState() => _FeedbackListPageState();
}

class _FeedbackListPageState extends State<FeedbackListPage> {
  List<FeedbackItem> _items = [];

  @override
  void initState() {
    super.initState();
    _loadFeedback();
  }

  Future<void> _loadFeedback() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList('feedback_list') ?? [];
    setState(() {
      _items = data.map((e) => FeedbackItem.fromJson(jsonDecode(e))).toList();
    });
  }

  Future<void> _deleteFeedback(int index) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _items.removeAt(index);
    });
    final updatedData =
    _items.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList('feedback_list', updatedData);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🗑️ Feedback berhasil dihapus'),
        backgroundColor: Colors.redAccent,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Color _iconColor(String jenis) {
    switch (jenis.toLowerCase()) {
      case 'apresiasi':
        return Colors.green;
      case 'keluhan':
        return Colors.red;
      case 'saran':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _iconJenis(String jenis) {
    switch (jenis.toLowerCase()) {
      case 'apresiasi':
        return Icons.thumb_up_alt_rounded;
      case 'keluhan':
        return Icons.warning_amber_rounded;
      case 'saran':
        return Icons.lightbulb_outline_rounded;
      default:
        return Icons.feedback_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Feedback Mahasiswa'),
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
      ),
      body: _items.isEmpty
          ? const Center(
        child: Text(
          'Belum ada feedback yang tersimpan',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _items.length,
        itemBuilder: (context, index) {
          final item = _items[index];
          final color = _iconColor(item.jenis);

          return Dismissible(
            key: Key(item.nim + index.toString()),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              color: Colors.redAccent,
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            onDismissed: (_) => _deleteFeedback(index),
            child: Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              shadowColor: color.withOpacity(0.3),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: color.withOpacity(0.15),
                  child: Icon(_iconJenis(item.jenis), color: color),
                ),
                title: Text(
                  item.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Text(
                  'NIM: ${item.nim}\n'
                      'Fakultas: ${item.fakultas}\n'
                      'Jenis: ${item.jenis} | Nilai: ${item.nilai.toStringAsFixed(0)}',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _deleteFeedback(index),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
