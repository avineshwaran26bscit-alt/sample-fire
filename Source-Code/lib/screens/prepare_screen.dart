import 'package:flutter/material.dart';
import '../data/checklist_data.dart';
import '../data/quiz_data.dart';
import '../models/checklist_and_quiz_models.dart';
import '../state/app_state_controller.dart';
import '../theme/app_colors.dart';

class PrepareScreen extends StatefulWidget {
  const PrepareScreen({super.key, required this.controller});

  final AppStateController controller;

  @override
  State<PrepareScreen> createState() => _PrepareScreenState();
}

class _PrepareScreenState extends State<PrepareScreen> {
  final _customTextController = TextEditingController();
  String _lifeSafetyCat = ChecklistData.lifeSafetyCategories.first;
  String _goBagCat = ChecklistData.goBagCategories.first;

  int _quizIndex = 0;
  int _quizScore = 0;
  int? _selectedOption;
  bool _quizFinished = false;

  @override
  void dispose() {
    _customTextController.dispose();
    super.dispose();
  }

  void _addCustom(bool isGoBag) {
    final text = _customTextController.text.trim();
    if (text.isEmpty) return;
    widget.controller.addCustomEntry(
      isGoBag: isGoBag,
      category: isGoBag ? _goBagCat : _lifeSafetyCat,
      text: text,
    );
    _customTextController.clear();
  }

  void _answerQuiz(int optionIndex) {
    if (_selectedOption != null) return;
    final q = QuizData.questions[_quizIndex];
    setState(() {
      _selectedOption = optionIndex;
      if (optionIndex == q.correctIndex) _quizScore++;
    });
  }

  Future<void> _nextQuestion() async {
    if (_quizIndex + 1 < QuizData.questions.length) {
      setState(() {
        _quizIndex++;
        _selectedOption = null;
      });
    } else {
      await widget.controller.recordQuizAttempt(
        score: _quizScore,
        total: QuizData.questions.length,
        category: 'Full Fire Safety Quiz',
      );
      if (mounted) setState(() => _quizFinished = true);
    }
  }

  void _restartQuiz() {
    setState(() {
      _quizIndex = 0;
      _quizScore = 0;
      _selectedOption = null;
      _quizFinished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tab = widget.controller.prepareSubTab;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkCard : AppColors.jetBlack,
        foregroundColor: AppColors.pureWhite,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Prepare & Quiz', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            Text('Checklists, Go-Bag & SQLite quiz history', style: TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Checklist')),
                ButtonSegment(value: 1, label: Text('Go-Bag')),
                ButtonSegment(value: 2, label: Text('Quiz')),
              ],
              selected: {tab},
              onSelectionChanged: (sel) => widget.controller.openPrepare(subTab: sel.first),
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) return AppColors.safetyBlue;
                  return Colors.transparent;
                }),
                foregroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) return AppColors.pureWhite;
                  return null;
                }),
              ),
            ),
            const SizedBox(height: 16),

            if (tab == 0)
              _buildChecklistSection(
                isGoBag: false,
                title: 'LIFE SAFETY CHECKLIST',
                categories: ChecklistData.lifeSafetyCategories,
                items: widget.controller.lifeSafetyItems,
                selectedCat: _lifeSafetyCat,
                onCategoryChanged: (v) => setState(() => _lifeSafetyCat = v),
              )
            else if (tab == 1)
              _buildChecklistSection(
                isGoBag: true,
                title: 'EMERGENCY GO-BAG',
                categories: ChecklistData.goBagCategories,
                items: widget.controller.goBagItems,
                selectedCat: _goBagCat,
                onCategoryChanged: (v) => setState(() => _goBagCat = v),
              )
            else
              _buildQuizSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildChecklistSection({
    required bool isGoBag,
    required String title,
    required List<String> categories,
    required List<ChecklistEntry> items,
    required String selectedCat,
    required ValueChanged<String> onCategoryChanged,
  }) {
    final done = items.where((i) => i.done).length;
    final ratio = items.isEmpty ? 0.0 : done / items.length;
    final pct = (ratio * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.fireRed)),
                    Text('$done/${items.length} ($pct%)', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.safetyBlue)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 8,
                    color: pct == 100 ? AppColors.safetyBlue : AppColors.fireRed,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => widget.controller.setAllEntries(isGoBag: isGoBag, done: false),
                      child: const Text('Reset'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => widget.controller.setAllEntries(isGoBag: isGoBag, done: true),
                      style: FilledButton.styleFrom(backgroundColor: AppColors.safetyBlue),
                      child: const Text('Check All'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Add Custom Item
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                DropdownButton<String>(
                  value: selectedCat,
                  underline: const SizedBox.shrink(),
                  items: categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c.split(' ').last, style: const TextStyle(fontSize: 12))))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) onCategoryChanged(v);
                  },
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _customTextController,
                    decoration: const InputDecoration(hintText: 'Add custom item', isDense: true),
                    onSubmitted: (_) => _addCustom(isGoBag),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => _addCustom(isGoBag),
                  style: FilledButton.styleFrom(backgroundColor: AppColors.jetBlack),
                  child: const Text('Add'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        ...categories.map((cat) {
          final group = items.where((i) => i.category == cat).toList();
          final groupDone = group.where((i) => i.done).length;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(cat.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                        Text('$groupDone/${group.length}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.safetyBlue)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ...group.map((entry) => Row(
                          children: [
                            Expanded(
                              child: CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                                controlAffinity: ListTileControlAffinity.leading,
                                activeColor: AppColors.safetyBlue,
                                value: entry.done,
                                title: Text(
                                  entry.text,
                                  style: TextStyle(
                                    fontSize: 13,
                                    decoration: entry.done ? TextDecoration.lineThrough : null,
                                  ),
                                ),
                                onChanged: (_) => widget.controller.toggleEntry(isGoBag: isGoBag, id: entry.id),
                              ),
                            ),
                            if (entry.isCustom)
                              IconButton(
                                icon: const Icon(Icons.close_rounded, color: AppColors.fireRed, size: 18),
                                onPressed: () => widget.controller.removeCustomEntry(isGoBag: isGoBag, id: entry.id),
                              ),
                          ],
                        )),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildQuizSection() {
    final q = QuizData.questions[_quizIndex];
    final attempts = widget.controller.quizAttempts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_quizFinished)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    _quizScore >= 10 ? Icons.verified_rounded : Icons.refresh_rounded,
                    color: _quizScore >= 10 ? AppColors.safetyBlue : AppColors.fireRed,
                    size: 48,
                  ),
                  const SizedBox(height: 8),
                  Text('Score: $_quizScore / ${QuizData.questions.length}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  const Text('Saved securely to your SQLite account history.', style: TextStyle(fontSize: 12)),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _restartQuiz,
                    style: FilledButton.styleFrom(backgroundColor: AppColors.safetyBlue),
                    child: const Text('Retake Quiz'),
                  ),
                ],
              ),
            ),
          )
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(q.category.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.fireRed)),
                      Text('Q${_quizIndex + 1}/${QuizData.questions.length}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(q.question, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  ...List.generate(q.options.length, (idx) {
                    final picked = _selectedOption == idx;
                    final isRight = idx == q.correctIndex;
                    Color? border;
                    if (_selectedOption != null && picked) {
                      border = isRight ? AppColors.safetyBlue : AppColors.fireRed;
                    } else if (_selectedOption != null && isRight) {
                      border = AppColors.safetyBlue;
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: OutlinedButton(
                        onPressed: () => _answerQuiz(idx),
                        style: OutlinedButton.styleFrom(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.all(14),
                          side: BorderSide(color: border ?? Colors.grey.withAlpha(80), width: border != null ? 1.8 : 1),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(q.options[idx]),
                      ),
                    );
                  }),
                  if (_selectedOption != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.safetyBlue.withAlpha(22),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(q.explanation, style: const TextStyle(fontSize: 12)),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _nextQuestion,
                      style: FilledButton.styleFrom(backgroundColor: AppColors.safetyBlue),
                      child: Text(_quizIndex + 1 < QuizData.questions.length ? 'Next Question' : 'Finish & Save Score'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        const SizedBox(height: 14),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('QUIZ SCORE HISTORY', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.safetyBlue)),
                    Text('${attempts.length} saved', style: const TextStyle(fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 8),
                if (attempts.isEmpty)
                  const Text('Complete a quiz to save your first score.', style: TextStyle(fontSize: 12))
                else
                  ...attempts.take(6).map((a) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(a.category, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                            Text(
                              '${a.score}/${a.total}',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: a.score / a.total >= 0.6 ? AppColors.safetyBlue : AppColors.fireRed,
                              ),
                            ),
                          ],
                        ),
                      )),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
