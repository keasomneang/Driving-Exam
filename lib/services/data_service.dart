import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/question.dart';

class DataService {
  static Future<List<Question>> loadQuestions(String fileName, {bool isPriority = false}) async {
    try {
      final String response = await rootBundle.loadString('lib/Data/driving_rules_data/$fileName');
      final List<dynamic> data = json.decode(response);
      return data.map((json) => Question.fromJson(json, isPriority: isPriority)).toList();
    } catch (e) {
      print('Error loading $fileName: $e');
      return [];
    }
  }

  static Future<Map<String, List<Question>>> loadAllQuestions() async {
    final keys = ['general', 'emergency', 'technique', 'sign', 'priority'];
    
    final results = await Future.wait([
      loadQuestions('general.json'),
      loadQuestions('emergency.json'),
      loadQuestions('technique.json'),
      loadQuestions('sign.json'),
      loadQuestions('priority.json', isPriority: true),
    ]);
    
    return Map.fromIterables(keys, results);
  }
}
