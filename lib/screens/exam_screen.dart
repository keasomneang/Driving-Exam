import 'dart:async';
import 'package:flutter/material.dart';
import '../models/question.dart';
import '../services/data_service.dart';
import 'result_screen.dart';

class ExamScreen extends StatefulWidget {
  const ExamScreen({super.key});

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  List<Question> _examQuestions = [];
  final Map<int, String?> _answers = {};
  int _currentIndex = 0;
  bool _isLoading = true;
  Timer? _timer;
  int _secondsRemaining = 45 * 60; // 45 minutes

  @override
  void initState() {
    super.initState();
    _prepareExam();
    _startTimer();
  }

  Future<void> _prepareExam() async {
    final allData = await DataService.loadAllQuestions();
    
    List<Question> pickRandom(List<Question>? list, int count) {
      if (list == null || list.isEmpty) return [];
      final shuffled = List<Question>.from(list)..shuffle();
      return shuffled.take(count).toList();
    }

    // Logic from requirement: 15 General, 10 Sign, 5 Priority, 5 General, 5 Technical, 5 Emergency
    final List<Question> allGeneral = pickRandom(allData['general'], 20);
    final List<Question> gen15 = allGeneral.sublist(0, 15);
    final List<Question> gen5 = allGeneral.sublist(15, 20);
    
    final List<Question> sign10 = pickRandom(allData['sign'], 10);
    final List<Question> priority5 = pickRandom(allData['priority'], 5);
    final List<Question> technical5 = pickRandom(allData['technique'], 5);
    final List<Question> emergency5 = pickRandom(allData['emergency'], 5);

    if (mounted) {
      setState(() {
        _examQuestions = [
          ...gen15,
          ...sign10,
          ...priority5,
          ...gen5,
          ...technical5,
          ...emergency5,
        ];
        _isLoading = false;
      });
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        if (mounted) {
          setState(() {
            _secondsRemaining--;
          });
        }
      } else {
        timer.cancel();
        _finishExam();
      }
    });
  }

  void _finishExam({bool failedPriority = false}) {
    _timer?.cancel();
    int score = 0;
    bool hasPriorityFailure = failedPriority;

    for (int i = 0; i < _examQuestions.length; i++) {
      final q = _examQuestions[i];
      final userAnswer = _answers[i];
      
      if (userAnswer == q.answer) {
        score++;
      } else if (q.isPriority && userAnswer != null) {
        // This is for the final tally if they finished normally but missed a priority
        hasPriorityFailure = true;
      }
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ResultScreen(
          score: score,
          total: _examQuestions.length,
          failedPriority: hasPriorityFailure,
          questions: _examQuestions,
          userAnswers: _answers,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(int seconds) {
    int mins = seconds ~/ 60;
    int secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final currentQuestion = _examQuestions[_currentIndex];
    final isImageQuestion = currentQuestion.question.endsWith('.png');

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: const Text('ការប្រលងសាកល្បង'),
      ),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _buildQuestionCard(currentQuestion, isImageQuestion),
            ),
          ),
          _buildBottomActions(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'សំណួរទី ${_currentIndex + 1} / ${_examQuestions.length}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A5276)),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: 150,
                child: LinearProgressIndicator(
                  value: (_currentIndex + 1) / _examQuestions.length,
                  borderRadius: BorderRadius.circular(10),
                  backgroundColor: Colors.grey[200],
                ),
              ),
            ],
          ),
          _buildTimerBadge(),
        ],
      ),
    );
  }

  Widget _buildTimerBadge() {
    final isLowTime = _secondsRemaining < 300;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isLowTime ? Colors.red[50] : const Color(0xFF1A5276).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.timer_outlined, size: 18, color: isLowTime ? Colors.red : const Color(0xFF1A5276)),
          const SizedBox(width: 6),
          Text(
            _formatTime(_secondsRemaining),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isLowTime ? Colors.red : const Color(0xFF1A5276),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(Question question, bool isImage) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isImage) ...[
            Center(
              child: Image.asset(
                'lib/Data/driving_rules_data/sign/${question.question}',
                height: 180,
                errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, size: 80),
              ),
            ),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                'តើរូបភាពខាងលើនេះមានន័យដូចម្តេច?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
          ] else
            Text(
              question.question,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, height: 1.5),
            ),
          const SizedBox(height: 30),
          ...question.options.entries.map((entry) => _buildOptionTile(entry.key, entry.value)),
        ],
      ),
    );
  }

  Widget _buildOptionTile(String key, String value) {
    final isSelected = _answers[_currentIndex] == key;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => setState(() => _answers[_currentIndex] = key),
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF1A5276).withOpacity(0.05) : const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isSelected ? const Color(0xFF1A5276) : Colors.grey[200]!,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: isSelected ? const Color(0xFF1A5276) : Colors.white,
                child: Text(
                  Question.getOptionPrefix(key),
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[700],
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? const Color(0xFF1A5276) : Colors.black87,
                  ),
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle, color: Color(0xFF1A5276)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 15, 20, MediaQuery.of(context).padding.bottom + 15),
      color: Colors.white,
      child: Row(
        children: [
          if (_currentIndex > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _currentIndex--),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded),
              ),
            ),
          if (_currentIndex > 0) const SizedBox(width: 15),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: _onNextPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A5276),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                _currentIndex == _examQuestions.length - 1 ? 'បញ្ចប់ការប្រលង' : 'សំណួរបន្ទាប់',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onNextPressed() {
    final userAnswer = _answers[_currentIndex];
    if (userAnswer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('សូមជ្រើសរើសចម្លើយមួយជាមុនសិន!')),
      );
      return;
    }

    final currentQuestion = _examQuestions[_currentIndex];
    
    // Check for Priority Question requirement: Fail immediately if wrong
    if (currentQuestion.isPriority && userAnswer != currentQuestion.answer) {
      _showPriorityFailDialog();
      return;
    }

    if (_currentIndex < _examQuestions.length - 1) {
      setState(() => _currentIndex++);
    } else {
      _showFinishDialog();
    }
  }

  void _showPriorityFailDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('អ្នកបានធ្លាក់'),
        content: const Text('អ្នកបានឆ្លើយសំណួរអាទិភាពខុស។ ការប្រលងនឹងត្រូវបញ្ចប់ភ្លាមៗ។'),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _finishExam(failedPriority: true);
            },
            child: const Text('មើលលទ្ធផល'),
          ),
        ],
      ),
    );
  }

  void _showFinishDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('បញ្ចប់ការប្រលង'),
        content: const Text('តើអ្នកពិតជាចង់បញ្ចប់ការប្រលងសាកល្បងនេះមែនទេ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('បន្តទៀត')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _finishExam();
            },
            child: const Text('បញ្ចប់'),
          ),
        ],
      ),
    );
  }
}
