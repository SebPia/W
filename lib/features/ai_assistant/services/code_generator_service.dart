import 'package:flutter/foundation.dart';
import '../models/app_context.dart';

/// AI-Powered Code Generator Service
/// 
/// KILLER FEATURE: Generates Flutter/Dart code from natural language!
/// 
/// Examples:
/// - "Create a button that says Hello" -> Full widget code
/// - "Make a ListView with 10 items" -> ListView.builder code
/// - "Create a form with email and password" -> Complete form
/// - "Add navigation to settings page" -> Navigator code
/// - "Create a REST API client" -> HTTP client class
class CodeGeneratorService {
  static final CodeGeneratorService instance = CodeGeneratorService._();
  CodeGeneratorService._();

  /// Generate code from natural language description
  Future<CodeGenerationResult> generateCode(
    String description,
    AppContext? context,
  ) async {
    // Analyze what user wants
    final intent = _analyzeIntent(description);

    // Generate appropriate code
    switch (intent.type) {
      case CodeType.widget:
        return _generateWidget(description, intent);
      case CodeType.screen:
        return _generateScreen(description, intent);
      case CodeType.service:
        return _generateService(description, intent);
      case CodeType.model:
        return _generateModel(description, intent);
      case CodeType.api:
        return _generateAPI(description, intent);
      case CodeType.navigation:
        return _generateNavigation(description, intent);
      case CodeType.state:
        return _generateStateManagement(description, intent);
      case CodeType.animation:
        return _generateAnimation(description, intent);
      default:
        return _generateGeneric(description);
    }
  }

  CodeIntent _analyzeIntent(String description) {
    final lower = description.toLowerCase();

    // Widget patterns
    if (lower.contains('button') || lower.contains('przycisk')) {
      return CodeIntent(
        type: CodeType.widget,
        widgetType: 'button',
        properties: _extractProperties(description),
      );
    }
    if (lower.contains('list') || lower.contains('lista')) {
      return CodeIntent(
        type: CodeType.widget,
        widgetType: 'list',
        properties: _extractProperties(description),
      );
    }
    if (lower.contains('form') || lower.contains('formul')) {
      return CodeIntent(
        type: CodeType.widget,
        widgetType: 'form',
        properties: _extractProperties(description),
      );
    }
    if (lower.contains('card') || lower.contains('karta')) {
      return CodeIntent(
        type: CodeType.widget,
        widgetType: 'card',
        properties: _extractProperties(description),
      );
    }

    // Screen patterns
    if (lower.contains('screen') || lower.contains('ekran') || lower.contains('page')) {
      return CodeIntent(type: CodeType.screen, properties: _extractProperties(description));
    }

    // Service patterns
    if (lower.contains('service') || lower.contains('serwis') || lower.contains('api client')) {
      return CodeIntent(type: CodeType.service, properties: _extractProperties(description));
    }

    // Model patterns
    if (lower.contains('model') || lower.contains('class') || lower.contains('data')) {
      return CodeIntent(type: CodeType.model, properties: _extractProperties(description));
    }

    // Navigation patterns
    if (lower.contains('navigat') || lower.contains('nawiguj') || lower.contains('go to')) {
      return CodeIntent(type: CodeType.navigation, properties: _extractProperties(description));
    }

    // State management patterns
    if (lower.contains('state') || lower.contains('riverpod') || lower.contains('provider')) {
      return CodeIntent(type: CodeType.state, properties: _extractProperties(description));
    }

    // Animation patterns
    if (lower.contains('animat') || lower.contains('transition') || lower.contains('fade')) {
      return CodeIntent(type: CodeType.animation, properties: _extractProperties(description));
    }

    return CodeIntent(type: CodeType.generic, properties: {});
  }

  Map<String, dynamic> _extractProperties(String description) {
    final props = <String, dynamic>{};
    final lower = description.toLowerCase();

    // Extract common properties
    if (lower.contains('title')) {
      final match = RegExp(r'title[:\s]+["\'](.+?)["\']').firstMatch(description);
      props['title'] = match?.group(1) ?? 'Title';
    }

    if (lower.contains('color')) {
      if (lower.contains('blue')) props['color'] = 'Colors.blue';
      if (lower.contains('red')) props['color'] = 'Colors.red';
      if (lower.contains('green')) props['color'] = 'Colors.green';
      if (lower.contains('purple')) props['color'] = 'Colors.purple';
    }

    // Extract numbers
    final numberMatch = RegExp(r'(\d+)').firstMatch(description);
    if (numberMatch != null) {
      props['count'] = int.parse(numberMatch.group(1)!);
    }

    return props;
  }

  CodeGenerationResult _generateWidget(String description, CodeIntent intent) {
    switch (intent.widgetType) {
      case 'button':
        return _generateButton(intent);
      case 'list':
        return _generateList(intent);
      case 'form':
        return _generateForm(intent);
      case 'card':
        return _generateCard(intent);
      default:
        return _generateGenericWidget(intent);
    }
  }

  CodeGenerationResult _generateButton(CodeIntent intent) {
    final title = intent.properties['title'] ?? 'Click Me';
    final color = intent.properties['color'] ?? 'Colors.blue';

    final code = '''
ElevatedButton(
  onPressed: () {
    // TODO: Add your action here
    print('Button pressed!');
  },
  style: ElevatedButton.styleFrom(
    backgroundColor: $color,
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    ),
  ),
  child: Text(
    '$title',
    style: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
    ),
  ),
)''';

    return CodeGenerationResult(
      code: code,
      language: 'dart',
      description: 'Elevated button with custom styling',
      imports: ['package:flutter/material.dart'],
      usage: 'Use this widget anywhere in your widget tree',
    );
  }

  CodeGenerationResult _generateList(CodeIntent intent) {
    final count = intent.properties['count'] ?? 10;

    final code = '''
ListView.builder(
  itemCount: $count,
  padding: const EdgeInsets.all(16),
  itemBuilder: (context, index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue,
          child: Text('\${index + 1}'),
        ),
        title: Text('Item \${index + 1}'),
        subtitle: Text('This is item number \${index + 1}'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          // TODO: Handle item tap
          print('Tapped item \${index + 1}');
        },
      ),
    );
  },
)''';

    return CodeGenerationResult(
      code: code,
      language: 'dart',
      description: 'ListView with $count items',
      imports: ['package:flutter/material.dart'],
      usage: 'Place this widget in your Scaffold body',
    );
  }

  CodeGenerationResult _generateForm(CodeIntent intent) {
    final code = '''
class MyFormWidget extends StatefulWidget {
  const MyFormWidget({super.key});

  @override
  State<MyFormWidget> createState() => _MyFormWidgetState();
}

class _MyFormWidgetState extends State<MyFormWidget> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final email = _emailController.text;
      final password = _passwordController.text;
      
      // TODO: Add your form submission logic
      print('Email: \$email');
      print('Password: \$password');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'Enter your email',
              prefixIcon: Icon(Icons.email),
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your email';
              }
              if (!value.contains('@')) {
                return 'Please enter a valid email';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            decoration: const InputDecoration(
              labelText: 'Password',
              hintText: 'Enter your password',
              prefixIcon: Icon(Icons.lock),
              border: OutlineInputBorder(),
            ),
            obscureText: true,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your password';
              }
              if (value.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _submitForm,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text(
              'Submit',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}''';

    return CodeGenerationResult(
      code: code,
      language: 'dart',
      description: 'Complete form with email and password fields',
      imports: ['package:flutter/material.dart'],
      usage: 'Use MyFormWidget() in your screen',
    );
  }

  CodeGenerationResult _generateCard(CodeIntent intent) {
    final title = intent.properties['title'] ?? 'Card Title';

    final code = '''
Card(
  elevation: 4,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  ),
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'This is a card with some content. You can customize it as needed.',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () {
                // TODO: Add action
              },
              child: const Text('CANCEL'),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                // TODO: Add action
              },
              child: const Text('OK'),
            ),
          ],
        ),
      ],
    ),
  ),
)''';

    return CodeGenerationResult(
      code: code,
      language: 'dart',
      description: 'Material card with title and actions',
      imports: ['package:flutter/material.dart'],
      usage: 'Add this card to your layout',
    );
  }

  CodeGenerationResult _generateScreen(String description, CodeIntent intent) {
    final code = '''
class MyScreen extends StatelessWidget {
  const MyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Screen'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // TODO: Handle settings
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle,
              size: 64,
              color: Colors.green,
            ),
            const SizedBox(height: 16),
            const Text(
              'Welcome to My Screen!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'This is a generated screen template',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Add FAB action
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}''';

    return CodeGenerationResult(
      code: code,
      language: 'dart',
      description: 'Complete screen with AppBar and body',
      imports: ['package:flutter/material.dart'],
      usage: 'Navigate to this screen with Navigator.push()',
    );
  }

  CodeGenerationResult _generateService(String description, CodeIntent intent) {
    final code = '''
class MyService {
  static final MyService instance = MyService._();
  MyService._();

  // Service state
  bool _isInitialized = false;

  /// Initialize the service
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    // TODO: Add initialization logic
    await Future.delayed(const Duration(milliseconds: 100));
    _isInitialized = true;
    
    debugPrint('[MyService] Initialized');
  }

  /// Example method
  Future<String> fetchData() async {
    if (!_isInitialized) {
      throw Exception('Service not initialized');
    }

    // TODO: Add your logic here
    await Future.delayed(const Duration(seconds: 1));
    return 'Data fetched successfully!';
  }

  /// Dispose resources
  void dispose() {
    _isInitialized = false;
    debugPrint('[MyService] Disposed');
  }
}''';

    return CodeGenerationResult(
      code: code,
      language: 'dart',
      description: 'Service class with singleton pattern',
      imports: ['package:flutter/foundation.dart'],
      usage: 'Use MyService.instance to access the service',
    );
  }

  CodeGenerationResult _generateModel(String description, CodeIntent intent) {
    final code = '''
class MyModel {
  final String id;
  final String name;
  final String description;
  final DateTime createdAt;

  const MyModel({
    required this.id,
    required this.name,
    required this.description,
    required this.createdAt,
  });

  /// Create from JSON
  factory MyModel.fromJson(Map<String, dynamic> json) {
    return MyModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Create a copy with modified fields
  MyModel copyWith({
    String? id,
    String? name,
    String? description,
    DateTime? createdAt,
  }) {
    return MyModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}''';

    return CodeGenerationResult(
      code: code,
      language: 'dart',
      description: 'Data model with JSON serialization',
      imports: [],
      usage: 'Use this model for data structures',
    );
  }

  CodeGenerationResult _generateAPI(String description, CodeIntent intent) {
    final code = '''
import 'package:http/http.dart' as http;
import 'dart:convert';

class APIClient {
  static final APIClient instance = APIClient._();
  APIClient._();

  final String baseUrl = 'https://api.example.com';
  final Map<String, String> _headers = {
    'Content-Type': 'application/json',
  };

  /// GET request
  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await http.get(
        Uri.parse('\$baseUrl\$endpoint'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load data: \${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: \$e');
    }
  }

  /// POST request
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('\$baseUrl\$endpoint'),
        headers: _headers,
        body: json.encode(data),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to post data: \${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: \$e');
    }
  }

  /// PUT request
  Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('\$baseUrl\$endpoint'),
        headers: _headers,
        body: json.encode(data),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to update data: \${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: \$e');
    }
  }

  /// DELETE request
  Future<void> delete(String endpoint) async {
    try {
      final response = await http.delete(
        Uri.parse('\$baseUrl\$endpoint'),
        headers: _headers,
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete: \${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: \$e');
    }
  }
}''';

    return CodeGenerationResult(
      code: code,
      language: 'dart',
      description: 'Complete REST API client with HTTP methods',
      imports: ['package:http/http.dart', 'dart:convert'],
      usage: 'Use APIClient.instance to make requests',
    );
  }

  CodeGenerationResult _generateNavigation(String description, CodeIntent intent) {
    final code = '''
// Simple navigation
Navigator.of(context).push(
  MaterialPageRoute(
    builder: (context) => const SettingsScreen(),
  ),
);

// Navigation with data
Navigator.of(context).push(
  MaterialPageRoute(
    builder: (context) => DetailScreen(
      id: '123',
      title: 'My Detail',
    ),
  ),
);

// Named route navigation
Navigator.of(context).pushNamed(
  '/settings',
  arguments: {'user_id': '123'},
);

// Replace current screen
Navigator.of(context).pushReplacement(
  MaterialPageRoute(
    builder: (context) => const HomeScreen(),
  ),
);

// Pop back
Navigator.of(context).pop();

// Pop with result
Navigator.of(context).pop('result_data');''';

    return CodeGenerationResult(
      code: code,
      language: 'dart',
      description: 'Navigation examples',
      imports: ['package:flutter/material.dart'],
      usage: 'Use these navigation patterns in your app',
    );
  }

  CodeGenerationResult _generateStateManagement(String description, CodeIntent intent) {
    final code = '''
import 'package:flutter_riverpod/flutter_riverpod.dart';

// State Notifier
class CounterNotifier extends StateNotifier<int> {
  CounterNotifier() : super(0);

  void increment() => state++;
  void decrement() => state--;
  void reset() => state = 0;
}

// Provider
final counterProvider = StateNotifierProvider<CounterNotifier, int>(
  (ref) => CounterNotifier(),
);

// Usage in widget
class MyWidget extends ConsumerWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(counterProvider);
    
    return Column(
      children: [
        Text('Count: \$count'),
        ElevatedButton(
          onPressed: () {
            ref.read(counterProvider.notifier).increment();
          },
          child: const Text('Increment'),
        ),
      ],
    );
  }
}''';

    return CodeGenerationResult(
      code: code,
      language: 'dart',
      description: 'Riverpod state management example',
      imports: ['package:flutter_riverpod/flutter_riverpod.dart'],
      usage: 'Use this pattern for state management',
    );
  }

  CodeGenerationResult _generateAnimation(String description, CodeIntent intent) {
    final code = '''
class AnimatedWidget extends StatefulWidget {
  const AnimatedWidget({super.key});

  @override
  State<AnimatedWidget> createState() => _AnimatedWidgetState();
}

class _AnimatedWidgetState extends State<AnimatedWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: ScaleTransition(
        scale: _animation,
        child: Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            color: Colors.blue,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: Text(
              'Animated!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}''';

    return CodeGenerationResult(
      code: code,
      language: 'dart',
      description: 'Fade and scale animation',
      imports: ['package:flutter/material.dart'],
      usage: 'Use AnimatedWidget() in your screen',
    );
  }

  CodeGenerationResult _generateGenericWidget(CodeIntent intent) {
    final code = '''
class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: const Text('My Widget'),
    );
  }
}''';

    return CodeGenerationResult(
      code: code,
      language: 'dart',
      description: 'Generic widget template',
      imports: ['package:flutter/material.dart'],
      usage: 'Customize this widget as needed',
    );
  }

  CodeGenerationResult _generateGeneric(String description) {
    final code = '''
// Generated code based on: $description
// TODO: Implement your logic here

void myFunction() {
  // Add your code here
}''';

    return CodeGenerationResult(
      code: code,
      language: 'dart',
      description: 'Generic code template',
      imports: [],
      usage: 'Customize this code as needed',
    );
  }
}

class CodeGenerationResult {
  final String code;
  final String language;
  final String description;
  final List<String> imports;
  final String usage;

  CodeGenerationResult({
    required this.code,
    required this.language,
    required this.description,
    required this.imports,
    required this.usage,
  });
}

class CodeIntent {
  final CodeType type;
  final String? widgetType;
  final Map<String, dynamic> properties;

  CodeIntent({
    required this.type,
    this.widgetType,
    required this.properties,
  });
}

enum CodeType {
  widget,
  screen,
  service,
  model,
  api,
  navigation,
  state,
  animation,
  generic,
}
