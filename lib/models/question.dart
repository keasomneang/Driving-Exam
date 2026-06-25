class Question {
  final String id;
  final String question;
  final String answer;
  final Map<String, String> options;
  final bool isPriority;

  Question({
    required this.id,
    required this.question,
    required this.answer,
    required this.options,
    this.isPriority = false,
  });

  factory Question.fromJson(Map<String, dynamic> json, {bool isPriority = false}) {
    final options = <String, String>{};
    // Iterate through possible option keys
    for (var i = 0; i < 10; i++) {
      final key = i.toString();
      if (json.containsKey(key)) {
        options[key] = json[key].toString();
      }
    }
    
    return Question(
      id: json['id']?.toString() ?? '',
      question: json['question']?.toString() ?? '',
      answer: json['answer']?.toString() ?? '',
      options: options,
      isPriority: isPriority,
    );
  }

  static String getOptionPrefix(String key) {
    switch (key) {
      case '0': return 'ក';
      case '1': return 'ខ';
      case '2': return 'គ';
      case '3': return 'ឃ';
      default: return '';
    }
  }
}
