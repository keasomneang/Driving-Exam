import 'package:flutter/material.dart';
import '../models/question.dart';
import '../services/data_service.dart';

class StudyScreen extends StatefulWidget {
  final String title;
  final String jsonFile;

  const StudyScreen({super.key, required this.title, required this.jsonFile});

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  List<Question> _questions = [];
  List<Question> _filteredQuestions = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchController.addListener(_filterQuestions);
  }

  Future<void> _loadData() async {
    final questions = await DataService.loadQuestions(widget.jsonFile);
    if (mounted) {
      setState(() {
        _questions = questions;
        _filteredQuestions = questions;
        _isLoading = false;
      });
    }
  }

  void _filterQuestions() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredQuestions = _questions.where((q) {
        return q.question.toLowerCase().contains(query) ||
            q.options.values.any((opt) => opt.toLowerCase().contains(query));
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F9),
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredQuestions.isEmpty
                    ? const Center(child: Text('មិនមានសំណួរដែលអ្នកស្វែងរកទេ'))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                        itemCount: _filteredQuestions.length,
                        itemBuilder: (context, index) => _StudyQuestionCard(
                          question: _filteredQuestions[index],
                          index: index,
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'ស្វែងរកសំណួរ ឬចម្លើយ...',
          prefixIcon: const Icon(Icons.search, color: Color(0xFF1A5276)),
          filled: true,
          fillColor: const Color(0xFFF1F3F5),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 20),
        ),
      ),
    );
  }
}

class _StudyQuestionCard extends StatelessWidget {
  final Question question;
  final int index;

  const _StudyQuestionCard({required this.question, required this.index});

  @override
  Widget build(BuildContext context) {
    final isImageQuestion = question.question.endsWith('.png');

    return Container(
      margin: const EdgeInsets.only(bottom: 25),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBadge(),
          const SizedBox(height: 16),
          if (isImageQuestion) ...[
            Center(
              child: Image.asset(
                'lib/Data/driving_rules_data/sign/${question.question}',
                height: 150,
                errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, size: 80),
              ),
            ),
            const SizedBox(height: 16),
            const Center(
              child: Text(
                'តើរូបភាពនេះមានន័យដូចម្តេច?',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
              ),
            ),
          ] else
            Text(
              question.question,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50), height: 1.5),
            ),
          const SizedBox(height: 24),
          ...question.options.entries.map((entry) => _buildOption(entry.key, entry.value, entry.key == question.answer)),
        ],
      ),
    );
  }

  Widget _buildBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1A5276).withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        'សំណួរទី ${index + 1}',
        style: const TextStyle(color: Color(0xFF1A5276), fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

  Widget _buildOption(String key, String value, bool isCorrect) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCorrect ? const Color(0xFF27AE60).withOpacity(0.08) : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCorrect ? const Color(0xFF27AE60).withOpacity(0.5) : Colors.grey[200]!,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: isCorrect ? const Color(0xFF27AE60) : Colors.white,
            child: Text(
              Question.getOptionPrefix(key),
              style: TextStyle(
                color: isCorrect ? Colors.white : Colors.grey[600],
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: isCorrect ? const Color(0xFF1B5E20) : const Color(0xFF454D55),
                fontWeight: isCorrect ? FontWeight.bold : FontWeight.w500,
                fontSize: 15,
              ),
            ),
          ),
          if (isCorrect) const Icon(Icons.check_circle_rounded, color: Color(0xFF27AE60), size: 24),
        ],
      ),
    );
  }
}
