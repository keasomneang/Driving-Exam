import 'package:flutter/material.dart';
import '../models/question.dart';
import '../services/notification_service.dart';

class ResultScreen extends StatefulWidget {
  final int score;
  final int total;
  final bool failedPriority;
  final List<Question> questions;
  final Map<int, String?> userAnswers;

  const ResultScreen({
    super.key,
    required this.score,
    required this.total,
    required this.failedPriority,
    required this.questions,
    required this.userAnswers,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  int _filterIndex = 0; // 0: All, 1: Correct, 2: Incorrect

  @override
  void initState() {
    super.initState();
    // បន្ថែមការពន្យារពេលបន្តិច ដើម្បីធានាថាការជូនដំណឹងបង្ហាញចេញមកបានច្បាស់
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        _showResultNotification();
      }
    });
  }

  void _showResultNotification() {
    final bool passed = !widget.failedPriority && widget.score >= 38;
    NotificationService.showNotification(
      title: passed ? 'អបអរសាទរ! អ្នកបានជាប់' : 'សូមព្យាយាមម្ដងទៀត',
      body: 'អ្នកទទួលបានពិន្ទុ ${widget.score}/${widget.total}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool passed = !widget.failedPriority && widget.score >= 38;
    final Color mainColor = passed ? const Color(0xFF27AE60) : const Color(0xFFC0392B);

    final displayedEntries = widget.questions.asMap().entries.where((entry) {
      final isCorrect = widget.userAnswers[entry.key] == entry.value.answer;
      if (_filterIndex == 1) return isCorrect;
      if (_filterIndex == 2) return !isCorrect;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F9),
      appBar: AppBar(
        title: const Text('លទ្ធផលប្រលង'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _ResultHeader(
              score: widget.score,
              total: widget.total,
              passed: passed,
              failedPriority: widget.failedPriority,
              mainColor: mainColor,
              filterIndex: _filterIndex,
              onFilterChanged: (index) => setState(() => _filterIndex = index),
            ),
            const SizedBox(height: 30),
            _buildListTitle(),
            const SizedBox(height: 15),
            if (displayedEntries.isEmpty)
              const _EmptyState()
            else
              ...displayedEntries.map((entry) => _ResultQuestionTile(
                    index: entry.key,
                    question: entry.value,
                    userAnswer: widget.userAnswers[entry.key],
                  )),
            const SizedBox(height: 30),
            _buildHomeButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildListTitle() {
    final titles = ['សំណួរទាំងអស់', 'សំណួរត្រឹមត្រូវ', 'សំណួរដែលខុស'];
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        titles[_filterIndex],
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
      ),
    );
  }

  Widget _buildHomeButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1A5276),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: const Text('ត្រឡប់ទៅកាន់ទំព័រដើម', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class _ResultHeader extends StatelessWidget {
  final int score;
  final int total;
  final bool passed;
  final bool failedPriority;
  final Color mainColor;
  final int filterIndex;
  final ValueChanged<int> onFilterChanged;

  const _ResultHeader({
    required this.score,
    required this.total,
    required this.passed,
    required this.failedPriority,
    required this.mainColor,
    required this.filterIndex,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    String message = '';
    if (failedPriority) {
      message = 'អ្នកបានធ្លាក់៖ អ្នកបានឆ្លើយសំណួរអាទិភាពខុស។';
    } else if (passed) {
      message = 'អបអរសាទរ! អ្នកបានជាប់ការប្រលងសាកល្បងនេះ។';
    } else {
      message = 'អ្នកបានធ្លាក់៖ អ្នកត្រូវទទួលបានយ៉ាងតិច ៣៨ ពិន្ទុដើម្បីជាប់។';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Icon(passed ? Icons.check_circle_rounded : Icons.cancel_rounded, color: mainColor, size: 70),
          const SizedBox(height: 15),
          Text(passed ? 'ជាប់ / PASSED' : 'ធ្លាក់ / FAILED',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: mainColor)),
          Text('$score / $total',
              style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
          const SizedBox(height: 10),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, color: Color(0xFF566573))),
          const SizedBox(height: 25),
          Row(
            children: [
              _StatBox(label: 'ទាំងអស់', value: '$total', color: Colors.blueGrey, isSelected: filterIndex == 0, onTap: () => onFilterChanged(0)),
              const SizedBox(width: 10),
              _StatBox(label: 'ត្រឹមត្រូវ', value: '$score', color: Colors.green, isSelected: filterIndex == 1, onTap: () => onFilterChanged(1)),
              const SizedBox(width: 10),
              _StatBox(label: 'ខុស', value: '${total - score}', color: Colors.red, isSelected: filterIndex == 2, onTap: () => onFilterChanged(2)),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatBox({required this.label, required this.value, required this.color, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.1) : Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: isSelected ? color : Colors.grey[200]!, width: 2),
          ),
          child: Column(
            children: [
              Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
              Text(label, style: TextStyle(fontSize: 12, color: color.withOpacity(0.8), fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultQuestionTile extends StatelessWidget {
  final int index;
  final Question question;
  final String? userAnswer;

  const _ResultQuestionTile({required this.index, required this.question, this.userAnswer});

  @override
  Widget build(BuildContext context) {
    final isCorrect = userAnswer == question.answer;
    final isImage = question.question.endsWith('.png');

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: CircleAvatar(
            backgroundColor: isCorrect ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
            child: Icon(isCorrect ? Icons.check_rounded : Icons.close_rounded, color: isCorrect ? Colors.green : Colors.red),
          ),
          title: Text(
            isImage ? 'សំណួរទី ${index + 1} (រូបភាព)' : 'សំណួរទី ${index + 1}: ${question.question}',
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(),
                  if (isImage) ...[
                    Center(child: Image.asset('lib/Data/driving_rules_data/sign/${question.question}', height: 120)),
                    const SizedBox(height: 10),
                  ] else
                    Text(question.question, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  ...question.options.entries.map((entry) => _buildOption(entry.key, entry.value)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(String key, String value) {
    final isCorrectOption = key == question.answer;
    final isUserSelected = key == userAnswer;
    final Color color = isCorrectOption ? Colors.green : (isUserSelected ? Colors.red : Colors.black87);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCorrectOption ? Colors.green[50] : (isUserSelected ? Colors.red[50] : const Color(0xFFF8F9FA)),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isCorrectOption ? Colors.green : (isUserSelected ? Colors.red : Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          Expanded(child: Text(value, style: TextStyle(color: color, fontWeight: (isCorrectOption || isUserSelected) ? FontWeight.bold : FontWeight.normal))),
          if (isCorrectOption) const Icon(Icons.check_circle, color: Colors.green, size: 20),
          if (isUserSelected && !isCorrectOption) const Icon(Icons.cancel, color: Colors.red, size: 20),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 50, color: Colors.grey[300]),
          const SizedBox(height: 10),
          Text('មិនមានសំណួរក្នុងបញ្ជីនេះទេ', style: TextStyle(color: Colors.grey[500])),
        ],
      ),
    );
  }
}
