# Theme & Floating Panels Update

## ✅ Completed Changes

### 1. Theme Fixes - Dark/Light Mode Consistency

**Problem:** Some screens showed dark colors on light backgrounds and vice versa.

**Solution:**
- Added context-aware color getters in `AppColors`:
  - `getBackground(context)`
  - `getSurface(context)`
  - `getTextPrimary(context)`
  - `getTextSecondary(context)`
  - `getTextMuted(context)`
  - `getBorder(context)`

- Updated `software_screen.dart` to use `Theme.of(context)` instead of hardcoded colors
- Improved border visibility:
  - Dark theme: borders at 50% opacity (was 30%)
  - Light theme: borders at full opacity
  - Both themes now have clear, visible borders

### 2. AI Companion Persistence

**Location:** `/lib/widgets/ai_companion/ai_companion_bubble.dart`

**Changes:**
- AI companion now stays visible across all screens (doesn't close when switching pages)
- Created global state providers:
  - `aiCompanionVisibleProvider` - controls visibility
  - `aiCompanionExpandedProvider` - controls expanded/collapsed state
- Added keyboard shortcut: **Ctrl+Shift+A** to toggle AI companion

**Behavior:**
- Bubble stays in corner when minimized
- Expands to show chat and logs when clicked
- Persists across navigation
- Can be toggled via keyboard shortcut

### 3. Floating Terminal Persistence

**Location:** `/lib/plugins/terminal/widgets/floating_terminal_panel.dart`

**Changes:**
- Terminal panel now slides from bottom with smooth animation
- Stays visible across screens
- Fixed theme colors to use `Theme.of(context).scaffoldBackgroundColor`
- Added keyboard shortcut: **Ctrl+Shift+E** to toggle terminal (React app style)

**Behavior:**
- Opens from bottom with slide animation
- Height is adjustable via drag handle
- Maintains terminal sessions across navigation
- Multiple tabs supported
- Can be toggled via keyboard shortcuts:
  - **Ctrl+`** (backtick) - original shortcut
  - **Ctrl+Shift+E** - React app style shortcut

### 4. Keyboard Shortcuts Summary

| Shortcut | Action |
|----------|--------|
| **Ctrl+Shift+P** | Open Command Palette |
| **Ctrl+P** | Quick file open |
| **Ctrl+,** | Settings |
| **Ctrl+`** | Toggle Terminal |
| **Ctrl+Shift+E** | Toggle Terminal (React style) |
| **Ctrl+Shift+A** | Toggle AI Companion |

## Implementation Details

### Providers Location
`/lib/providers/floating_window_providers.dart`

```dart
// AI Companion
final aiCompanionVisibleProvider = StateProvider<bool>((ref) => true);
final aiCompanionExpandedProvider = StateProvider<bool>((ref) => false);
final aiCompanionPosProvider = StateProvider<FloatingWindowPos>((ref) => ...);

// Terminal
final floatingTerminalVisibleProvider = StateProvider<bool>((ref) => false);
final floatingTerminalHeightProvider = StateProvider<double>((ref) => 0.35);
final floatingTerminalPosProvider = StateProvider<FloatingWindowPos>((ref) => ...);
```

### App Shell Integration
`/lib/widgets/app_shell.dart`

Keyboard shortcuts are handled in `_handleKeyEvent()` method.

## Testing

Build successful:
```bash
cd /home/sebzu/Pulpit/pmstack_flutter
flutter build linux --debug
# ✓ Built build/linux/x64/debug/bundle/pmstack_flutter
```

## Next Steps

1. **Test theme switching** - Verify colors work correctly in both light and dark modes
2. **Test keyboard shortcuts** - Ensure all shortcuts work as expected
3. **Test persistence** - Navigate between screens and verify panels stay visible
4. **Add to Settings** - Create UI for configuring keyboard shortcuts
5. **Animation polish** - Fine-tune slide animations if needed

## Files Modified

- `/lib/theme/colors.dart` - Added context-aware getters
- `/lib/theme/app_theme.dart` - Improved border visibility
- `/lib/widgets/app_shell.dart` - Added keyboard shortcuts
- `/lib/widgets/ai_companion/ai_companion_bubble.dart` - Made persistent
- `/lib/plugins/terminal/widgets/floating_terminal_panel.dart` - Fixed theme colors
- `/lib/providers/floating_window_providers.dart` - Added visibility providers
- `/lib/screens/software_screen.dart` - Fixed theme colors

## Migration Guide for Other Screens

To make other screens theme-aware, replace:

```dart
// ❌ Old (hardcoded)
color: AppColors.background
color: AppColors.textPrimary

// ✅ New (theme-aware)
color: Theme.of(context).scaffoldBackgroundColor
color: Theme.of(context).colorScheme.onSurface

// Or use context-aware getters
color: AppColors.getBackground(context)
color: AppColors.getTextPrimary(context)
```
