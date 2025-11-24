import 'package:flutter/material.dart';

// --- 內容結構 (Content Item) ---
class ContentItem {
  final String heading;
  final String description;
  final String imageUrl;

  ContentItem({
    required this.heading,
    required this.description,
    this.imageUrl = '',
  });

  factory ContentItem.fromJson(Map<String, dynamic> json) {
    return ContentItem(
      heading: json['heading'] as String,
      description: json['description'] as String,
      imageUrl: json['imageUrl'] as String? ?? '',
    );
  }
}

// --- 章節模型 (Chapter Model) ---
class ChapterModel {
  final String title;
  final IconData icon; // 使用 IconData 儲存圖標
  final List<ContentItem> content;

  ChapterModel({
    required this.title,
    required this.icon,
    required this.content,
  });

  factory ChapterModel.fromJson(Map<String, dynamic> json) {
    // 處理字串轉 IconData
    IconData iconData;
    switch (json['icon'] as String) {
      case 'school':
        iconData = Icons.school;
        break;
      case 'code':
        iconData = Icons.code;
        break;
      case 'person':
        iconData = Icons.person;
        break;
      default:
        iconData = Icons.info;
    }

    // 將 JSON 陣列轉換為 ContentItem 物件清單
    final List<dynamic> contentList = json['content'] as List<dynamic>;
    final List<ContentItem> contentItems = contentList
        .map((item) => ContentItem.fromJson(item as Map<String, dynamic>))
        .toList();

    return ChapterModel(
      title: json['title'] as String,
      icon: iconData,
      content: contentItems,
    );
  }
}