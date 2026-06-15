import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/question.dart';

class DataService {
  static Future<List<Question>> loadQuestions(String fileName) async {
    try {
      final String response = await rootBundle.loadString('lib/Data/driving_rules_data/$fileName');
      final List<dynamic> data = json.decode(response);
      return data.map((json) => Question.fromJson(json)).toList();
    } catch (e) {
      print('Error loading $fileName: $e');
      return [];
    }
  }

  static Future<Map<String, List<Question>>> loadAllQuestions() async {
    final keys = ['general', 'emergency', 'technique', 'sign', 'priority'];
    final files = ['general.json', 'emergency.json', 'technique.json', 'sign.json', 'priority.json'];
    
    final results = await Future.wait(files.map((file) => loadQuestions(file)));
    
    return Map.fromIterables(keys, results);
  }
}
