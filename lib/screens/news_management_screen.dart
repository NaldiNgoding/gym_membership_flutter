import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'add_news_screen.dart';
import 'news_detail_screen.dart';

class NewsManagementScreen extends StatefulWidget {
  @override
  State<NewsManagementScreen> createState() => _NewsManagementScreenState();
}

class _NewsManagementScreenState extends State<NewsManagementScreen> {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  List<Map<String, dynamic>> newsList = [];

  @override
  void initState() {
    super.initState();
    _loadNews();
  }

  void _loadNews() async {
    final snapshot = await _db.child('news').get();
    if (!snapshot.exists) return;

    final data = Map<String, dynamic>.from(snapshot.value as Map);
    setState(() {
      newsList = data.entries.map((e) {
        return {
          'title': e.value['title'],
          'subtitle': e.value['subtitle'],
          'content': e.value['content'],
        };
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF131312),
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: const Text('Berita Gym', style: TextStyle(fontWeight: FontWeight.bold),),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.black),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddNewsScreen()),
              );
              _loadNews();
            },
          )
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: newsList.length,
        separatorBuilder: (_, __) => const SizedBox(height: 15),
        itemBuilder: (_, index) {
          final news = newsList[index];

          return Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.grey[800]?.withOpacity(0.85),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(news['title'],
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(news['subtitle'],
                    style:
                        TextStyle(color: Colors.grey[400], fontSize: 14)),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NewsDetailScreen(
                            title: news['title'],
                            subtitle: news['subtitle'],
                            content: news['content'],
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      'Lihat Selengkapnya >>>',
                      style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
