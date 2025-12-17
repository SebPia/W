# Plugin System Documentation

## Overview

PM Stack Flutter uses a modular plugin architecture to separate core functionality from optional features. This allows users to install only the plugins they need and enables a potential monetization strategy for premium features.

## Architecture

### Core Components

```
lib/features/plugins/
├── models/
│   ├── plugin_info.dart         # Plugin metadata
│   └── plugin.dart              # Abstract plugin interface
├── services/
│   ├── plugin_manager.dart      # Central plugin management
│   └── license_manager.dart     # License validation
├── data/
│   └── plugin_repository.dart   # Plugin persistence
└── providers/
    └── plugin_providers.dart    # Riverpod state management
```

### Data Storage

Plugins are managed through a local storage system:

```
~/.local/share/pmstack_flutter/
├── plugins/
│   ├── installed.json           # List of installed plugins
│   ├── git-integration/
│   │   ├── plugin.json         # Plugin metadata
│   │   └── settings.json       # Plugin-specific settings
│   ├── docker-integration/
│   └── ...
```

Licenses are stored securely:
```dart
// Encrypted storage using flutter_secure_storage
LicenseManager.instance
  - Stores license keys encrypted
  - Machine ID for activation tracking
  - Offline validation fallback
```

## Plugin Types

### Free Plugins (Built-in)
- **Terminal** - Full PTY terminal
- **LM Studio** - Local LLM integration
- **Claude Code CLI** - Anthropic CLI
- **Gemini CLI** - Google CLI
- **Groq API** - Fast LLM inference

### Premium Plugins (Require License)
- **File Manager Pro** - Git badges, advanced search, tabs
- **Code Editor** - Syntax highlighting, split view
- **Git Integration** - Full Git operations
- **Docker Integration** - Container management
- **Database Manager** - MySQL/PostgreSQL
- **Claude API** - Direct API integration

## Creating a Plugin

### 1. Plugin Structure

```dart
// lib/plugins/my_plugin/my_plugin.dart
class MyPlugin implements Plugin {
  @override
  String get id => 'my-plugin';

  @override
  String get name => 'My Plugin';

  @override
  SidebarItem? get sidebarItem => SidebarItem(
        icon: Icons.star,
        label: 'My Plugin',
        route: '/my-plugin',
      );

  @override
  Widget? get settingsPanel => MyPluginSettings();

  @override
  List<String> get routes => ['/my-plugin'];

  @override
  Future<void> onInstall() async {
    // Initialize plugin resources
    print('Installing My Plugin...');
  }

  @override
  Future<void> onUninstall() async {
    // Cleanup plugin resources
    print('Uninstalling My Plugin...');
  }

  @override
  Future<void> onActivate() async {
    // Activate plugin
    print('Activating My Plugin...');
  }

  @override
  Future<void> onDeactivate() async {
    // Deactivate plugin
    print('Deactivating My Plugin...');
  }
}
```

### 2. Register Plugin

Add to `AvailablePlugins` in `plugin_info.dart`:

```dart
const PluginInfo(
  id: 'my-plugin',
  name: 'My Plugin',
  description: 'Description of what the plugin does',
  version: '1.0.0',
  category: PluginCategory.development,
  icon: Icons.star,
  isPremium: false,  // or true for premium
  permissions: [
    PluginPermission.fileAccess,
    PluginPermission.network,
  ],
  author: 'Your Name',
  website: 'https://example.com',
),
```

### 3. Register Routes

In `app_router.dart`:

```dart
GoRoute(
  path: '/my-plugin',
  builder: (context, state) => const MyPluginScreen(),
),
```

### 4. Plugin Settings

Store plugin-specific settings:

```dart
// Save setting
await PluginRepository.instance.setPluginSetting(
  'my-plugin',
  'apiKey',
  'your-api-key',
);

// Load setting
final apiKey = PluginRepository.instance.getPluginSetting<String>(
  'my-plugin',
  'apiKey',
  'default-value',
);
```

## Using the Plugin System

### In Your UI

```dart
// Get all available plugins
final plugins = ref.watch(availablePluginsProvider);

// Get installed plugins
final installed = ref.watch(installedPluginsProvider);

// Get active plugins
final active = ref.watch(activePluginsProvider);

// Check if plugin is installed
final isInstalled = ref.watch(pluginRepositoryProvider).isInstalled('git-integration');

// Check if plugin is active
final isActive = ref.watch(pluginRepositoryProvider).isActive('git-integration');
```

### Plugin Actions

```dart
// Install a plugin
final actions = ref.read(pluginActionsProvider);
await actions.installPlugin('git-integration');

// Uninstall a plugin
await actions.uninstallPlugin('git-integration');

// Activate a plugin
await actions.activatePlugin('git-integration');

// Deactivate a plugin
await actions.deactivatePlugin('git-integration');

// Toggle activation
await actions.togglePlugin('git-integration');
```

## License System

### For Free Plugins

Free plugins can be installed directly without a license:

```dart
await actions.installPlugin('terminal');
```

### For Premium Plugins

Premium plugins require a valid license key:

```dart
// 1. Activate license
final licenseActions = ref.read(licenseActionsProvider);
final result = await licenseActions.activateLicense(
  pluginId: 'git-integration',
  licenseKey: 'XXXX-XXXX-XXXX-XXXX',
  email: 'user@example.com',  // optional
);

// 2. Check if activated
if (result.isValid) {
  // 3. Install the plugin
  await actions.installPlugin('git-integration');
}
```

### License Validation

```dart
// Check license status
final license = ref.watch(pluginLicenseProvider('git-integration'));

if (license != null) {
  switch (license.status) {
    case LicenseStatus.valid:
      print('License is valid');
      break;
    case LicenseStatus.expired:
      print('License has expired');
      break;
    case LicenseStatus.invalid:
      print('Invalid license key');
      break;
    case LicenseStatus.offline:
      print('Could not verify (offline)');
      break;
    default:
      print('No license');
  }
}

// Get all licensed plugins
final licensed = ref.watch(licensedPluginIdsProvider);
```

### License Key Format

License keys follow the format: `XXXX-XXXX-XXXX-XXXX`

- 16 alphanumeric characters
- Separated by dashes every 4 characters
- Keys starting with `PM`, `PS`, or `PR` are accepted offline

### Offline Validation

When internet is unavailable:
- Basic format validation is performed
- Keys with valid prefix are accepted
- Temporary 30-day validity until next online check

## Plugin Categories

| Category | Description | Color |
|----------|-------------|-------|
| Version Control | Git, SVN, etc. | Blue |
| Containers | Docker, Kubernetes | Purple |
| Databases | MySQL, PostgreSQL | Green |
| AI Tools | LLMs, Code Assistants | Pink |
| Development | Terminals, Editors | Orange |
| File Tools | File Managers, FTP | Cyan |
| Security | Password Managers | Red |

## Plugin Permissions

Plugins can request specific permissions:

| Permission | Description |
|------------|-------------|
| `fileAccess` | Read and write files |
| `network` | Make network requests |
| `shell` | Execute shell commands |
| `database` | Connect to databases |
| `settings` | Modify app settings |

## Best Practices

### 1. Lifecycle Management

Always implement proper lifecycle methods:

```dart
@override
Future<void> onInstall() async {
  // Create necessary directories
  // Initialize default settings
  // Download required resources
}

@override
Future<void> onUninstall() async {
  // Clean up directories
  // Remove cached data
  // Cancel subscriptions
}
```

### 2. Settings Storage

Use the plugin repository for settings:

```dart
// Bad: hardcoded settings
const apiKey = 'hardcoded-key';

// Good: stored settings
final apiKey = PluginRepository.instance.getPluginSetting(
  'my-plugin',
  'apiKey',
);
```

### 3. Error Handling

Handle errors gracefully:

```dart
@override
Future<void> onActivate() async {
  try {
    // Initialization code
    await _initializeResources();
  } catch (e) {
    logger.error('Failed to activate plugin', error: e);
    rethrow;  // Let the plugin manager handle it
  }
}
```

### 4. Resource Cleanup

Always clean up resources:

```dart
class MyPlugin implements Plugin {
  StreamSubscription? _subscription;

  @override
  Future<void> onDeactivate() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
```

## Testing Plugins

### Unit Tests

```dart
void main() {
  test('Plugin can be installed', () async {
    final repo = PluginRepository.instance;
    await repo.initialize();
    
    await repo.install('my-plugin');
    
    expect(repo.isInstalled('my-plugin'), true);
  });
  
  test('Plugin settings persist', () async {
    final repo = PluginRepository.instance;
    await repo.initialize();
    
    await repo.setPluginSetting('my-plugin', 'key', 'value');
    final value = repo.getPluginSetting('my-plugin', 'key');
    
    expect(value, 'value');
  });
}
```

### Integration Tests

```dart
void main() {
  testWidgets('Plugin appears in software screen', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: SoftwareScreen(),
        ),
      ),
    );
    
    expect(find.text('My Plugin'), findsOneWidget);
  });
}
```

## Future Enhancements

### Planned Features
- [ ] Plugin update system
- [ ] Plugin marketplace API
- [ ] Plugin dependencies
- [ ] Plugin sandboxing
- [ ] Plugin analytics
- [ ] A/B testing for plugins
- [ ] Plugin recommendations
- [ ] User ratings and reviews

### API Endpoints (Future)

```
POST /api/v1/licenses/validate
  - Validate license key
  - Return license info

POST /api/v1/licenses/deactivate
  - Deactivate license on machine
  
GET /api/v1/plugins
  - Get available plugins
  - Filter by category
  
GET /api/v1/plugins/:id
  - Get plugin details
  - Check for updates
```

## Troubleshooting

### Plugin Won't Install

1. Check if plugin is already installed
2. Verify premium plugins have valid license
3. Check logs for errors
4. Ensure sufficient disk space

### License Activation Failed

1. Verify key format (XXXX-XXXX-XXXX-XXXX)
2. Check internet connection
3. Verify key hasn't been used on too many machines
4. Try offline activation if available

### Plugin Not Appearing in Sidebar

1. Ensure plugin is active
2. Check that `sidebarItem` is implemented
3. Verify plugin manager is initialized
4. Restart application

## Support

For plugin development support:
- Documentation: `/docs/PLUGIN_SYSTEM.md`
- Examples: `/lib/plugins/`
- Issues: GitHub Issues
- Community: Discord Server

## License

The plugin system is part of PM Stack Flutter and follows the same license as the main application.
