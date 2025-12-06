import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StudyPlan {
  final String topic;
  final String level;
  final List<String> learningGoals;
  final String summary;
  final List<String> keyConcepts;
  final List<Activity> activities;
  final List<QuizQuestion> quizQuestions;

  StudyPlan({
    required this.topic,
    required this.level,
    required this.learningGoals,
    required this.summary,
    required this.keyConcepts,
    required this.activities,
    required this.quizQuestions,
  });

  factory StudyPlan.fromJson(Map<String, dynamic> json) {
    return StudyPlan(
      topic: json['topic'] as String? ?? '',
      level: json['level'] as String? ?? '',
      learningGoals: List<String>.from(json['learningGoals'] ?? const []),
      summary: json['summary'] as String? ?? '',
      keyConcepts: List<String>.from(json['keyConcepts'] ?? const []),
      activities: (json['activities'] as List<dynamic>? ?? const [])
          .map((a) => Activity.fromJson(a as Map<String, dynamic>))
          .toList(),
      quizQuestions: (json['quizQuestions'] as List<dynamic>? ?? const [])
          .map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Activity {
  final String title;
  final String description;
  final int estimatedMinutes;

  Activity({
    required this.title,
    required this.description,
    required this.estimatedMinutes,
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      estimatedMinutes: (json['estimatedMinutes'] as num?)?.toInt() ?? 0,
    );
  }
}

class QuizQuestion {
  final String question;
  final String answer;

  QuizQuestion({required this.question, required this.answer});

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      question: json['question'] as String? ?? '',
      answer: json['answer'] as String? ?? '',
    );
  }
}

class StudyPlanService {
  late final GenerativeModel _model;

  StudyPlanService() {
    final ai = FirebaseAI.googleAI(auth: FirebaseAuth.instance);

    _model = ai.generativeModel(
      model: 'gemini-2.0-flash',
      generationConfig: GenerationConfig(responseMimeType: 'application/json'),
    );
  }

  Future<StudyPlan> generateStudyPlan({
    required String topic,
    required String level,
  }) async {
    final prompt =
        '''
Eres un profesor experto. Genera un plan de estudio estructurado en formato JSON.

Devuelve ÚNICAMENTE JSON válido.

Estructura JSON:
{
  "topic": "String",
  "level": "String",
  "learningGoals": ["String"],
  "summary": "String",
  "keyConcepts": ["String"],
  "activities": [{"title": "String", "description": "String", "estimatedMinutes": 0}],
  "quizQuestions": [{"question": "String", "answer": "String"}]
}

Tema: $topic
Nivel: $level

Genera un plan de estudio siguiendo EXACTAMENTE la estructura anterior.
''';

    final response = await _model.generateContent([Content.text(prompt)]);

    final text = response.text;
    if (text == null || text.isEmpty) {
      throw Exception('La respuesta del modelo vino vacía.');
    }

    try {
      final Map<String, dynamic> jsonMap = json.decode(text);
      return StudyPlan.fromJson(jsonMap);
    } catch (e) {
      // print('Respuesta sin procesar: $text');
      rethrow;
    }
  }
}
