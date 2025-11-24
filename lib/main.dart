import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
// 確保您的 chapter_model.dart 位於 lib/models/
import 'models/chapter_model.dart';

void main() {
  runApp(const AutobiographyApp());
}

// --- App 主體 ---
class AutobiographyApp extends StatelessWidget {
  const AutobiographyApp({super.key});

  // 這是 lib/main.dart 中，從第 20 行左右開始的 build 方法
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '我的互動式自傳',
      debugShowCheckedModeBanner: false,
      // 從預設的亮色主題開始
      theme: ThemeData.light().copyWith(
        primaryColor: Colors.blue,
        appBarTheme: const AppBarTheme(backgroundColor: Colors.blueAccent),
        // ⭐ 將 CardTheme 替換為 CardThemeData 類別 ⭐
        cardTheme: const CardThemeData( // <--- 關鍵修正：將 CardTheme 換成 CardThemeData
          elevation: 4.0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(10.0)),
          ),
          margin: EdgeInsets.all(8.0),
        ),
        cardColor: Colors.white,
      ),
      home: const HomeScreen(),
    );
  }
}

// --- 資料服務：負責讀取 JSON ---
class DataService {
  Future<List<ChapterModel>> loadAutobiographyData() async {
    try {
      // 讀取 data/resume_data.json 檔案 (確保 pubspec.yaml 已配置 assets)
      final String jsonString = await rootBundle.loadString('data/resume_data.json');

      final List<dynamic> jsonList = json.decode(jsonString);

      return jsonList.map((json) => ChapterModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      debugPrint('Error loading data: $e');
      // 如果發生錯誤，拋出一個更明確的錯誤，方便除錯
      throw Exception('無法載入自傳資料。請檢查 data/resume_data.json 和 pubspec.yaml 配置。');
    }
  }
}

// --- 首頁 (Home Screen) ---
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DataService dataService = DataService();

    return Scaffold(
      appBar: AppBar(title: const Text('我的互動式自傳')),
      body: FutureBuilder<List<ChapterModel>>(
        future: dataService.loadAutobiographyData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            // 顯示載入錯誤訊息
            return Center(child: Text('載入錯誤: ${snapshot.error}', textAlign: TextAlign.center));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('無自傳資料。'));
          } else {
            final List<ChapterModel> chapters = snapshot.data!;
            return ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: chapters.length,
              itemBuilder: (context, index) {
                final ChapterModel chapter = chapters[index];
                return ChapterCard(chapter: chapter);
              },
            );
          }
        },
      ),
    );
  }
}

// --- 章節卡片 (Chapter Card) ---
class ChapterCard extends StatelessWidget {
  final ChapterModel chapter;
  const ChapterCard({super.key, required this.chapter});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: ListTile(
        leading: Icon(chapter.icon, size: 30, color: Theme.of(context).primaryColor),
        title: Text(chapter.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          // 導航到詳細的章節內容頁
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChapterScreen(chapter: chapter),
            ),
          );
        },
      ),
    );
  }
}

// --- 章節詳細內容頁面 (Chapter Screen) ---
class ChapterScreen extends StatelessWidget {
  final ChapterModel chapter;
  const ChapterScreen({super.key, required this.chapter});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(chapter.title),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: chapter.content.length,
        itemBuilder: (context, index) {
          final ContentItem item = chapter.content[index];
          return ContentCard(item: item);
        },
      ),
    );
  }
}

// --- 內容細節卡片 (Content Card) ---
class ContentCard extends StatelessWidget {
  final ContentItem item;
  const ContentCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.heading,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(item.description),
            if (item.imageUrl.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                height: 150,
                color: Colors.grey[300],
                alignment: Alignment.center,
                child: const Text('圖片展示區', style: TextStyle(color: Colors.white)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}