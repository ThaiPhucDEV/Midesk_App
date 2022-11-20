import 'dart:convert';

class QuickChat{
  final int? current_page;
  final List<DataQuick>? data;

  QuickChat({this.current_page, this.data});

  factory QuickChat.fromRawJson(Map<dynamic, dynamic> jsonData) {
    return QuickChat(
        current_page: jsonData['current_page'],
        data: (jsonData['data'] as List<dynamic>)
            .map((e) => DataQuick.fromRawJson(e))
            .toList());
  }

  Map<String, dynamic> toJson() {
    return {  
      "current_page": current_page,
      "data": data,
    };
  }

}

class DataQuick{
  final int? id;
  final String? content;
  final String? key_word;

  DataQuick({
    this.id, this.content, this.key_word
  });

  factory DataQuick.fromRawJson(Map<dynamic, dynamic> jsonData) {
    return DataQuick(
        id: jsonData['current_page'],
        content: (jsonData['data'] ?? ""), 
        key_word: (jsonData['key_word']) ?? "");
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "content": content,
      "key_word": key_word
    };
  }

}