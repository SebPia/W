import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'models/app_context.dart';
import 'services/context_analyzer.dart';
import 'services/knowledge_base.dart';
import 'services/tutorial_manager.dart';

/// Provider for AI Assistant state
final aiAssistantProvider =
    StateNotifierProvider<AIAssistantNotifier, AIAssistantState>((ref) {
  return AIAssistantNotifier();
});

class AIAssistantState {
  final AppContext? currentContext;
  final List<AISuggestion> suggestions;
  final bool isTutorialActive;
  final TutorialStep? currentTutorialStep;
  final String? currentQuestion;
  final String? currentAnswer;

  const AIAssistantState({
    this.currentContext,
    this.suggestions = const [],
    this.isTutorialActive = false,
    this.currentTutorialStep,
    this.currentQuestion,
    this.currentAnswer,
  });

  AIAssistantState copyWith({
    AppContext? currentContext,
    List<AISuggestion>? suggestions,
    bool? isTutorialActive,
    TutorialStep? currentTutorialStep,
    String? currentQuestion,
    String? currentAnswer,
  }) {
    return AIAssistantState(
      currentContext: currentContext ?? this.currentContext,
      suggestions: suggestions ?? this.suggestions,
      isTutorialActive: isTutorialActive ?? this.isTutorialActive,
      currentTutorialStep: currentTutorialStep ?? this.currentTutorialStep,
      currentQuestion: currentQuestion ?? this.currentQuestion,
      currentAnswer: currentAnswer ?? this.currentAnswer,
    );
  }
}

class AIAssistantNotifier extends StateNotifier<AIAssistantState> {
  AIAssistantNotifier() : super(const AIAssistantState()) {
    _initialize();
  }

  void _initialize() {
    // Initialize services
    ContextAnalyzer.instance;
    AppKnowledgeBase.instance;
    TutorialManager.instance;
  }

  /// Update current app context
  void updateContext(AppContext context) {
    ContextAnalyzer.instance.updateContext(context);
    state = state.copyWith(
      currentContext: context,
      suggestions: ContextAnalyzer.instance.suggestions,
    );
  }

  /// Ask AI a question
  void askQuestion(String question) {
    state = state.copyWith(currentQuestion: question);

    // Try to answer from knowledge base
    final answer = AppKnowledgeBase.instance.answerQuestion(question);

    if (answer != null) {
      state = state.copyWith(currentAnswer: answer);
    } else {
      // Search features
      final features = AppKnowledgeBase.instance.searchFeatures(question);
      if (features.isNotEmpty) {
        final firstFeature = features.first;
        state = state.copyWith(
          currentAnswer:
              '${firstFeature.name}\n\n${firstFeature.description}\n\nJak używać: ${firstFeature.howToUse}',
        );
      } else {
        state = state.copyWith(
          currentAnswer:
              'Niestety nie znalazłem odpowiedzi na to pytanie. Spróbuj zapytać inaczej lub sprawdź zakładkę "Tutorial".',
        );
      }
    }
  }

  /// Start tutorial
  void startTutorial(String tutorialId) {
    TutorialManager.instance.startTutorial(tutorialId, onComplete: () {
      state = state.copyWith(
        isTutorialActive: false,
        currentTutorialStep: null,
      );
    });

    state = state.copyWith(
      isTutorialActive: true,
      currentTutorialStep: TutorialManager.instance.currentStep,
    );
  }

  /// Next tutorial step
  void nextTutorialStep() {
    TutorialManager.instance.nextStep();
    state = state.copyWith(
      currentTutorialStep: TutorialManager.instance.currentStep,
      isTutorialActive: TutorialManager.instance.isTutorialActive,
    );
  }

  /// Previous tutorial step
  void previousTutorialStep() {
    TutorialManager.instance.previousStep();
    state = state.copyWith(
      currentTutorialStep: TutorialManager.instance.currentStep,
    );
  }

  /// Cancel tutorial
  void cancelTutorial() {
    TutorialManager.instance.cancelTutorial();
    state = state.copyWith(
      isTutorialActive: false,
      currentTutorialStep: null,
    );
  }

  /// Clear conversation
  void clearConversation() {
    state = state.copyWith(
      currentQuestion: null,
      currentAnswer: null,
    );
  }
}

/// Context update helper
class AIContextUpdater extends ConsumerWidget {
  final String screenName;
  final String route;
  final Map<String, dynamic> screenData;
  final List<String> availableActions;
  final Widget child;

  const AIContextUpdater({
    super.key,
    required this.screenName,
    required this.route,
    this.screenData = const {},
    this.availableActions = const [],
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Update context when widget builds
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(aiAssistantProvider.notifier).updateContext(
            AppContext(
              currentRoute: route,
              currentScreen: screenName,
              screenData: screenData,
              availableActions: availableActions,
            ),
          );
    });

    return child;
  }
}
