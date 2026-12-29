import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../../core/responsive/responsive.dart';
import '../data/quran_tracker_data.dart';
import '../../../core/content/content_providers.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';

class QuranTrackerScreen extends ConsumerStatefulWidget {
  const QuranTrackerScreen({super.key});

  @override
  ConsumerState<QuranTrackerScreen> createState() => _QuranTrackerScreenState();
}

class _QuranTrackerScreenState extends ConsumerState<QuranTrackerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _khatamCount = 0;
  int _dailyGoal = 0;
  int _dailyRead = 0;
  String _todayKey = '';
  Map<String, Map<String, bool>> _hifzProgress = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _todayKey = DateTime.now().toIso8601String().split('T')[0];
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _khatamCount = prefs.getInt('quran_khatam_count') ?? 0;
      _dailyGoal = prefs.getInt('quran_daily_goal') ?? 0;
      _dailyRead = prefs.getInt('quran_daily_read_$_todayKey') ?? 0;
      final hifzData = prefs.getString('quran_hifz_progress');
      if (hifzData != null) {
        _hifzProgress = Map<String, Map<String, bool>>.from(jsonDecode(hifzData)
            .map((key, value) => MapEntry(key, Map<String, bool>.from(value))));
      }
    });
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('quran_khatam_count', _khatamCount);
    await prefs.setInt('quran_daily_goal', _dailyGoal);
    await prefs.setInt('quran_daily_read_$_todayKey', _dailyRead);
    await prefs.setString('quran_hifz_progress', jsonEncode(_hifzProgress));
  }

  void _incrementRead() {
    setState(() {
      _dailyRead++;
      if (_dailyGoal > 0 && _dailyRead >= _dailyGoal) {
        _showKhatamCompletionDialog();
      }
    });
    _saveData();
  }

  void _decrementRead() {
    if (_dailyRead > 0) {
      setState(() => _dailyRead--);
      _saveData();
    }
  }

  void _showKhatamCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.emoji_events, color: AppColors.accent),
            const SizedBox(width: 10),
            Expanded(
                child: Text('ما شاء الله!',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.amiri(
                        color: AppColors.text,
                        fontWeight: FontWeight.bold))),
          ],
        ),
        content: Text('لقد أتممت ورد اليوم بنجاح! هل ترغب في تسجيل ختمة جديدة؟',
            style: AppText.amiri(color: AppColors.muted)),
        actions: [
          TextButton(
              onPressed: Navigator.of(context).pop,
              child: Text('لا، شكراً',
                  style: AppText.amiri(color: AppColors.muted))),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _khatamCount++;
                _dailyRead = 0;
              });
              _saveData();
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('تم تسجيل الختمة رقم $_khatamCount!',
                      style: AppText.amiri()),
                  backgroundColor: Colors.green));
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent),
            child: Text('نعم، تسجيل ختمة',
                style: AppText.amiri(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _toggleHifzStatus(String surahKey, String status) {
    setState(() {
      if (_hifzProgress[surahKey] == null)
        _hifzProgress[surahKey] = {'memorized': false, 'tested': false};
      _hifzProgress[surahKey]![status] =
          !(_hifzProgress[surahKey]![status] ?? false);
      if (status == 'memorized' &&
          !(_hifzProgress[surahKey]!['memorized'] ?? false)) {
        _hifzProgress[surahKey]!['tested'] = false;
      }
    });
    _saveData();
  }

  void _setPlan(KhatamPlan plan) {
    setState(() {
      _dailyGoal = plan.pagesPerDay;
      _dailyRead = 0;
    });
    _saveData();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('تم تفعيل خطة: ${plan.name}', style: AppText.amiri()),
        backgroundColor: AppColors.accent));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldColor,
      appBar: AppBar(
        backgroundColor: AppColors.appBar,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        title: ResponsiveAppBarTitle(
          icon: Icons.menu_book,
          iconColor: AppColors.accent,
          title: 'متابعة القرآن',
          fontSize: 21,
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: AppColors.accent,
          labelColor: AppColors.accent,
          unselectedLabelColor: Colors.white54,
          labelStyle:
              AppText.amiri(fontSize: 16, fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: 'الورد اليومي'),
            Tab(text: 'الحفظ والتسميع'),
            Tab(text: 'خطط الختم')
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
                horizontal: Responsive.pagePadding(context), vertical: 14),
            color: AppColors.surface,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Row(
                  children: [
                    Expanded(
                        child: _buildStatCard(
                            'عدد الختمات',
                            _khatamCount.toString(),
                            Icons.emoji_events,
                            AppColors.accent)),
                    Container(
                        width: 1, height: 44, color: AppColors.border),
                    Expanded(
                        child: _buildStatCard('الهدف اليومي',
                            '$_dailyGoal صفحة', Icons.flag, Colors.green)),
                    Container(
                        width: 1, height: 44, color: AppColors.border),
                    Expanded(
                        child: _buildStatCard('تم اليوم', '$_dailyRead صفحة',
                            Icons.check_circle, Colors.blue)),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildWirdTab(), _buildHifzTab(), _buildPlansTab()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Column(children: [
      Icon(icon, color: color, size: 26),
      const SizedBox(height: 6),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(value,
            maxLines: 1,
            style: AppText.amiri(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppColors.text)),
      ),
      Text(label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: AppText.amiri(fontSize: 12, color: AppColors.muted)),
    ]);
  }

  Widget _buildWirdTab() {
    double progress =
        _dailyGoal > 0 ? (_dailyRead / _dailyGoal).clamp(0.0, 1.0) : 0.0;
    return SingleChildScrollView(
      padding: Responsive.pageInsets(context, top: 18, bottom: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryLight]),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: AppColors.primary.withOpacity(0.4),
                        blurRadius: 15,
                        offset: const Offset(0, 8))
                  ],
                ),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 150,
                          height: 150,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 12,
                            backgroundColor: Colors.white.withOpacity(0.2),
                            valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.accent),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(children: [
                              Text('$_dailyRead / $_dailyGoal',
                                  style: AppText.amiri(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white)),
                              Text('صفحة',
                                  style: AppText.amiri(
                                      fontSize: 14, color: Colors.white70)),
                            ]),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                            icon: const Icon(Icons.remove_circle,
                                color: Colors.white, size: 40),
                            onPressed: _decrementRead),
                        const SizedBox(width: 30),
                        IconButton(
                            icon: Icon(Icons.add_circle,
                                color: AppColors.accent, size: 50),
                            onPressed: _incrementRead),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.accent.withOpacity(0.3))),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: AppColors.accent),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(
                            'اضغط على (+) بعد الانتهاء من قراءة كل صفحة. عند الوصول للهدف، سيظهر لك خيار تسجيل ختمة جديدة.',
                            style: AppText.amiri(
                                fontSize: 14,
                                color: AppColors.text,
                                height: 1.6))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHifzTab() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: ListView.builder(
          padding: Responsive.pageInsets(context, top: 16, bottom: 20),
          itemCount: QuranTrackerData.surahs.length,
          itemBuilder: (context, index) {
            final surah = QuranTrackerData.surahs[index];
            final key = 'surah_${surah.number}';
            final progress =
                _hifzProgress[key] ?? {'memorized': false, 'tested': false};
            final isMemorized = progress['memorized'] ?? false;
            final isTested = progress['tested'] ?? false;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: isTested
                        ? Colors.green.withOpacity(0.5)
                        : (isMemorized
                            ? AppColors.accent.withOpacity(0.5)
                            : AppColors.border)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: AppColors.accent.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8)),
                    child: Center(
                        child: Text(surah.number.toString(),
                            style: AppText.amiri(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.accent))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(surah.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.amiri(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.text)),
                        Text('${surah.ayahCount} آية',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.amiri(
                                fontSize: 12, color: AppColors.muted)),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      _buildHifzButton('حفظت', isMemorized, Colors.blue,
                          () => _toggleHifzStatus(key, 'memorized')),
                      const SizedBox(height: 8),
                      _buildHifzButton('سُمّعت', isTested, Colors.green,
                          () => _toggleHifzStatus(key, 'tested')),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHifzButton(
      String text, bool isActive, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
            color: isActive ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isActive)
              const Icon(Icons.check, size: 14, color: Colors.white),
            if (isActive) const SizedBox(width: 4),
            Text(text,
                style: AppText.amiri(
                    fontSize: 12,
                    color: isActive ? Colors.white : color,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  List<KhatamPlan> _plans(ContentState content) {
    final maps = content.loaded ? content.khatamPlans : quranTrackerDefaultPlanMaps();
    final list = <KhatamPlan>[];
    for (var i = 0; i < maps.length; i++) {
      final m = maps[i];
      final name = (m['name'] ?? '').trim();
      if (name.isEmpty) continue;
      final pages = int.tryParse(m['pagesPerDay'] ?? '') ?? 0;
      if (pages <= 0) continue;
      list.add(KhatamPlan(
        id: (m['id'] ?? '').isEmpty ? 'plan_$i' : m['id']!,
        name: name,
        durationDays: int.tryParse(m['durationDays'] ?? '') ?? 0,
        pagesPerDay: pages,
        description: (m['description'] ?? '').trim(),
      ));
    }
    return list.isEmpty ? QuranTrackerData.plans : list;
  }

  Widget _buildPlansTab() {
    final plans = _plans(ref.watch(contentProvider));
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 380;
            return GridView.builder(
              padding: Responsive.pageInsets(context, top: 16, bottom: 20),
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 260,
                mainAxisExtent: narrow ? 206 : 214,
                crossAxisSpacing: narrow ? 10 : 12,
                mainAxisSpacing: narrow ? 10 : 12,
              ),
              itemCount: plans.length,
              itemBuilder: (context, index) {
                final plan = plans[index];
                final isSelected = _dailyGoal == plan.pagesPerDay;

                return GestureDetector(
                  onTap: () => _setPlan(plan),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isSelected
                            ? [AppColors.accent, AppColors.accentDark]
                            : [AppColors.surface, AppColors.surfaceAlt],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: isSelected
                              ? AppColors.accent
                              : AppColors.border,
                          width: 2),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                  color:
                                      AppColors.accent.withOpacity(0.4),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5))
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.calendar_today,
                            color: isSelected
                                ? Colors.white
                                : AppColors.accent,
                            size: 32),
                        const SizedBox(height: 12),
                        Text(plan.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.amiri(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.text),
                            textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white.withOpacity(0.2)
                                  : AppColors.surfaceAlt,
                              borderRadius: BorderRadius.circular(20)),
                          child: Text('${plan.pagesPerDay} صفحة / يوم',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.amiri(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.text)),
                        ),
                        const SizedBox(height: 8),
                        Text(plan.description,
                            style: AppText.amiri(
                                fontSize: 12,
                                color: isSelected
                                    ? Colors.white70
                                    : AppColors.muted),
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
