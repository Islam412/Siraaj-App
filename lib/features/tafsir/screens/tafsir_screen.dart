import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/offline/offline_quran_service.dart';
import '../../../core/responsive/responsive.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_text.dart';
import '../../../core/content/content_providers.dart'
    show contentProvider, ContentState;

class TafsirScreen extends ConsumerStatefulWidget {
  const TafsirScreen({super.key});

  @override
  ConsumerState<TafsirScreen> createState() => _TafsirScreenState();
}

class _TafsirScreenState extends ConsumerState<TafsirScreen> {
  int _selectedSurah = 1;
  int _selectedAyah = 1;
  String _selectedTafsir = 'ar.muyassar';
  List<dynamic> _surahs = [];
  List<dynamic> _ayahs = [];
  String _tafsirText = '';
  bool _isLoading = false;

  final List<Map<String, String>> _defaultTafsirs = [
    {
      'id': 'ar.muyassar',
      'name': 'التفسير الميسر (أوفلاين)',
      'author': 'مجمع الملك فهد'
    },
  ];

  List<Map<String, String>> _tafsirsFrom(ContentState content) {
    if (!content.loaded || content.tafsirBooks.isEmpty) return _defaultTafsirs;
    final books = <Map<String, String>>[];
    for (final b in content.tafsirBooks) {
      final name = (b['name'] ?? '').trim();
      if (name.isEmpty) continue;
      books.add({
        'id': (b['id'] ?? '').trim().isEmpty ? 'tafsir_${books.length}' : b['id']!,
        'name': name,
        'author': (b['author'] ?? '').trim(),
      });
    }
    return books.isEmpty ? _defaultTafsirs : books;
  }

  @override
  void initState() {
    super.initState();
    _loadSurahs();
  }

  Future<void> _loadSurahs() async {
    try {
      final surahs = await OfflineQuranService.surahList();
      if (!mounted) return;
      setState(() => _surahs = surahs);
      await _loadAyahs(1);
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadAyahs(int surahNumber) async {
    setState(() {
      _selectedSurah = surahNumber;
      _selectedAyah = 1;
      _isLoading = true;
    });
    try {
      final ayahs = await OfflineQuranService.ayahs(surahNumber);
      if (!mounted) return;
      setState(() {
        _ayahs = ayahs;
        _isLoading = false;
      });
      await _loadTafsir();
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadTafsir() async {
    setState(() => _isLoading = true);
    try {
      final text =
          await OfflineQuranService.tafsirFor(_selectedSurah, _selectedAyah);
      if (!mounted) return;
      setState(() {
        _tafsirText = text.isEmpty ? 'التفسير غير متوفر لهذه الآية' : text;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _tafsirText = 'التفسير غير متوفر لهذه الآية';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.appBar,
        foregroundColor: Colors.white,
        elevation: 0,
        title: ResponsiveAppBarTitle(
          icon: Icons.menu_book,
          iconColor: AppColors.accent,
          title: 'التفسير',
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildControls(),
          Expanded(child: _buildTafsirContent()),
        ],
      ),
    );
  }

  Widget _buildControls() {
    final tafsirs = _tafsirsFrom(ref.watch(contentProvider));
    if (!tafsirs.any((t) => t['id'] == _selectedTafsir)) {
      _selectedTafsir = tafsirs.first['id']!;
    }
    final compact = Responsive.isCompact(context);
    return Container(
      width: double.infinity,
      padding: Responsive.pageInsets(context, top: 12, bottom: 12),
      color: AppColors.surface,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButton<int>(
                      value: _selectedSurah,
                      isExpanded: true,
                      dropdownColor: AppColors.appBar,
                      style: AppText.amiri(
                          fontSize: compact ? 14 : 16,
                          color: AppColors.accent),
                      underline: const SizedBox(),
                      items: _surahs.map<DropdownMenuItem<int>>((s) {
                        return DropdownMenuItem<int>(
                          value: s['number'] as int,
                          child: Text('${s['name']}',
                              overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (v) {
                        if (v != null) _loadAyahs(v);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButton<int>(
                      value: _selectedAyah,
                      isExpanded: true,
                      dropdownColor: AppColors.appBar,
                      style: AppText.amiri(
                          fontSize: compact ? 14 : 16,
                          color: AppColors.accent),
                      underline: const SizedBox(),
                      items: List.generate(_ayahs.length, (i) => i + 1)
                          .map<DropdownMenuItem<int>>((n) =>
                              DropdownMenuItem<int>(
                                  value: n,
                                  child: Text('آية $n',
                                      overflow: TextOverflow.ellipsis)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setState(() => _selectedAyah = v);
                          _loadTafsir();
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButton<String>(
                value: _selectedTafsir,
                isExpanded: true,
                dropdownColor: AppColors.appBar,
                style: AppText.amiri(fontSize: 14, color: Colors.white),
                underline: const SizedBox(),
                items: tafsirs.map<DropdownMenuItem<String>>((t) {
                  return DropdownMenuItem<String>(
                    value: t['id'],
                    child: Text(
                      '${t['name']} - ${t['author']}',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: compact ? 12 : 13),
                    ),
                  );
                }).toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() => _selectedTafsir = v);
                    _loadTafsir();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTafsirContent() {
    if (_isLoading) {
      return Center(
          child: CircularProgressIndicator(color: AppColors.accent));
    }
    final compact = Responsive.isCompact(context);
    return SingleChildScrollView(
      padding: Responsive.pageInsets(context),
      child: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: Responsive.compactContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(compact ? 12 : 16),
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppColors.accent.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Text(
                      'الآية ${_ayahs.isNotEmpty && _selectedAyah - 1 < _ayahs.length ? _ayahs[_selectedAyah - 1]['text'] : ''}',
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: compact ? 22 : 28,
                        height: compact ? 2.0 : 2.2,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _tafsirsFrom(ref.watch(contentProvider)).firstWhere(
                        (t) => t['id'] == _selectedTafsir,
                        orElse: () => _defaultTafsirs.first)['name'] ??
                    '',
                style: AppText.amiri(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.accent),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(compact ? 14 : 20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Text(
                  _tafsirText,
                  style: AppText.amiri(
                      fontSize: compact ? 16 : 18,
                      height: 2.0,
                      color: Colors.white),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
