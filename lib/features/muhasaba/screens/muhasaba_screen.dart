import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/content/content_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../../core/responsive/responsive.dart';
import '../data/muhasaba_data.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';

class MuhasabaScreen extends ConsumerStatefulWidget {
  const MuhasabaScreen({super.key});

  @override
  ConsumerState<MuhasabaScreen> createState() => _MuhasabaScreenState();
}

class _MuhasabaScreenState extends ConsumerState<MuhasabaScreen> {
  String _selectedCategory = 'الكل';
  Map<String, String> _answers = {};
  String _todayKey = '';
  int _goodDeeds = 0;
  int _badDeeds = 0;
  int _totalDays = 0;

  // متحكمات النصوص للحقول الإضافية
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _gratitudeController = TextEditingController();
  final TextEditingController _goalController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _todayKey = DateTime.now().toIso8601String().split('T')[0];
    _loadTodayData();
    _loadStats();
  }

  @override
  void dispose() {
    _notesController.dispose();
    _gratitudeController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  Future<void> _loadTodayData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString('muhasaba_$_todayKey');

    if (savedData != null) {
      setState(() {
        _answers = Map<String, String>.from(jsonDecode(savedData));
        _calculateStats();
      });
    }

    // تحميل النصوص المحفوظة
    _notesController.text = prefs.getString('muhasaba_notes_$_todayKey') ?? '';
    _gratitudeController.text =
        prefs.getString('muhasaba_gratitude_$_todayKey') ?? '';
    _goalController.text = prefs.getString('muhasaba_goal_$_todayKey') ?? '';
  }

  Future<void> _loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _totalDays = prefs.getInt('muhasaba_total_days') ?? 0;
    });
  }

  Future<void> _saveAnswer(String questionId, String answer) async {
    setState(() {
      _answers[questionId] = answer;
      _calculateStats();
    });
    await _saveAllData();
  }

  Future<void> _saveAllData() async {
    setState(() => _isSaving = true);
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('muhasaba_$_todayKey', jsonEncode(_answers));
    await prefs.setString('muhasaba_notes_$_todayKey', _notesController.text);
    await prefs.setString(
        'muhasaba_gratitude_$_todayKey', _gratitudeController.text);
    await prefs.setString('muhasaba_goal_$_todayKey', _goalController.text);

    // تحديث عدد الأيام المكتملة
    if (_answers.length == _questions(ref.read(contentProvider)).length) {
      final totalDays = (prefs.getInt('muhasaba_total_days') ?? 0) + 1;
      await prefs.setInt('muhasaba_total_days', totalDays);
      setState(() => _totalDays = totalDays);
    }

    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم حفظ محاسبة اليوم بنجاح', style: AppText.amiri()),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _calculateStats() {
    int good = 0;
    int bad = 0;
    _answers.forEach((key, value) {
      if (value == 'good') good++;
      if (value == 'bad') bad++;
    });
    setState(() {
      _goodDeeds = good;
      _badDeeds = bad;
    });
  }

  List<MuhasabaQuestion> _questions(ContentState content) {
    final maps = content.loaded ? content.muhasaba : muhasabaDefaultMaps();
    final list = <MuhasabaQuestion>[];
    for (var i = 0; i < maps.length; i++) {
      final m = maps[i];
      final question = (m['question'] ?? '').trim();
      if (question.isEmpty) continue;
      list.add(MuhasabaQuestion(
        id: (m['id'] ?? '').isEmpty ? 'q$i' : m['id']!,
        category: (m['category'] ?? '').trim().isEmpty
            ? 'عام'
            : m['category']!.trim(),
        question: question,
        icon: m['icon'] ?? '',
        color: (m['color'] ?? '').trim().isEmpty
            ? '0xFF4CAF50'
            : m['color']!,
      ));
    }
    return list;
  }

  List<String> _categoriesFor(List<MuhasabaQuestion> all) {
    final categories = <String>['الكل'];
    for (final q in all) {
      if (!categories.contains(q.category)) categories.add(q.category);
    }
    return categories;
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentProvider);
    final allQuestions = _questions(content);
    final categories = _categoriesFor(allQuestions);
    final selectedCategory =
        categories.contains(_selectedCategory) ? _selectedCategory : 'الكل';
    final questions = selectedCategory == 'الكل'
        ? allQuestions
        : allQuestions.where((q) => q.category == selectedCategory).toList();

    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        backgroundColor: AppColors.appBar,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        title: ResponsiveAppBarTitle(
          icon: Icons.account_balance,
          iconColor: AppColors.accent,
          title: 'محاسبة النفس',
          fontSize: 23,
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: Responsive.pageInsets(context, bottom: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildStatsCard(),

                Container(
                  width: double.infinity,
                  color: AppColors.surface,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 10),
                    child: Row(
                      children: categories.map((category) {
                        final isSelected = category == selectedCategory;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedCategory = category),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 9),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.accent
                                    : AppColors.surfaceAlt,
                                borderRadius: BorderRadius.circular(25),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.accent
                                      : AppColors.border,
                                  width: 2,
                                ),
                              ),
                              child: Text(
                                category,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.amiri(
                                  fontSize: 14,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.text,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // قائمة الأسئلة
                ...questions.map((q) => _buildQuestionCard(q)).toList(),

                const SizedBox(height: 8),

                // الحقول الإضافية
                _buildExtraFieldsCard(),

                const SizedBox(height: 20),

                // زر الحفظ
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isSaving ? null : _saveAllData,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.save, size: 24),
                    label: Text(
                      _isSaving ? 'جاري الحفظ...' : 'حفظ محاسبة اليوم',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.amiri(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.onPrimary,
                      padding: const EdgeInsets.symmetric(
                          vertical: 16, horizontal: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsCard() {
    final compact = Responsive.isCompact(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 20, vertical: compact ? 16 : 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
              child: _buildStatItem('الحسنات', _goodDeeds.toString(),
                  Icons.check_circle, Colors.green)),
          Container(width: 1, height: 50, color: Colors.white.withOpacity(0.3)),
          Expanded(
              child: _buildStatItem(
                  'السيئات', _badDeeds.toString(), Icons.cancel, Colors.red)),
          Container(width: 1, height: 50, color: Colors.white.withOpacity(0.3)),
          Expanded(
              child: _buildStatItem('أيام المحاسبة', _totalDays.toString(),
                  Icons.calendar_today, AppColors.accent)),
        ],
      ),
    );
  }

  Widget _buildStatItem(
      String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(value,
            style: AppText.amiri(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppText.amiri(
              fontSize: 12, color: Colors.white.withOpacity(0.8)),
        ),
      ],
    );
  }

  Widget _buildQuestionCard(MuhasabaQuestion question) {
    final answer = _answers[question.id];
    final color = Color(int.parse(question.color));

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child:
                      Text(question.icon, style: const TextStyle(fontSize: 24)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          question.category,
                          style: AppText.amiri(
                              fontSize: 11,
                              color: color,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        question.question,
                        style: AppText.amiri(
                            fontSize: 16, color: AppColors.text, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildAnswerButton('نعم', answer == 'good',
                      Colors.green, () => _saveAnswer(question.id, 'good')),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildAnswerButton('لا', answer == 'bad', Colors.red,
                      () => _saveAnswer(question.id, 'bad')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerButton(
      String text, bool isSelected, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color, width: 2),
        ),
        child: Center(
          child: Text(
            text,
            style: AppText.amiri(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : color,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExtraFieldsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: AppColors.accent.withOpacity(0.3), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.edit_note, color: AppColors.accent, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'تأملات وخواطر اليوم',
                  style: AppText.amiri(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _gratitudeController,
            label: '🌟 ماذا أشكر الله عليه اليوم؟',
            hint: 'اكتب 3 نعم تشعر بالامتنان لها...',
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _notesController,
            label: '📝 ملاحظات أو ذنوب أستغفر الله منها',
            hint: 'اكتب هنا لتفرغ قلبك وتتاب...',
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _goalController,
            label: '🎯 هدفي وغداً',
            hint: 'ما هو العمل الصالح الذي ألتزم به غداً؟',
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 2,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppText.amiri(
              fontSize: 14,
              color: AppColors.accent,
              fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: AppText.amiri(fontSize: 15, color: AppColors.text),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppText.amiri(fontSize: 13, color: AppColors.muted),
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  BorderSide(color: AppColors.accent, width: 1.5),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          onChanged: (_) {
            // حفظ تلقائي عند الكتابة (اختياري)
          },
        ),
      ],
    );
  }
}
