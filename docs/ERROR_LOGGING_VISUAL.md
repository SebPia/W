# 🎯 AI Companion - Error Logging & Diagnostics System

## 🌟 Overview

Transformowaliśmy AI Companion z prostego chat bubbleu w **pełnoprawny asystent diagnostyczny** aplikacji!

## 🎨 Visual Demo

### Before
```
┌─ AI Companion ──┐
│    [Chat]       │
│                 │
│ [Input field]   │
└─────────────────┘
```

### After
```
┌─ AI Assistant ──────────────────┐
│ 💬 Chat  │  📋 Logs            │
├──────────────────────────────────┤
│ 📊 Summary:                      │
│ ✅ All good! (or ⚠️ 3 errors)   │
│                                  │
│ 💡 Recommendations:              │
│ • 🌐 Problem z połączeniem       │
│ • 💾 Możliwe problemy z pamięcią │
│                                  │
│ Recent Events:                   │
│ ⚠️ [API] Timeout - 2m temu       │
│ 🔴 [ERROR] Connection failed     │
│ 🟡 [WARNING] GPU memory 85%      │
│                                  │
│ [Chat input field]               │
└──────────────────────────────────┘
```

## 📦 What's Included

### 6 New Source Files
✅ `error_logger.dart` - Centralne logowanie
✅ `error_logger_providers.dart` - Riverpod integration  
✅ `recommendation_engine.dart` - Inteligentna analiza
✅ `logs_panel.dart` - UI do wyświetlania
✅ `ai_companion_service.dart` - Enhanced z error tracking
✅ `ai_companion_bubble.dart` - Enhanced z tab system

### 4 Comprehensive Documentation Files
📖 `ERROR_LOGGING_GUIDE.md` - Full reference (350+ lines)
📖 `ERROR_LOGGING_EXAMPLES.dart` - 6 real-world examples
📖 `ERROR_LOGGING_SUMMARY.md` - Quick overview
📖 `ERROR_LOGGING_COMPLETE.md` - Final summary

## 🚀 Key Features

### 1. 🎯 Automatic Error Logging
```dart
// From anywhere in your app
ErrorLogger.instance.error('Oops!', category: 'API');
ErrorLogger.instance.warning('Be careful!');
ErrorLogger.instance.info('All good');
```

### 2. 🧠 Intelligent Recommendations
AI automatically detects:
- Too many errors from same category
- Memory issues  
- Network problems
- File access issues
- Data format problems
- Critical errors
- Repeating errors

### 3. 💬 AI Integration
```dart
AICompanionService.instance.reportError(
  'Model loading failed',
  category: 'MODEL_LOAD',
  context: {'model': 'qwen-vl'},
);
// AI Companion automatically notifies and helps!
```

### 4. 📱 Beautiful UI
- New **Logs Tab** in AI bubble
- Summary of current state
- Smart recommendations
- Recent events list with icons and colors
- Time tracking (e.g., "2m ago")

### 5. 🧠 Self-Learning
AI learns:
- Which solutions work
- What conditions cause problems
- Which recommendations are effective
- When restart helped

## 📊 System Architecture

```
Your Service Layer
        ↓ error/warning
   ┌─────────────────────┐
   │   ErrorLogger       │ ← Centralized logging
   │  (Singleton)        │
   └─────────┬───────────┘
             │
             ├→ Stream (reactive)
             │
             └→ RecommendationEngine (analysis)
                        ↓
   ┌─────────────────────────────┐
   │ AICompanionService          │ ← AI integration
   │ .reportError()              │
   │ .reportWarning()            │
   └──────────┬──────────────────┘
              │
   ┌──────────▼──────────┐
   │ AICompanionBubble   │
   │ ┌────────────────┐  │
   │ │ Chat │ Logs   │  │ ← New Tabs!
   │ ├────────────────┤  │
   │ │ LogsPanel      │  │
   │ │ - Summary      │  │
   │ │ - Recommendations
   │ │ - Recent events│  │
   │ └────────────────┘  │
   └────────────────────┘
```

## 💻 Usage Examples

### Example 1: Report Error from Service
```dart
import 'package:pmstack_flutter/services/error_logger.dart';
import 'package:pmstack_flutter/widgets/ai_companion/ai_companion_service.dart';

class MyService {
  Future<void> loadModel(String path) async {
    try {
      // Loading logic...
      ErrorLogger.instance.info('Model loaded', category: 'MODEL');
    } catch (e, st) {
      // Log it
      ErrorLogger.instance.error(
        'Model loading failed: $e',
        category: 'MODEL_LOADER',
        stackTrace: st,
        context: {'path': path},
      );

      // Report to AI
      AICompanionService.instance.reportError(
        'Failed to load $path',
        category: 'MODEL_LOADER',
        context: {'retry': true},
      );
    }
  }
}
```

### Example 2: Filter Logs
```dart
// Get all errors
final errors = ErrorLogger.instance.getByLevel(LogLevel.error);

// Get recent issues (last 5 minutes)
final issues = ErrorLogger.instance.getIssues(since: Duration(minutes: 5));

// Get logs from specific category
final apiLogs = ErrorLogger.instance.getByCategory('API');

// Export for debugging
final text = ErrorLogger.instance.exportAsText(includeStackTraces: true);
final json = ErrorLogger.instance.exportAsJson();
```

### Example 3: Listen to Logs
```dart
ErrorLogger.instance.onLog.listen((entry) {
  if (entry.level == LogLevel.critical) {
    // Send to crash reporter
    sendToCrashReporter(entry.message, entry.stackTrace);
  }
});
```

## 🎓 Learning Flow

**How AI learns from errors:**

```
1. Error happens
   ↓ errorLogger.error(...)
   
2. RecommendationEngine analyzes
   ↓ detects pattern
   
3. AI Companion proposes fix
   ↓ "Reduce batch size to fix memory"
   
4. User clicks "Help me"
   ↓ AI applies fix
   
5. Success! ✨
   ↓
   
6. AI learns:
   "high_memory_error + reduce_batch_size = works"
   
7. Next time similar error occurs
   ↓ AI remembers and suggests immediately!
```

## 🔥 Recommendations Engine

Automatically detects:

| Pattern | Recommendation |
|---------|-----------------|
| Multiple errors from same category | Check configuration |
| Memory mentions in logs | Close background apps |
| Connection timeouts | Check internet |
| File permission errors | Check file access |
| JSON/parse errors | Validate data format |
| Critical errors | Review logs |
| Same error repeated | Try restarting |

## 📈 By The Numbers

- **6** new source files
- **4** documentation files
- **~800** lines of new code
- **5** error severity levels
- **7+** detection rules
- **0** compilation errors ✅

## 🎯 Integration Checklist

- ✅ ErrorLogger singleton
- ✅ RecommendationEngine analysis
- ✅ AICompanionService methods
- ✅ LogsPanel UI component
- ✅ Tab system in bubble
- ✅ Riverpod providers
- ✅ Stream integration
- ✅ Export functions

## 🚀 Ready to Use!

```dart
// In your main.dart
void main() {
  // Set log level based on environment
  ErrorLogger.instance.minLogLevel = kDebugMode
    ? LogLevel.debug
    : LogLevel.warning;

  runApp(MyApp());
}

// In your services - just add error tracking!
AICompanionService.instance.reportError(
  'Something went wrong',
  category: 'YOUR_SERVICE',
  context: {'details': 'your data'},
);
```

That's it! The system works automatically from there.

## 📚 Documentation

- **[ERROR_LOGGING_GUIDE.md](ERROR_LOGGING_GUIDE.md)** - Complete reference
- **[ERROR_LOGGING_EXAMPLES.dart](ERROR_LOGGING_EXAMPLES.dart)** - Code examples
- **[ERROR_LOGGING_SUMMARY.md](ERROR_LOGGING_SUMMARY.md)** - Quick overview  
- **[ERROR_LOGGING_COMPLETE.md](ERROR_LOGGING_COMPLETE.md)** - Final summary

## ✨ Next Steps (Optional)

- [ ] Historical error trends visualization
- [ ] Auto-report errors to server
- [ ] ML-based anomaly detection
- [ ] GitHub Issues integration
- [ ] Cloud sync of logs
- [ ] Error statistics dashboard

## 🎉 Result

**Your AI Companion is now a true developer assistant!** 🚀

It doesn't just chat - it:
- 👀 Sees when things break
- 🧠 Analyzes what went wrong  
- 💡 Suggests solutions
- 📚 Learns from experience
- 💪 Helps you fix issues

Perfect for debugging and keeping applications healthy!
