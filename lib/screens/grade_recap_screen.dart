import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/academic_models.dart';
import '../models/class_model.dart';
import '../providers/academic_provider.dart';
import '../providers/class_provider.dart';

/// Academic grade recap screen showing semester overview, per-course averages, and assessment explanations.
class GradeRecapScreen extends StatefulWidget {
  const GradeRecapScreen({super.key});

  @override
  State<GradeRecapScreen> createState() => _GradeRecapScreenState();
}

class _GradeRecapScreenState extends State<GradeRecapScreen> {
  String _selectedClassId = 'ALL';
  String _selectedCategory = 'Semua';

  Color _scoreColor(double score) {
    if (score >= 85) return const Color(0xFF059669);
    if (score >= 75) return Colors.indigo;
    return const Color(0xFFD97706);
  }

  String _categorySummary(List<GradeItemModel> items) {
    final parts = <String>[];
    for (final cat in ['Tugas', 'Kuis', 'Proyek']) {
      final catItems = items.where((g) => g.category == cat).toList();
      if (catItems.isNotEmpty) {
        final avg =
            catItems.fold<double>(0, (s, g) => s + g.score) / catItems.length;
        parts.add('$cat: ${avg.toStringAsFixed(1)}');
      }
    }
    return parts.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    final academicProv = Provider.of<AcademicProvider>(context);
    final classProv = Provider.of<ClassProvider>(context);
    final List<ClassModel> semesterClasses = classProv.masterClasses;
    final List<GradeItemModel> allGrades = academicProv.grades;

    final filtered = allGrades.where((g) {
      final matchClass =
          _selectedClassId == 'ALL' || g.classId == _selectedClassId;
      final matchCat =
          _selectedCategory == 'Semua' || g.category == _selectedCategory;
      return matchClass && matchCat;
    }).toList();

    final semesterAvg = academicProv.averageScore;
    final semesterLetter = AcademicProvider.gradeLetterForScore(semesterAvg);
    final selectedClass = _selectedClassId == 'ALL'
        ? null
        : semesterClasses.firstWhere(
            (c) => c.id == _selectedClassId,
            orElse: () => semesterClasses.first,
          );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Rekap Nilai Akademik',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // 1. RINGKASAN & PENJELASAN NILAI SEMESTER INI
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF312E81), Color(0xFF4F46E5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Rata-Rata Seluruh Mata Kuliah (Semester Ini)',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 12.5),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                semesterAvg.toStringAsFixed(1),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 34,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Mutu: $semesterLetter',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${semesterClasses.length} Mata Kuliah • ${allGrades.length} Komponen Penilaian',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.workspace_premium_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Penjelasan Nilai Semester: ${AcademicProvider.gradePredicateDescription(semesterAvg)}.\n'
                    'Nilai rata-rata setiap mata kuliah dihitung dari seluruh komponen Tugas, Kuis, dan Proyek semester ganjil 2026 (Skala: A ≥ 85, A- ≥ 80, B+ ≥ 75, B ≥ 70).',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // 2. NILAI & RATA-RATA MASING-MASING MATA KULIAH
          const Text(
            'Nilai Rata-Rata Setiap Mata Kuliah',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            'Ketuk kartu mata kuliah untuk melihat rincian nilai & penjelasan per komponen.',
            style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 12),
          ...semesterClasses.map((cls) {
            final clsGrades = academicProv.gradesForClass(cls.id);
            final clsAvg = academicProv.averageScoreForClass(cls.id);
            final clsLetter = AcademicProvider.gradeLetterForScore(clsAvg);
            final isSelected = _selectedClassId == cls.id;
            final color = _scoreColor(clsAvg);

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isSelected ? Colors.indigo : const Color(0xFFE2E8F0),
                  width: isSelected ? 1.8 : 1,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  setState(() {
                    _selectedClassId = isSelected ? 'ALL' : cls.id;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${cls.code} • ${cls.semester}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.indigo,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  cls.name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  cls.lecturer,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${clsAvg.toStringAsFixed(1)} ($clsLetter)',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w900,
                                    color: color,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Rata-rata MK',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: color,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (clsGrades.isNotEmpty) ...[
                        Text(
                          _categorySummary(clsGrades),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF334155),
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                      Text(
                        AcademicProvider.gradePredicateDescription(clsAvg),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

          const SizedBox(height: 16),

          // 3. FILTER & RINCIAN KOMPONEN NILAI
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  selectedClass == null
                      ? 'Rincian Nilai Semua Mata Kuliah'
                      : 'Rincian Nilai: ${selectedClass.name}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (selectedClass != null)
                TextButton(
                  onPressed: () => setState(() => _selectedClassId = 'ALL'),
                  child: const Text('Lihat Semua'),
                ),
            ],
          ),
          const SizedBox(height: 8),

          // Filter Mata Kuliah
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                ChoiceChip(
                  label: const Text('Semua MK'),
                  selected: _selectedClassId == 'ALL',
                  onSelected: (_) => setState(() => _selectedClassId = 'ALL'),
                ),
                const SizedBox(width: 8),
                ...semesterClasses.map((c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c.code),
                        selected: _selectedClassId == c.id,
                        onSelected: (_) =>
                            setState(() => _selectedClassId = c.id),
                      ),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Filter Kategori
          Wrap(
            spacing: 8,
            children: ['Semua', 'Tugas', 'Kuis', 'Proyek'].map((cat) {
              return ChoiceChip(
                label: Text(cat),
                selected: _selectedCategory == cat,
                onSelected: (_) => setState(() => _selectedCategory = cat),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          if (filtered.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Belum ada nilai untuk filter yang dipilih.'),
              ),
            )
          else
            ...filtered.map((g) {
              final color = _scoreColor(g.score);
              final letter = AcademicProvider.gradeLetterForScore(g.score);
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${g.category} • ${g.className}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Colors.indigo,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              g.assessmentTitle,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Penjelasan: ${g.feedback}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Color(0xFF475569),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              g.score.toStringAsFixed(0),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: color,
                              ),
                            ),
                            Text(
                              letter,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
