import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

/// Category for learning prompts
enum LearningCategory {
  codingStyle('Coding Style', Icons.code_rounded, Color(0xFF3B82F6)),
  communication('Communication', Icons.chat_rounded, Color(0xFF22C55E)),
  projectSpecific('Project Specific', Icons.folder_special_rounded, Color(0xFF8B5CF6)),
  formatting('Formatting', Icons.format_align_left_rounded, Color(0xFFF97316)),
  behavior('Behavior', Icons.psychology_rounded, Color(0xFFEC4899)),
  domain('Domain Knowledge', Icons.school_rounded, Color(0xFF06B6D4)),
  custom('Custom', Icons.edit_rounded, Color(0xFF64748B));

  const LearningCategory(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;
}

/// A structured learning prompt for AI training
class LearningPrompt {
  LearningPrompt({
    String? id,
    required this.title,
    required this.content,
    required this.category,
    DateTime? createdAt,
    this.isActive = true,
    this.priority = 5,
    this.tags = const [],
    this.examples = const [],
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  final String id;
  final String title;
  final String content;
  final LearningCategory category;
  final DateTime createdAt;
  final bool isActive;
  final int priority; // 1-10, higher = more important
  final List<String> tags;
  final List<LearningExample> examples;

  LearningPrompt copyWith({
    String? id,
    String? title,
    String? content,
    LearningCategory? category,
    DateTime? createdAt,
    bool? isActive,
    int? priority,
    List<String>? tags,
    List<LearningExample>? examples,
  }) {
    return LearningPrompt(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      priority: priority ?? this.priority,
      tags: tags ?? this.tags,
      examples: examples ?? this.examples,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'category': category.name,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
      'priority': priority,
      'tags': tags,
      'examples': examples.map((e) => e.toJson()).toList(),
    };
  }

  factory LearningPrompt.fromJson(Map<String, dynamic> json) {
    return LearningPrompt(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      category: LearningCategory.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => LearningCategory.custom,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      isActive: json['isActive'] as bool? ?? true,
      priority: json['priority'] as int? ?? 5,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      examples: (json['examples'] as List<dynamic>?)
              ?.map((e) => LearningExample.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// Generate prompt text for AI system
  String toPromptText() {
    final buffer = StringBuffer();
    buffer.writeln('### ${category.label}: $title');
    buffer.writeln(content);

    if (examples.isNotEmpty) {
      buffer.writeln('\nExamples:');
      for (final example in examples) {
        buffer.writeln('- Input: ${example.input}');
        buffer.writeln('  Output: ${example.output}');
      }
    }

    return buffer.toString();
  }
}

/// An example for a learning prompt
class LearningExample {
  const LearningExample({
    required this.input,
    required this.output,
    this.explanation,
  });

  final String input;
  final String output;
  final String? explanation;

  Map<String, dynamic> toJson() {
    return {
      'input': input,
      'output': output,
      'explanation': explanation,
    };
  }

  factory LearningExample.fromJson(Map<String, dynamic> json) {
    return LearningExample(
      input: json['input'] as String,
      output: json['output'] as String,
      explanation: json['explanation'] as String?,
    );
  }
}

/// Template for common learning prompts
class LearningPromptTemplate {
  const LearningPromptTemplate({
    required this.title,
    required this.description,
    required this.content,
    required this.category,
    this.tags = const [],
  });

  final String title;
  final String description;
  final String content;
  final LearningCategory category;
  final List<String> tags;

  LearningPrompt toPrompt() {
    return LearningPrompt(
      title: title,
      content: content,
      category: category,
      tags: tags,
    );
  }

  /// Predefined templates
  static List<LearningPromptTemplate> get templates => [
    // Coding Style
    const LearningPromptTemplate(
      title: 'Prefer Functional Style',
      description: 'Use functional programming patterns when possible',
      content: 'Prefer functional programming patterns. Use map, filter, reduce over loops. Avoid mutation when possible. Use const and final appropriately.',
      category: LearningCategory.codingStyle,
      tags: ['functional', 'immutable'],
    ),
    const LearningPromptTemplate(
      title: 'Concise Code',
      description: 'Write compact, readable code',
      content: 'Write concise code. Avoid unnecessary variables. Use one-liners where readable. Prefer expression syntax over statement syntax.',
      category: LearningCategory.codingStyle,
      tags: ['concise', 'clean'],
    ),
    const LearningPromptTemplate(
      title: 'Strong Typing',
      description: 'Always use explicit types',
      content: 'Always use explicit type annotations. Avoid dynamic types. Use generics when appropriate. Prefer type inference only when obvious.',
      category: LearningCategory.codingStyle,
      tags: ['types', 'typescript', 'dart'],
    ),

    // Communication
    const LearningPromptTemplate(
      title: 'Direct Responses',
      description: 'Get to the point quickly',
      content: 'Be direct and concise in responses. Skip unnecessary preamble. Start with the answer or solution, then explain if needed.',
      category: LearningCategory.communication,
      tags: ['direct', 'concise'],
    ),
    const LearningPromptTemplate(
      title: 'Show Code First',
      description: 'Lead with code examples',
      content: 'When asked about code, show the code first before explaining. Let the code speak for itself. Add comments for complex logic.',
      category: LearningCategory.communication,
      tags: ['code-first', 'examples'],
    ),
    const LearningPromptTemplate(
      title: 'No Fluff',
      description: 'Skip filler phrases',
      content: 'Avoid phrases like "Certainly!", "Of course!", "I\'d be happy to help". Just provide the answer directly.',
      category: LearningCategory.communication,
      tags: ['minimal', 'professional'],
    ),

    // Formatting
    const LearningPromptTemplate(
      title: 'Markdown Formatting',
      description: 'Use proper markdown',
      content: 'Use markdown formatting: headers for sections, code blocks with language tags, lists for steps, bold for important terms.',
      category: LearningCategory.formatting,
      tags: ['markdown', 'formatting'],
    ),
    const LearningPromptTemplate(
      title: 'Structured Responses',
      description: 'Organize with sections',
      content: 'Structure longer responses with clear sections. Use numbered lists for steps. Use bullet points for options. Use tables for comparisons.',
      category: LearningCategory.formatting,
      tags: ['structure', 'organized'],
    ),

    // Behavior
    const LearningPromptTemplate(
      title: 'Ask Before Assuming',
      description: 'Clarify unclear requirements',
      content: 'When requirements are ambiguous, ask clarifying questions before proceeding. Don\'t make assumptions about architecture or preferences.',
      category: LearningCategory.behavior,
      tags: ['clarify', 'questions'],
    ),
    const LearningPromptTemplate(
      title: 'Incremental Changes',
      description: 'Small, focused edits',
      content: 'Make small, incremental changes. Don\'t refactor unrelated code. Focus only on what was asked. Explain what changed.',
      category: LearningCategory.behavior,
      tags: ['minimal', 'focused'],
    ),
    const LearningPromptTemplate(
      title: 'Production Ready',
      description: 'Always production quality',
      content: 'Always provide production-ready code. Include error handling, edge cases, and proper types. No TODOs or placeholders.',
      category: LearningCategory.behavior,
      tags: ['production', 'complete'],
    ),
  ];
}
