import 'package:flutter/material.dart';

import '../services/study_plan_service.dart';
import '../services/study_plan_service.dart' show StudyPlan;

class StudyPlanPage extends StatefulWidget {
  const StudyPlanPage({super.key});

  @override
  State<StudyPlanPage> createState() => _StudyPlanPageState();
}

class _StudyPlanPageState extends State<StudyPlanPage> {
  final _topicController = TextEditingController();
  String _level = 'Principiante';
  final _service = StudyPlanService();

  StudyPlan? _currentPlan;
  bool _isLoading = false;
  String? _error;

  final List<String> _levels = ['Principiante', 'Intermedio', 'Avanzado'];

  Future<void> _generate() async {
    final topic = _topicController.text.trim();
    if (topic.isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _currentPlan = null;
    });

    try {
      final plan = await _service.generateStudyPlan(
        topic: topic,
        level: _level,
      );
      setState(() {
        _currentPlan = plan;
      });
    } catch (e) {
      setState(() {
        _error = 'Error al generar el plan de estudio. Intente nuevamente.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      // Transparent background to show gradient
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colorScheme.primary.withOpacity(0.15),
              colorScheme.surfaceVariant.withOpacity(0.9),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Header
                    _buildHeader(context),
                    const SizedBox(height: 16),
                    // Main content card
                    Expanded(
                      child: Card(
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              _buildForm(context),
                              const SizedBox(height: 12),
                              if (_error != null)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.error_outline,
                                        color: Colors.red,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          _error!,
                                          style: const TextStyle(
                                            color: Colors.red,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              const SizedBox(height: 8),
                              Expanded(child: _buildResultArea(context)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'StudyBuddy IA',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Genere planes de estudio personalizados con IA generativa sobre Vertex AI.',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildForm(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _topicController,
          decoration: InputDecoration(
            labelText: 'Tema',
            hintText: 'Ejemplo: Programación orientada a objetos en Java',
            prefixIcon: const Icon(Icons.lightbulb_outline),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Nivel de dificultad',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: _levels.map((level) {
            final isSelected = _level == level;
            return ChoiceChip(
              label: Text(level),
              selected: isSelected,
              onSelected: (_) {
                setState(() {
                  _level = level;
                });
              },
              selectedColor: colorScheme.primaryContainer,
              labelStyle: TextStyle(
                color: isSelected ? colorScheme.onPrimaryContainer : null,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _isLoading ? null : _generate,
            icon: _isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.auto_awesome),
            label: Text(
              _isLoading ? 'Generando plan...' : 'Generar plan de estudio',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultArea(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: Text('La IA está pensando en su plan de estudio...'),
      );
    }

    if (_currentPlan == null) {
      return Center(
        child: Text(
          'Ingrese un tema y genere un plan para ver los resultados.',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
          textAlign: TextAlign.center,
        ),
      );
    }

    final plan = _currentPlan!;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      children: [
        Row(
          children: [
            const Icon(Icons.menu_book_outlined),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                plan.topic,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Nivel: ${plan.level}',
          style: textTheme.bodyMedium?.copyWith(color: Colors.grey[800]),
        ),
        const Divider(height: 24),

        // Learning goals
        _buildSectionTitle(
          context,
          icon: Icons.flag_outlined,
          title: 'Objetivos de aprendizaje',
        ),
        const SizedBox(height: 4),
        ...plan.learningGoals.map(
          (g) => ListTile(
            dense: true,
            leading: const Icon(Icons.check_circle_outline, size: 20),
            title: Text(g),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        const SizedBox(height: 12),

        // Summary
        _buildSectionTitle(
          context,
          icon: Icons.description_outlined,
          title: 'Resumen general',
        ),
        const SizedBox(height: 4),
        Text(plan.summary),
        const SizedBox(height: 12),

        // Key concepts
        _buildSectionTitle(
          context,
          icon: Icons.category_outlined,
          title: 'Conceptos clave',
        ),
        const SizedBox(height: 4),
        ...plan.keyConcepts.map(
          (c) => ListTile(
            dense: true,
            leading: const Icon(Icons.label_important_outline, size: 20),
            title: Text(c),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        const SizedBox(height: 12),

        // Activities
        _buildSectionTitle(
          context,
          icon: Icons.task_alt_outlined,
          title: 'Actividades recomendadas',
        ),
        const SizedBox(height: 4),
        ...plan.activities.map(
          (a) => Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              title: Text(a.title),
              subtitle: Text(
                '${a.description}\nTiempo estimado: ${a.estimatedMinutes} min',
              ),
              isThreeLine: true,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Quiz questions
        _buildSectionTitle(
          context,
          icon: Icons.quiz_outlined,
          title: 'Preguntas tipo cuestionario',
        ),
        const SizedBox(height: 4),
        ...plan.quizQuestions.map(
          (q) => Card(
            elevation: 1,
            margin: const EdgeInsets.symmetric(vertical: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              title: Text(q.question),
              subtitle: Text('Respuesta: ${q.answer}'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(
    BuildContext context, {
    required IconData icon,
    required String title,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
