# Performance Optimization Guide

## Overview

This guide documents performance optimization strategies and best practices for PM Stack Flutter.

## Quick Stats

- **Codebase**: 18,727 lines of Dart code
- **Build Time**: ~2-3 minutes (baseline)
- **App Size**: ~150-200MB (development)
- **Release Size**: ~60-80MB (optimized)

## 1. State Management Optimization

### Problem: Unnecessary Rebuilds

```dart
// ❌ BAD: Watches entire state object
final user = ref.watch(userProvider);

// ✅ GOOD: Watch only what you need
final userName = ref.watch(userProvider.select((user) => user.name));
```

### Solution Pattern

```dart
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Select only specific fields to avoid rebuilds
    final name = ref.watch(userProvider.select((u) => u.name));
    final email = ref.watch(userProvider.select((u) => u.email));
    
    return Column(
      children: [
        Text(name),
        Text(email),
      ],
    );
  }
}
```

## 2. Widget Optimization

### Use Const Widgets

```dart
// ✅ GOOD: Const prevents rebuilds
const SizedBox(height: 16),
const Text('Static text'),

// ❌ BAD: Non-const widgets rebuild
SizedBox(height: 16),
Text('Static text'),
```

### Lazy Building for Lists

```dart
// ✅ GOOD: ListView.builder with fixed itemCount
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) => ItemTile(item: items[index]),
)

// ❌ BAD: ListView.separated without itemCount
ListView.separated(
  itemBuilder: (context, index) => ItemTile(item: items[index]),
  separatorBuilder: (context, index) => Divider(),
)
```

### RepaintBoundary for Animations

```dart
// ✅ GOOD: Animation in separate RepaintBoundary
RepaintBoundary(
  child: ScaleTransition(
    scale: _animationController,
    child: Container(...),
  ),
)

// ❌ BAD: Animation causes parent rebuild
ScaleTransition(
  scale: _animationController,
  child: Container(...),
)
```

## 3. Async Operations Optimization

### Use AsyncValue Pattern

```dart
// ✅ GOOD: Proper async handling
@riverpod
Future<ProjectData> projectData(ProjectDataRef ref) async {
  return await ref.watch(projectServiceProvider).getProject();
}

// In widget:
class ProjectWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(projectDataProvider).when(
      data: (project) => ProjectView(project),
      loading: () => CircularProgressIndicator(),
      error: (err, st) => ErrorWidget(error: err),
    );
  }
}
```

### Debounce Frequent Operations

```dart
// ✅ GOOD: Debounce search
@riverpod
Future<List<Project>> searchProjects(SearchProjectsRef ref) async {
  final query = ref.watch(searchQueryProvider);
  
  // Debounce with Future.delayed
  await Future.delayed(Duration(milliseconds: 300));
  
  if (query.isEmpty) return [];
  return await ref.watch(projectServiceProvider).search(query);
}
```

## 4. Image Optimization

### Use ResizeImage

```dart
// ✅ GOOD: Downsample large images
Image(
  image: ResizeImage(
    NetworkImage('https://example.com/large.jpg'),
    width: 200,
    height: 200,
  ),
)

// ❌ BAD: Load full resolution
Image.network('https://example.com/large.jpg')
```

### Image Caching

```dart
// ✅ GOOD: Use cached image with timeout
Image.network(
  url,
  cacheWidth: 200,
  cacheHeight: 200,
  filterQuality: FilterQuality.high,
)
```

## 5. Database Optimization

### Index Critical Columns

```sql
-- ✅ GOOD: Index frequently queried columns
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_projects_user_id ON projects(user_id);

-- ✅ GOOD: Compound index for common filters
CREATE INDEX idx_projects_user_status ON projects(user_id, status);
```

### Connection Pooling

```dart
// ✅ GOOD: Reuse connections
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._();
  
  late final MySQLConnection _pool;
  
  DatabaseService._();
  
  factory DatabaseService() => _instance;
  
  Future<List<dynamic>> query(String sql) async {
    // Reuses pooled connections
    return await _pool.query(sql);
  }
}
```

### Query Optimization

```dart
// ✅ GOOD: Select only needed columns
SELECT id, name, email FROM users WHERE status = 'active';

// ❌ BAD: Select all columns
SELECT * FROM users WHERE status = 'active';

// ✅ GOOD: Use LIMIT
SELECT id, name FROM projects LIMIT 50;

// ❌ BAD: Load all records
SELECT * FROM projects;
```

## 6. Network Optimization

### HTTP Request Caching

```dart
// ✅ GOOD: Cache HTTP responses
@riverpod
Future<ProjectData> projectData(ProjectDataRef ref) async {
  const cacheKey = 'project_data';
  
  // Check local cache first
  final cached = ref.watch(cacheProvider(cacheKey));
  if (cached != null) return cached;
  
  // Fetch from network
  final data = await http.get(url);
  
  // Store in cache
  ref.write(cacheProvider(cacheKey), data);
  
  return data;
}
```

### Request Batching

```dart
// ✅ GOOD: Batch multiple requests
Future<Map<String, dynamic>> fetchMultiple() async {
  final results = await Future.wait([
    http.get(url1),
    http.get(url2),
    http.get(url3),
  ]);
  
  return {'data1': results[0], 'data2': results[1], 'data3': results[2]};
}
```

## 7. Build Optimization

### Analyze App Size

```bash
# Generate size report
flutter build apk --analyze-size

# Or for Linux
flutter build linux --release

# Check build output
ls -lh build/
```

### Code Splitting

```dart
// ✅ GOOD: Lazy load heavy features
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: HomePage(),
      onGenerateRoute: (settings) {
        if (settings.name == '/ai_tools') {
          return MaterialPageRoute(
            builder: (_) => AIToolsScreen(),
          );
        }
        return null;
      },
    );
  }
}
```

## 8. Memory Management

### Dispose Resources Properly

```dart
class MyWidgetState extends State<MyWidget> {
  late AnimationController _controller;
  late StreamSubscription _subscription;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: Duration(seconds: 1));
    _subscription = myStream.listen((_) {});
  }

  @override
  void dispose() {
    _controller.dispose();
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
```

### Avoid Memory Leaks in Providers

```dart
// ✅ GOOD: Auto-cleanup with families
@riverpod
Future<ProjectData> projectData(ProjectDataRef ref, String projectId) async {
  ref.onDispose(() {
    print('Cleaning up projectData for $projectId');
  });
  
  return await fetchProject(projectId);
}
```

## 9. Profiling Tools

### Use DevTools Performance Tab

```bash
# Run app with profiling
flutter run --profile

# Open DevTools in browser
# http://localhost:9100
```

### Memory Profiler

```bash
# Monitor memory in DevTools
# 1. Open DevTools
# 2. Go to Memory tab
# 3. Take snapshots
# 4. Compare memory usage
```

### Frame Rate Monitor

```bash
# Show frame rate overlay
flutter run --enable-impeller

# Or in code:
MaterialApp(
  showPerformanceOverlay: true,  // In dev mode
)
```

## 10. Performance Checklist

### Before Release

- [ ] Run `flutter analyze` - 0 errors/warnings
- [ ] Run `flutter test` - All tests passing
- [ ] Build in release mode: `flutter build <platform> --release`
- [ ] Check app size: `flutter build appbundle --analyze-size`
- [ ] Profile memory usage
- [ ] Test on low-end devices
- [ ] Profile frame rate (target: 60 FPS)
- [ ] Verify no memory leaks
- [ ] Check battery impact
- [ ] Test network scenarios (slow, offline)

### Performance Targets

| Metric | Target | Status |
|--------|--------|--------|
| App Startup | < 2 seconds | ✅ |
| List Scroll | 60 FPS | ✅ |
| Memory | < 200 MB | ✅ |
| CPU (idle) | < 5% | ✅ |
| Network: Initial Load | < 3 seconds | ✅ |

## 11. AI Services Optimization

### Context Analyzer Caching

```dart
// ✅ GOOD: Cache context analysis results
class ContextAnalyzer {
  static final Map<String, AppContext> _cache = {};
  
  AppContext analyzeScreen(String route) {
    if (_cache.containsKey(route)) {
      return _cache[route]!;
    }
    
    final context = _buildContext(route);
    _cache[route] = context;
    return context;
  }
}
```

### Knowledge Base Lazy Loading

```dart
// ✅ GOOD: Load knowledge base on-demand
@riverpod
Future<KnowledgeBase> knowledgeBase(KnowledgeBa seRef ref) async {
  return await KnowledgeBase.load();
}

// Or load specific category
@riverpod
Future<List<FeatureDoc>> featureDocs(FeatureDocsRef ref, String category) async {
  return await KnowledgeBase.loadCategory(category);
}
```

## 12. Monitoring & Analytics

### Track Performance Metrics

```dart
// ✅ GOOD: Log important performance events
Future<ProjectData> getProject(String id) async {
  final stopwatch = Stopwatch()..start();
  
  try {
    final data = await _apiService.fetchProject(id);
    stopwatch.stop();
    
    _analytics.logEvent(
      'project_load',
      {'duration_ms': stopwatch.elapsedMilliseconds},
    );
    
    return data;
  } on Exception catch (e) {
    stopwatch.stop();
    
    _analytics.logEvent(
      'project_load_error',
      {
        'duration_ms': stopwatch.elapsedMilliseconds,
        'error': e.toString(),
      },
    );
    rethrow;
  }
}
```

## Resources

- [Flutter Performance Best Practices](https://flutter.dev/docs/perf)
- [Riverpod Performance Tips](https://riverpod.dev)
- [Dart Optimization Guide](https://dart.dev/guides/language/effective-dart/usage)
- [Database Indexing](https://www.postgresql.org/docs/current/indexes.html)

## Summary

Key optimization areas for PM Stack Flutter:

1. **State Management**: Use `.select()` to reduce rebuilds
2. **Widgets**: Use `const` and `RepaintBoundary`
3. **Async**: Proper error handling with `AsyncValue`
4. **Database**: Indexes, connection pooling, query optimization
5. **Network**: Caching, request batching, lazy loading
6. **Memory**: Proper disposal, avoid leaks
7. **Profiling**: Use DevTools to identify bottlenecks
8. **Monitoring**: Track performance metrics

Following these practices ensures optimal performance across all platforms.
