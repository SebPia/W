import 'package:flutter/foundation.dart';
import '../models/app_context.dart';

/// Advanced AI Chat Service with conversation history and context
class AIChatService {
  static final AIChatService instance = AIChatService._();
  AIChatService._();

  final List<ChatMessage> _conversationHistory = [];
  final List<String> _quickReplies = [];

  List<ChatMessage> get conversationHistory => List.unmodifiable(_conversationHistory);
  List<String> get quickReplies => List.unmodifiable(_quickReplies);

  /// Process user message and generate AI response
  Future<ChatMessage> processMessage(String userMessage, AppContext? context) async {
    // Add user message to history
    final userMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: userMessage,
      sender: MessageSender.user,
      timestamp: DateTime.now(),
    );
    _conversationHistory.add(userMsg);

    // Simulate AI thinking
    await Future.delayed(const Duration(milliseconds: 500));

    // Generate response based on context and message
    final response = _generateResponse(userMessage, context);
    
    final aiMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: response.content,
      sender: MessageSender.ai,
      timestamp: DateTime.now(),
      suggestions: response.suggestions,
      codeSnippets: response.codeSnippets,
      relatedCommands: response.relatedCommands,
    );
    _conversationHistory.add(aiMsg);

    // Update quick replies
    _updateQuickReplies(context);

    return aiMsg;
  }

  AIResponse _generateResponse(String message, AppContext? context) {
    final lowerMessage = message.toLowerCase();

    // Advanced pattern matching with context awareness
    if (lowerMessage.contains('projekt') || lowerMessage.contains('project')) {
      return _handleProjectQuery(lowerMessage, context);
    }

    if (lowerMessage.contains('docker') || lowerMessage.contains('kontener')) {
      return _handleDockerQuery(lowerMessage, context);
    }

    if (lowerMessage.contains('terminal') || lowerMessage.contains('komenda')) {
      return _handleTerminalQuery(lowerMessage, context);
    }

    if (lowerMessage.contains('błąd') || lowerMessage.contains('error') || lowerMessage.contains('problem')) {
      return _handleErrorQuery(lowerMessage, context);
    }

    if (lowerMessage.contains('optymalizacja') || lowerMessage.contains('performance') || lowerMessage.contains('wydajność')) {
      return _handlePerformanceQuery(lowerMessage, context);
    }

    if (lowerMessage.contains('security') || lowerMessage.contains('bezpieczeństwo')) {
      return _handleSecurityQuery(lowerMessage, context);
    }

    if (lowerMessage.contains('deploy') || lowerMessage.contains('wdrożenie') || lowerMessage.contains('ci/cd')) {
      return _handleDeploymentQuery(lowerMessage, context);
    }

    if (lowerMessage.contains('git') || lowerMessage.contains('version')) {
      return _handleGitQuery(lowerMessage, context);
    }

    if (lowerMessage.contains('baza') || lowerMessage.contains('database') || lowerMessage.contains('sql')) {
      return _handleDatabaseQuery(lowerMessage, context);
    }

    // Default response with context awareness
    return AIResponse(
      content: _getContextualGreeting(context),
      suggestions: _getContextualSuggestions(context),
    );
  }

  AIResponse _handleProjectQuery(String message, AppContext? context) {
    if (message.contains('stworz') || message.contains('create') || message.contains('nowy')) {
      return AIResponse(
        content: '''🚀 Tworzenie nowego projektu - krok po kroku:

1️⃣ **Wybierz typ projektu**:
   • WordPress - Blog, strona firmowa, sklep (WooCommerce)
   • Laravel - REST API, backend aplikacji
   • React - Single Page Application, dashboard
   • Vue.js - Progressive Web App
   • Node.js - Serwer, mikrousługi
   • Python Django - Kompleksowa aplikacja webowa

2️⃣ **Konfiguracja**:
   • Nazwa projektu (bez spacji, np. moj-blog)
   • Port (automatyczny lub własny)
   • Wersja PHP/Node (wybierz z listy)
   • Baza danych (MySQL, PostgreSQL, MongoDB)

3️⃣ **Docker automatycznie**:
   • Utworzy kontenery
   • Skonfiguruje środowisko
   • Zainstaluje zależności
   • Uruchomi serwis

💡 **Pro tip**: Użyj szablonów! Mam gotowe konfiguracje dla popularnych stacków.''',
        suggestions: [
          'Pokaż dostępne szablony',
          'WordPress z WooCommerce',
          'Laravel REST API',
          'MERN Stack (MongoDB + Express + React + Node)',
        ],
        relatedCommands: ['Ctrl+N - Nowy projekt', 'Ctrl+T - Szablony'],
      );
    }

    if (message.contains('błąd') || message.contains('nie działa') || message.contains('problem')) {
      return AIResponse(
        content: '''🔧 Debugowanie projektu - checklist:

**Podstawowe sprawdzenia**:
✓ Czy kontenery Docker działają? → `docker ps`
✓ Czy port nie jest zajęty? → `netstat -tulpn | grep :PORT`
✓ Czy pliki .env są poprawne?
✓ Czy baza danych jest dostępna?

**Częste problemy**:

1. **Port zajęty**:
   ```bash
   # Znajdź proces na porcie
   sudo lsof -i :3000
   # Zabij proces
   kill -9 PID
   ```

2. **Brak połączenia z bazą**:
   • Sprawdź credentials w .env
   • Restart kontenera MySQL: `docker restart mysql-container`
   • Check logs: `docker logs mysql-container`

3. **Błędy zależności**:
   ```bash
   # Reinstall dependencies
   docker exec -it container-name composer install
   # lub
   docker exec -it container-name npm install
   ```

**Zaawansowane**:
• Sprawdź logi: Kliknij projekt → View Logs
• Wejdź do kontenera: `docker exec -it container bash`
• Sprawdź network: `docker network inspect pmstack`''',
        codeSnippets: [
          CodeSnippet(
            language: 'bash',
            code: 'docker logs -f container-name --tail 100',
            description: 'Podgląd logów w czasie rzeczywistym',
          ),
        ],
      );
    }

    return AIResponse(
      content: 'Twoje projekty to serce PM Stack! Mogę pomóc w tworzeniu, zarządzaniu, debugowaniu i optymalizacji. Co Cię interesuje?',
      suggestions: ['Jak stworzyć projekt?', 'Problem z projektem', 'Optymalizacja projektu'],
    );
  }

  AIResponse _handleDockerQuery(String message, AppContext? context) {
    return AIResponse(
      content: '''🐳 Docker w PM Stack - kompletny przewodnik:

**Podstawy**:
Docker to konteneryzacja - każdy projekt ma izolowane środowisko. Żadnych konfliktów!

**Architektura PM Stack**:
```
Project "moj-blog"
├── nginx-container (port 80)
├── php-fpm-container (PHP 8.2)
├── mysql-container (port 3306)
└── redis-container (cache)
```

**Komendy które musisz znać**:

1. **Zarządzanie kontenerami**:
   ```bash
   docker ps              # Lista działających
   docker ps -a           # Wszystkie (+ stopped)
   docker start NAME      # Uruchom
   docker stop NAME       # Zatrzymaj
   docker restart NAME    # Restart
   docker rm NAME         # Usuń (zatrzymany)
   ```

2. **Debugowanie**:
   ```bash
   docker logs NAME               # Logi
   docker logs -f NAME            # Follow (real-time)
   docker exec -it NAME bash      # Wejdź do kontenera
   docker inspect NAME            # Szczegóły
   docker stats                   # Użycie zasobów
   ```

3. **Czyszczenie**:
   ```bash
   docker system prune           # Usuń nieużywane
   docker volume prune           # Wyczyść volumes
   docker image prune -a         # Usuń obrazy
   ```

**PM Stack Features**:
• ✨ One-click deployment
• 📊 Resource monitoring
• 🔄 Auto-restart on failure
• 📝 Centralized logging
• 🔒 Network isolation''',
      codeSnippets: [
        CodeSnippet(
          language: 'bash',
          code: '''# Wejdź do kontenera i sprawdź
docker exec -it php-container bash
php -v
composer --version''',
          description: 'Sprawdź wersje w kontenerze',
        ),
      ],
      suggestions: [
        'Jak czyścić Docker?',
        'Kontenery zajmują dużo miejsca',
        'Jak wejść do kontenera?',
      ],
    );
  }

  AIResponse _handleTerminalQuery(String message, AppContext? context) {
    return AIResponse(
      content: '''💻 Terminal w PM Stack - power user guide:

**Skróty klawiszowe** (Must know!):
```
Ctrl + C          → Przerwij komendę
Ctrl + D          → EOF / Wyloguj
Ctrl + L          → Wyczyść ekran
Ctrl + R          → Szukaj w historii
Ctrl + A          → Początek linii
Ctrl + E          → Koniec linii
Ctrl + U          → Usuń linię
Ctrl + W          → Usuń słowo
Tab              → Autocomplete
↑ / ↓           → Historia komend
```

**Advanced commands**:

1. **Grep & Find**:
   ```bash
   # Znajdź plik
   find . -name "*.php" -type f
   
   # Szukaj w plikach
   grep -r "function" .
   
   # Szukaj z context
   grep -C 3 "error" app.log
   ```

2. **Process management**:
   ```bash
   # Znajdź proces
   ps aux | grep nginx
   
   # Zabij proces
   kill -9 PID
   
   # Procesy na porcie
   lsof -i :3000
   ```

3. **File operations**:
   ```bash
   # Wielkość folderów
   du -sh */
   
   # Wolne miejsce
   df -h
   
   # Find large files
   find . -type f -size +100M
   ```

**PM Stack Terminal Features**:
• 🚀 Multiple tabs
• 📂 Auto project context
• 🎨 Syntax highlighting
• 📋 Click to copy output
• 🔍 Search in output
• 💾 Command history across sessions''',
      suggestions: [
        'Aliasy i skróty',
        'Najczęstsze komendy deweloperskie',
        'Jak używać tmux/screen?',
      ],
    );
  }

  AIResponse _handleErrorQuery(String message, AppContext? context) {
    return AIResponse(
      content: '''🔍 AI Error Diagnosis & Solutions:

**Krok 1: Zbierz informacje**
Zanim zaczniesz debugować, potrzebujesz:
• Error message (pełny stack trace)
• Logi aplikacji
• Logi Docker kontenera
• System logs

**Krok 2: Analiza**
Wklej error tutaj a powiem Ci:
• Co oznacza błąd
• Gdzie jest problem
• Jak naprawić
• Jak zapobiec w przyszłości

**Przykładowe błędy i rozwiązania**:

🔴 **"Port already in use"**
```bash
# Znajdź proces
sudo lsof -i :3000
# Zabij lub zmień port w config
```

🟠 **"Cannot connect to MySQL"**
• Sprawdź czy kontener działa: `docker ps`
• Restart: `docker restart mysql-container`
• Check credentials w .env

🟡 **"Permission denied"**
```bash
# Fix permissions
sudo chown -R $USER:$USER .
chmod -R 755 storage/
```

🟢 **"Module not found"**
```bash
# Reinstall dependencies
npm install
# lub
composer install
```

**AI-Powered Suggestions**:
Na podstawie Twojego kontekstu mogę:
✓ Automatycznie diagnozować błędy
✓ Sugerować fixes
✓ Pokazać similar issues (from knowledge base)
✓ Generate fix scripts''',
      suggestions: [
        'Analizuj logi automatycznie',
        'Częste błędy w moim projekcie',
        'Best practices error handling',
      ],
    );
  }

  AIResponse _handlePerformanceQuery(String message, AppContext? context) {
    return AIResponse(
      content: '''⚡ Performance Optimization Guide:

**System Performance**:
```
CPU Usage: Monitor spike patterns
Memory: Watch for leaks
Disk I/O: SSD vs HDD impact
Network: Latency & bandwidth
```

**Application Performance**:

1. **Database Optimization**:
   ```sql
   -- Add indexes
   CREATE INDEX idx_user_email ON users(email);
   
   -- Analyze slow queries
   SHOW FULL PROCESSLIST;
   
   -- Query cache
   SET GLOBAL query_cache_size = 1000000;
   ```

2. **Caching Strategy**:
   • Redis dla sessions
   • Memcached dla queries
   • Opcache dla PHP
   • CDN dla static assets

3. **Docker Optimization**:
   ```yaml
   # docker-compose.yml
   services:
     app:
       deploy:
         resources:
           limits:
             cpus: '2'
             memory: 2G
           reservations:
             cpus: '1'
             memory: 512M
   ```

**PM Stack Performance Features**:
📊 Real-time monitoring
🎯 Resource alerts
💡 Auto-optimization suggestions
📈 Historical analytics
🔧 One-click fixes

**Quick Wins**:
✓ Enable OPcache (PHP)
✓ Use Redis for cache
✓ Optimize images (WebP)
✓ Enable gzip compression
✓ Use CDN for assets
✓ Lazy load components''',
      codeSnippets: [
        CodeSnippet(
          language: 'php',
          code: '''// Enable OPcache
opcache.enable=1
opcache.memory_consumption=256
opcache.max_accelerated_files=20000
opcache.validate_timestamps=0''',
          description: 'PHP OPcache config for production',
        ),
      ],
      suggestions: [
        'Benchmark mój projekt',
        'Optymalizuj bazę danych',
        'Setup Redis cache',
      ],
    );
  }

  AIResponse _handleSecurityQuery(String message, AppContext? context) {
    return AIResponse(
      content: '''🔒 Security Best Practices:

**Automated Security Scans**:
PM Stack może skanować:
• ✓ Outdated dependencies (CVE database)
• ✓ Weak passwords
• ✓ Open ports
• ✓ SSL/TLS configuration
• ✓ File permissions
• ✓ SQL injection vectors
• ✓ XSS vulnerabilities

**Essential Security Checklist**:

1. **Environment Variables**:
   ```bash
   # NEVER commit .env to git!
   echo ".env" >> .gitignore
   
   # Use strong passwords
   DB_PASSWORD=$(openssl rand -base64 32)
   ```

2. **Docker Security**:
   ```bash
   # Run as non-root
   USER node
   
   # Read-only filesystem
   --read-only
   
   # No privileged mode
   --security-opt=no-new-privileges
   ```

3. **Application Security**:
   ```php
   // Input validation
   filter_var($email, FILTER_VALIDATE_EMAIL);
   
   // SQL injection prevention
   $stmt = $pdo->prepare("SELECT * FROM users WHERE email = ?");
   
   // XSS prevention
   htmlspecialchars($userInput, ENT_QUOTES, 'UTF-8');
   ```

4. **Network Security**:
   • Firewall rules (ufw)
   • Fail2ban dla brute force
   • SSL certificates (Let's Encrypt)
   • HTTPS only
   • CORS policy

**PM Stack Security Features**:
🛡️ Automated vulnerability scanning
🔐 Password manager integration
📋 Security audit logs
⚠️ Real-time threat alerts
🔄 Auto-updates dla security patches''',
      suggestions: [
        'Skanuj mój projekt',
        'Generuj silne hasła',
        'Setup SSL/TLS',
      ],
    );
  }

  AIResponse _handleDeploymentQuery(String message, AppContext? context) {
    return AIResponse(
      content: '''🚀 CI/CD & Deployment Strategy:

**PM Stack Deployment Workflow**:
```
1. Local Development → Docker
2. Git Push → GitHub/GitLab
3. CI Pipeline → Tests + Build
4. CD Pipeline → Deploy
5. Monitoring → Alerts
```

**Example GitHub Actions**:
```yaml
name: Deploy to Production

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Build Docker Image
        run: docker build -t myapp:latest .
      
      - name: Run Tests
        run: docker run myapp:latest npm test
      
      - name: Deploy
        run: |
          docker-compose -f docker-compose.prod.yml up -d
          docker-compose exec app php artisan migrate --force
```

**Zero-Downtime Deployment**:
1. **Blue-Green Deployment**:
   • Utrzymuj 2 identyczne środowiska
   • Deploy na "green"
   • Switch traffic
   • Keep "blue" as rollback

2. **Rolling Updates**:
   ```bash
   docker service update \\
     --update-parallelism 2 \\
     --update-delay 10s \\
     myapp
   ```

**PM Stack Features**:
• One-click deploy
• Automated rollbacks
• Health checks
• Zero-downtime updates
• Multi-environment (dev/staging/prod)''',
      codeSnippets: [
        CodeSnippet(
          language: 'yaml',
          code: '''version: '3.8'
services:
  app:
    image: myapp:${VERSION}
    deploy:
      replicas: 3
      update_config:
        parallelism: 1
        delay: 10s
      restart_policy:
        condition: on-failure''',
          description: 'Docker Swarm deployment config',
        ),
      ],
    );
  }

  AIResponse _handleGitQuery(String message, AppContext? context) {
    return AIResponse(
      content: '''🌳 Git Workflow & Best Practices:

**PM Stack Git Integration**:
• Visual diff viewer
• Commit history timeline
• Branch management
• Merge conflict resolver
• Code review tools

**Essential Git Commands**:
```bash
# Feature branch workflow
git checkout -b feature/new-feature
git add .
git commit -m "feat: add new feature"
git push origin feature/new-feature

# Keep branch up to date
git fetch origin
git rebase origin/main

# Undo mistakes
git reset --soft HEAD^      # Undo commit, keep changes
git reset --hard HEAD^      # Undo commit, discard changes
git reflog                  # Find lost commits
```

**Commit Message Convention**:
```
feat: nowa funkcja
fix: naprawa błędu
docs: dokumentacja
style: formatowanie
refactor: refaktoryzacja
test: testy
chore: maintenance
```

**Advanced Git**:
```bash
# Interactive rebase
git rebase -i HEAD~3

# Cherry-pick commit
git cherry-pick abc123

# Stash changes
git stash save "WIP: feature"
git stash pop

# Bisect (find bug)
git bisect start
git bisect bad HEAD
git bisect good v1.0
```''',
      suggestions: [
        'Rozwiąż konflikt merge',
        'Best practices commit messages',
        'Git flow explained',
      ],
    );
  }

  AIResponse _handleDatabaseQuery(String message, AppContext? context) {
    return AIResponse(
      content: '''🗄️ Database Management:

**PM Stack Database Features**:
• Visual query builder
• Schema designer
• Data browser
• Export/Import tools
• Backup automation

**MySQL Optimization**:
```sql
-- Index optimization
EXPLAIN SELECT * FROM users WHERE email = 'test@test.com';

-- Table maintenance
OPTIMIZE TABLE users;
ANALYZE TABLE users;

-- Slow query log
SET GLOBAL slow_query_log = 'ON';
SET GLOBAL long_query_time = 2;
```

**Backup Strategy**:
```bash
# Automated daily backup
docker exec mysql mysqldump \\
  -u root -p\$MYSQL_PASSWORD \\
  database_name > backup_\$(date +%Y%m%d).sql

# Restore
docker exec -i mysql mysql \\
  -u root -p\$MYSQL_PASSWORD \\
  database_name < backup.sql
```

**MongoDB Operations**:
```javascript
// Aggregation pipeline
db.users.aggregate([
  { \$match: { active: true } },
  { \$group: { _id: "\$country", count: { \$sum: 1 } } },
  { \$sort: { count: -1 } }
]);

// Index creation
db.users.createIndex({ email: 1 }, { unique: true });
```''',
      codeSnippets: [
        CodeSnippet(
          language: 'sql',
          code: '''-- Full-text search
ALTER TABLE articles ADD FULLTEXT(title, content);
SELECT * FROM articles 
WHERE MATCH(title, content) AGAINST('search term' IN BOOLEAN MODE);''',
          description: 'MySQL Full-Text Search',
        ),
      ],
    );
  }

  String _getContextualGreeting(AppContext? context) {
    if (context == null) {
      return 'Cześć! Jestem AI Asystentem PM Stack. Jak mogę Ci pomóc? 😊';
    }

    final screen = context.currentScreen;
    return 'Widzę że jesteś na ekranie $screen. ${_getScreenSpecificHelp(screen)}';
  }

  String _getScreenSpecificHelp(String screen) {
    switch (screen) {
      case 'Dashboard':
        return 'Mogę pomóc Ci w nawigacji, pokazać tutoriale, lub odpowiedzieć na pytania o PM Stack.';
      case 'Projects':
        return 'Potrzebujesz pomocy z projektami? Mogę pomóc w tworzeniu, debugowaniu lub optymalizacji.';
      case 'Docker':
        return 'Masz pytania o Docker? Mogę wyjaśnić komendy, pomóc w debugowaniu lub optymalizacji kontenerów.';
      case 'Terminal':
        return 'Potrzebujesz pomocy z terminalem? Znam wszystkie komendy i skróty!';
      default:
        return 'Jak mogę Ci pomóc?';
    }
  }

  List<String> _getContextualSuggestions(AppContext? context) {
    if (context == null) {
      return ['Jak zacząć?', 'Stwórz projekt', 'Pokaż tutoriale'];
    }

    switch (context.currentScreen) {
      case 'Dashboard':
        return ['Stwórz pierwszy projekt', 'Co potrafię?', 'Shortcuts'];
      case 'Projects':
        return ['Jak stworzyć projekt?', 'Debugowanie', 'Best practices'];
      case 'Docker':
        return ['Docker basics', 'Komendy Docker', 'Optymalizacja'];
      case 'Terminal':
        return ['Skróty klawiszowe', 'Popularne komendy', 'Advanced tips'];
      default:
        return ['Pomoc', 'Tutoriale', 'FAQ'];
    }
  }

  void _updateQuickReplies(AppContext? context) {
    _quickReplies.clear();
    _quickReplies.addAll(_getContextualSuggestions(context));
  }

  /// Clear conversation history
  void clearHistory() {
    _conversationHistory.clear();
    _quickReplies.clear();
  }

  /// Export conversation
  String exportConversation() {
    final buffer = StringBuffer();
    buffer.writeln('PM Stack AI Assistant - Conversation Export');
    buffer.writeln('Generated: ${DateTime.now()}');
    buffer.writeln('=' * 80);
    
    for (final message in _conversationHistory) {
      buffer.writeln('\n${message.sender == MessageSender.user ? "👤 User" : "🤖 AI"} [${message.timestamp}]:');
      buffer.writeln(message.content);
      if (message.codeSnippets.isNotEmpty) {
        buffer.writeln('\nCode Snippets:');
        for (final snippet in message.codeSnippets) {
          buffer.writeln('```${snippet.language}');
          buffer.writeln(snippet.code);
          buffer.writeln('```');
        }
      }
    }
    
    return buffer.toString();
  }
}

/// Chat message model
class ChatMessage {
  final String id;
  final String content;
  final MessageSender sender;
  final DateTime timestamp;
  final List<String> suggestions;
  final List<CodeSnippet> codeSnippets;
  final List<String> relatedCommands;

  const ChatMessage({
    required this.id,
    required this.content,
    required this.sender,
    required this.timestamp,
    this.suggestions = const [],
    this.codeSnippets = const [],
    this.relatedCommands = const [],
  });
}

enum MessageSender { user, ai }

/// AI Response structure
class AIResponse {
  final String content;
  final List<String> suggestions;
  final List<CodeSnippet> codeSnippets;
  final List<String> relatedCommands;

  const AIResponse({
    required this.content,
    this.suggestions = const [],
    this.codeSnippets = const [],
    this.relatedCommands = const [],
  });
}

/// Code snippet model
class CodeSnippet {
  final String language;
  final String code;
  final String description;

  const CodeSnippet({
    required this.language,
    required this.code,
    this.description = '',
  });
}
