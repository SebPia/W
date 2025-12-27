import 'package:flutter/material.dart';

/// Current application context for AI analysis
class AppContext {
  final String currentRoute;
  final String currentScreen;
  final Map<String, dynamic> screenData;
  final List<String> availableActions;
  final List<Widget> visibleWidgets;
  final String? selectedItem;
  final Map<String, dynamic> userState;

  const AppContext({
    required this.currentRoute,
    required this.currentScreen,
    this.screenData = const {},
    this.availableActions = const [],
    this.visibleWidgets = const [],
    this.selectedItem,
    this.userState = const {},
  });

  AppContext copyWith({
    String? currentRoute,
    String? currentScreen,
    Map<String, dynamic>? screenData,
    List<String>? availableActions,
    List<Widget>? visibleWidgets,
    String? selectedItem,
    Map<String, dynamic>? userState,
  }) {
    return AppContext(
      currentRoute: currentRoute ?? this.currentRoute,
      currentScreen: currentScreen ?? this.currentScreen,
      screenData: screenData ?? this.screenData,
      availableActions: availableActions ?? this.availableActions,
      visibleWidgets: visibleWidgets ?? this.visibleWidgets,
      selectedItem: selectedItem ?? this.selectedItem,
      userState: userState ?? this.userState,
    );
  }
}

/// AI Suggestion for user
class AISuggestion {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final SuggestionPriority priority;
  final SuggestionType type;
  final VoidCallback? action;
  final String? route;
  final List<String> keywords;

  const AISuggestion({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.priority = SuggestionPriority.medium,
    this.type = SuggestionType.action,
    this.action,
    this.route,
    this.keywords = const [],
  });
}

enum SuggestionPriority {
  low,
  medium,
  high,
  critical,
}

enum SuggestionType {
  action,
  tutorial,
  tip,
  warning,
  feature,
}

/// Tutorial step
class TutorialStep {
  final String id;
  final String title;
  final String description;
  final String? targetWidget;
  final Offset? highlightPosition;
  final Size? highlightSize;
  final VoidCallback? onComplete;
  final String? videoUrl;
  final List<String> images;

  const TutorialStep({
    required this.id,
    required this.title,
    required this.description,
    this.targetWidget,
    this.highlightPosition,
    this.highlightSize,
    this.onComplete,
    this.videoUrl,
    this.images = const [],
  });
}

/// Screen help content
class ScreenHelp {
  final String screenName;
  final String title;
  final String description;
  final List<FeatureExplanation> features;
  final List<String> tips;
  final List<TutorialStep> quickStart;

  const ScreenHelp({
    required this.screenName,
    required this.title,
    required this.description,
    this.features = const [],
    this.tips = const [],
    this.quickStart = const [],
  });
}

class FeatureExplanation {
  final String name;
  final String description;
  final IconData icon;
  final String howToUse;
  final List<String> examples;

  const FeatureExplanation({
    required this.name,
    required this.description,
    required this.icon,
    required this.howToUse,
    this.examples = const [],
  });
}
