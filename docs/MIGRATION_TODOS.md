# PM Stack Migration Todos

This file consolidates migration items from React → Flutter/Tauri.

## Status Overview

### In Progress
- Git plugin full implementation
- Docker plugin full implementation
- Database plugin (MySQL + PostgreSQL)
- Code Editor plugin

### Not Started
- File preview pane
- Breadcrumb navigation
- Service status indicators

### Recently Completed
- Terminal integration (flutter_pty + xterm) - enhanced with:
  - Search/find functionality (Ctrl+F)
  - Copy/paste context menu
  - Terminal toolbar (search, copy, paste, clear)
  - Keyboard shortcuts (Ctrl+Shift+T/W, Ctrl+Tab, Alt+1-9)
  - Floating terminal panel (Ctrl+` to toggle)
  - Resizable panel with status bar toggle
- Command palette (Ctrl+Shift+P)
- Global keyboard shortcuts
- Context menus (right-click)

### Planned (Phase Items)
- File Manager with Git integration (enhanced)
- Project Management (tasks/projects)
- PHP Extensions Manager
- Environment Editor
- Notifications
- AI Assistant UX beyond LM Studio basics

### Done
- App shell with header + sidebar
- Dashboard screen (basic)
- File Manager screen (basic)
- Settings with persistence
- Plugin architecture (registry, manager)
- Theme system (dark/light)
- AI service abstraction (5 providers)
- LM Studio integration
- Project templates

## Sources
- Migration Status: pmstack_flutter/docs/AI_MANAGER_PLAN.md
- Features to Migrate: MIGRATION_PLAN.md
