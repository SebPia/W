import 'package:flutter/foundation.dart';

/// Code Snippets Library Service
///
/// MEGA FEATURE: Ready-to-use code snippets for common tasks!
///
/// Categories:
/// - Flutter Widgets
/// - Riverpod State Management
/// - HTTP/API Calls
/// - Database Operations
/// - Docker Commands
/// - Git Commands
/// - Terminal Scripts
/// - Common Algorithms
class CodeSnippetsLibraryService {
  static final CodeSnippetsLibraryService instance =
      CodeSnippetsLibraryService._();
  CodeSnippetsLibraryService._();

  final Map<String, List<CodeSnippet>> _snippets = {};

  void initialize() {
    _buildSnippetLibrary();
  }

  void _buildSnippetLibrary() {
    // Flutter Widgets
    _snippets['flutter'] = [
      CodeSnippet(
        id: 'flutter_listview',
        title: 'ListView Builder',
        description: 'Scrollable list with dynamic items',
        language: 'dart',
        category: 'flutter',
        tags: ['widget', 'list', 'scroll'],
        code: '''ListView.builder(
  itemCount: items.length,
  padding: const EdgeInsets.all(16),
  itemBuilder: (context, index) {
    final item = items[index];
    return Card(
      child: ListTile(
        title: Text(item.title),
        subtitle: Text(item.subtitle),
        onTap: () => _handleTap(item),
      ),
    );
  },
)''',
      ),
      CodeSnippet(
        id: 'flutter_form',
        title: 'Form with Validation',
        description: 'Complete form with TextFields and validation',
        language: 'dart',
        category: 'flutter',
        tags: ['form', 'validation', 'input'],
        code: '''Form(
  key: _formKey,
  child: Column(
    children: [
      TextFormField(
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'Email',
          border: OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter email';
          }
          if (!value.contains('@')) {
            return 'Invalid email';
          }
          return null;
        },
      ),
      const SizedBox(height: 16),
      ElevatedButton(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            _submitForm();
          }
        },
        child: const Text('Submit'),
      ),
    ],
  ),
)''',
      ),
      CodeSnippet(
        id: 'flutter_futurebuilder',
        title: 'FutureBuilder',
        description: 'Handle async data loading with loading/error states',
        language: 'dart',
        category: 'flutter',
        tags: ['async', 'loading', 'error'],
        code: '''FutureBuilder<DataType>(
  future: _fetchData(),
  builder: (context, snapshot) {
    if (snapshot.hasError) {
      return Center(
        child: Text('Error: \${snapshot.error}'),
      );
    }

    if (!snapshot.hasData) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final data = snapshot.data!;
    return ListView(
      children: data.map((item) => Text(item)).toList(),
    );
  },
)''',
      ),
      CodeSnippet(
        id: 'flutter_gridview',
        title: 'GridView Builder',
        description: 'Grid layout with dynamic items',
        language: 'dart',
        category: 'flutter',
        tags: ['grid', 'layout', 'responsive'],
        code: '''GridView.builder(
  padding: const EdgeInsets.all(16),
  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    childAspectRatio: 1.0,
    crossAxisSpacing: 16,
    mainAxisSpacing: 16,
  ),
  itemCount: items.length,
  itemBuilder: (context, index) {
    return Card(
      child: InkWell(
        onTap: () => _handleTap(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(items[index].icon, size: 48),
            const SizedBox(height: 8),
            Text(items[index].title),
          ],
        ),
      ),
    );
  },
)''',
      ),
    ];

    // Riverpod State Management
    _snippets['riverpod'] = [
      CodeSnippet(
        id: 'riverpod_provider',
        title: 'StateNotifier + Provider',
        description: 'Complete state management with Riverpod',
        language: 'dart',
        category: 'riverpod',
        tags: ['state', 'provider', 'notifier'],
        code: '''class CounterNotifier extends StateNotifier<int> {
  CounterNotifier() : super(0);

  void increment() => state++;
  void decrement() => state--;
  void reset() => state = 0;
}

final counterProvider = StateNotifierProvider<CounterNotifier, int>(
  (ref) => CounterNotifier(),
);

// Usage in widget:
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(counterProvider);
    
    return Column(
      children: [
        Text('Count: \$count'),
        ElevatedButton(
          onPressed: () => ref.read(counterProvider.notifier).increment(),
          child: const Text('Increment'),
        ),
      ],
    );
  }
}''',
      ),
      CodeSnippet(
        id: 'riverpod_futureProvider',
        title: 'FutureProvider',
        description: 'Async data provider with caching',
        language: 'dart',
        category: 'riverpod',
        tags: ['async', 'future', 'cache'],
        code:
            '''final dataProvider = FutureProvider.autoDispose<List<Item>>((ref) async {
  // Fetch data from API
  final response = await http.get(Uri.parse('https://api.example.com/data'));
  
  if (response.statusCode == 200) {
    final json = jsonDecode(response.body) as List;
    return json.map((item) => Item.fromJson(item)).toList();
  }
  
  throw Exception('Failed to load data');
});

// Usage:
Consumer(
  builder: (context, ref, child) {
    final dataAsync = ref.watch(dataProvider);
    
    return dataAsync.when(
      data: (data) => ListView(children: data.map((item) => Text(item.name)).toList()),
      loading: () => const CircularProgressIndicator(),
      error: (err, stack) => Text('Error: \$err'),
    );
  },
)''',
      ),
    ];

    // HTTP/API Calls
    _snippets['http'] = [
      CodeSnippet(
        id: 'http_get',
        title: 'HTTP GET Request',
        description: 'Fetch data from REST API',
        language: 'dart',
        category: 'http',
        tags: ['api', 'get', 'fetch'],
        code: '''Future<List<User>> fetchUsers() async {
  try {
    final response = await http.get(
      Uri.parse('https://api.example.com/users'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer \$token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> json = jsonDecode(response.body);
      return json.map((item) => User.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load users: \${response.statusCode}');
    }
  } catch (e) {
    throw Exception('Network error: \$e');
  }
}''',
      ),
      CodeSnippet(
        id: 'http_post',
        title: 'HTTP POST Request',
        description: 'Send data to REST API',
        language: 'dart',
        category: 'http',
        tags: ['api', 'post', 'create'],
        code: '''Future<User> createUser(Map<String, dynamic> userData) async {
  try {
    final response = await http.post(
      Uri.parse('https://api.example.com/users'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer \$token',
      },
      body: jsonEncode(userData),
    );

    if (response.statusCode == 201) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create user: \${response.statusCode}');
    }
  } catch (e) {
    throw Exception('Network error: \$e');
  }
}''',
      ),
    ];

    // Docker Commands
    _snippets['docker'] = [
      CodeSnippet(
        id: 'docker_compose',
        title: 'Docker Compose YAML',
        description: 'Complete docker-compose.yml template',
        language: 'yaml',
        category: 'docker',
        tags: ['compose', 'yaml', 'config'],
        code: '''version: '3.8'

services:
  app:
    build: .
    ports:
      - "8080:8080"
    environment:
      - NODE_ENV=production
    depends_on:
      - db
    volumes:
      - ./app:/app
    networks:
      - app-network

  db:
    image: mysql:8.0
    environment:
      MYSQL_ROOT_PASSWORD: root
      MYSQL_DATABASE: myapp
    volumes:
      - db-data:/var/lib/mysql
    ports:
      - "3306:3306"
    networks:
      - app-network

volumes:
  db-data:

networks:
  app-network:
    driver: bridge''',
      ),
      CodeSnippet(
        id: 'docker_cleanup',
        title: 'Docker Cleanup Script',
        description: 'Remove unused containers, images, and volumes',
        language: 'bash',
        category: 'docker',
        tags: ['cleanup', 'maintenance', 'script'],
        code: '''#!/bin/bash

# Stop all containers
docker stop \$(docker ps -aq)

# Remove all containers
docker rm \$(docker ps -aq)

# Remove unused images
docker image prune -af

# Remove unused volumes
docker volume prune -f

# Remove unused networks
docker network prune -f

# System-wide cleanup
docker system prune -af --volumes

echo "Docker cleanup completed!"''',
      ),
    ];

    // Git Commands
    _snippets['git'] = [
      CodeSnippet(
        id: 'git_workflow',
        title: 'Git Feature Branch Workflow',
        description: 'Complete workflow for feature development',
        language: 'bash',
        category: 'git',
        tags: ['workflow', 'branch', 'merge'],
        code: '''# Create and switch to feature branch
git checkout -b feature/my-feature

# Make changes and stage them
git add .

# Commit with message
git commit -m "feat: add new feature"

# Push to remote
git push -u origin feature/my-feature

# Update from main
git checkout main
git pull origin main
git checkout feature/my-feature
git merge main

# Or use rebase
git rebase main

# Squash commits before merge
git rebase -i HEAD~3

# Merge to main
git checkout main
git merge feature/my-feature
git push origin main

# Delete feature branch
git branch -d feature/my-feature
git push origin --delete feature/my-feature''',
      ),
      CodeSnippet(
        id: 'git_aliases',
        title: 'Git Aliases Config',
        description: 'Useful git aliases for faster workflow',
        language: 'bash',
        category: 'git',
        tags: ['config', 'aliases', 'productivity'],
        code: '''# Add to ~/.gitconfig

[alias]
  # Shortcuts
  st = status
  co = checkout
  br = branch
  ci = commit
  
  # Pretty log
  lg = log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit
  
  # Undo last commit
  undo = reset --soft HEAD^
  
  # Amend last commit
  amend = commit --amend --no-edit
  
  # Show changed files
  changed = diff --name-only
  
  # Stash with message
  stashm = stash push -m
  
  # Delete merged branches
  cleanup = "!git branch --merged | grep -v '\\*\\|main\\|master' | xargs -n 1 git branch -d"''',
      ),
    ];

    // Database Operations
    _snippets['database'] = [
      CodeSnippet(
        id: 'mysql_backup',
        title: 'MySQL Backup Script',
        description: 'Automated database backup with timestamp',
        language: 'bash',
        category: 'database',
        tags: ['mysql', 'backup', 'automation'],
        code: '''#!/bin/bash

# Configuration
DB_USER="root"
DB_PASS="password"
DB_NAME="myapp"
BACKUP_DIR="/backups/mysql"
DATE=\$(date +"%Y%m%d_%H%M%S")

# Create backup directory
mkdir -p \$BACKUP_DIR

# Dump database
mysqldump -u\$DB_USER -p\$DB_PASS \$DB_NAME | gzip > \$BACKUP_DIR/\${DB_NAME}_\${DATE}.sql.gz

# Delete backups older than 7 days
find \$BACKUP_DIR -name "*.sql.gz" -mtime +7 -delete

echo "Backup completed: \${DB_NAME}_\${DATE}.sql.gz"''',
      ),
      CodeSnippet(
        id: 'mysql_optimization',
        title: 'MySQL Query Optimization',
        description: 'Common optimization techniques',
        language: 'sql',
        category: 'database',
        tags: ['mysql', 'optimization', 'performance'],
        code: '''-- Add indexes for frequently queried columns
CREATE INDEX idx_user_email ON users(email);
CREATE INDEX idx_created_at ON posts(created_at);

-- Composite index for multiple columns
CREATE INDEX idx_user_status ON users(user_id, status);

-- Analyze slow queries
EXPLAIN SELECT * FROM users WHERE email = 'test@example.com';

-- Optimize table
OPTIMIZE TABLE users;

-- Show index usage
SHOW INDEX FROM users;

-- Remove unused indexes
DROP INDEX idx_old ON users;

-- Use covering indexes
SELECT id, name FROM users WHERE status = 'active';

-- Avoid SELECT *
SELECT id, name, email FROM users LIMIT 100;''',
      ),
    ];

    // Common Algorithms
    _snippets['algorithms'] = [
      CodeSnippet(
        id: 'binary_search',
        title: 'Binary Search',
        description: 'Efficient search in sorted array',
        language: 'dart',
        category: 'algorithms',
        tags: ['search', 'algorithm', 'optimization'],
        code: '''int binarySearch(List<int> arr, int target) {
  int left = 0;
  int right = arr.length - 1;

  while (left <= right) {
    int mid = left + (right - left) ~/ 2;

    if (arr[mid] == target) {
      return mid;
    }

    if (arr[mid] < target) {
      left = mid + 1;
    } else {
      right = mid - 1;
    }
  }

  return -1; // Not found
}

// Example usage:
final numbers = [1, 3, 5, 7, 9, 11, 13, 15];
final index = binarySearch(numbers, 7); // Returns 3''',
      ),
      CodeSnippet(
        id: 'debounce',
        title: 'Debounce Function',
        description: 'Delay execution until user stops typing',
        language: 'dart',
        category: 'algorithms',
        tags: ['debounce', 'optimization', 'performance'],
        code: '''import 'dart:async';

class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer({required this.delay});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void dispose() {
    _timer?.cancel();
  }
}

// Usage:
final debouncer = Debouncer(delay: Duration(milliseconds: 500));

TextField(
  onChanged: (value) {
    debouncer.run(() {
      // This runs only after user stops typing for 500ms
      _searchApi(value);
    });
  },
)''',
      ),
    ];
  }

  /// Get all snippets
  List<CodeSnippet> getAllSnippets() {
    return _snippets.values.expand((list) => list).toList();
  }

  /// Get snippets by category
  List<CodeSnippet> getByCategory(String category) {
    return _snippets[category] ?? [];
  }

  /// Search snippets
  List<CodeSnippet> search(String query) {
    final lowerQuery = query.toLowerCase();
    return getAllSnippets().where((snippet) {
      return snippet.title.toLowerCase().contains(lowerQuery) ||
          snippet.description.toLowerCase().contains(lowerQuery) ||
          snippet.tags.any((tag) => tag.toLowerCase().contains(lowerQuery)) ||
          snippet.code.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Get snippet by ID
  CodeSnippet? getById(String id) {
    for (final snippets in _snippets.values) {
      final snippet = snippets.firstWhere(
        (s) => s.id == id,
        orElse: () => CodeSnippet(
          id: '',
          title: '',
          description: '',
          language: '',
          category: '',
          tags: [],
          code: '',
        ),
      );
      if (snippet.id.isNotEmpty) return snippet;
    }
    return null;
  }

  /// Get all categories
  List<String> getCategories() {
    return _snippets.keys.toList();
  }

  /// Get all tags
  Set<String> getAllTags() {
    final tags = <String>{};
    for (final snippets in _snippets.values) {
      for (final snippet in snippets) {
        tags.addAll(snippet.tags);
      }
    }
    return tags;
  }
}

class CodeSnippet {
  final String id;
  final String title;
  final String description;
  final String language;
  final String category;
  final List<String> tags;
  final String code;
  final String? imports;
  final String? usage;

  CodeSnippet({
    required this.id,
    required this.title,
    required this.description,
    required this.language,
    required this.category,
    required this.tags,
    required this.code,
    this.imports,
    this.usage,
  });
}
