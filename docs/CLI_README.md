# PM Stack AI CLI

Command-line interface for managing local AI with LM Studio integration.

## Installation

### Option 1: Global Activation
```bash
cd pmstack_flutter
dart pub global activate --source path .
```

Then use `pmstack-ai` from anywhere.

### Option 2: Run Directly
```bash
dart run bin/pmstack_ai.dart <command>
```

## Commands Overview

```
pmstack-ai <command> [options]

Commands:
  server     Manage LM Studio server
  model      Manage AI models
  chat       Interactive chat session
  generate   Generate code/tests/docs
  project    Project-aware AI commands
  config     Manage configuration
```

---

## Server Commands

### Start Server
```bash
pmstack-ai server start [options]

Options:
  -p, --port    Server port (default: 1234)
  -h, --host    Server host (default: localhost)

Examples:
  pmstack-ai server start
  pmstack-ai server start --port 8080
```

### Stop Server
```bash
pmstack-ai server stop
```

### Check Status
```bash
pmstack-ai server status [options]

Options:
  -u, --url    Server URL (default: http://localhost:1234)

Examples:
  pmstack-ai server status
  pmstack-ai server status --url http://192.168.1.100:1234
```

---

## Model Commands

### List Models
```bash
pmstack-ai model list [options]

Options:
  -u, --url     Server URL
  --json        Output as JSON

Examples:
  pmstack-ai model list
  pmstack-ai model list --json
```

### Load Model
```bash
pmstack-ai model load <model-name>

Examples:
  pmstack-ai model load qwen3-vl-30b
  pmstack-ai model load mistral-small
```

### Unload Model
```bash
pmstack-ai model unload
```

### Model Info
```bash
pmstack-ai model info
```

---

## Chat Command

Interactive chat session with streaming support.

```bash
pmstack-ai chat [options]

Options:
  -s, --system       System prompt
  -m, --model        Model to use
  -u, --url          Server URL
  -t, --temperature  Temperature (0.0-1.0, default: 0.7)
  --max-tokens       Maximum tokens (default: 4096)
  --no-stream        Disable streaming

Examples:
  # Basic chat
  pmstack-ai chat

  # With system prompt
  pmstack-ai chat -s "You are a Dart expert. Be concise."

  # PM Stack development assistant
  pmstack-ai chat -s "You are a PM Stack development assistant. Help with Flutter, Dart, and local development tools."
```

### Chat Commands (during session)
- `exit` or `quit` - End the session
- Type any message to chat

---

## Generate Commands

AI-powered code generation.

### Generate Code
```bash
pmstack-ai generate code <prompt> [options]

Options:
  -l, --language    Programming language
  -o, --output      Output file path
  -c, --context     Context file to include

Examples:
  # Generate to stdout
  pmstack-ai generate code "Create a REST API client in Dart"

  # Generate with language hint
  pmstack-ai generate code -l dart "HTTP service with retry logic"

  # Generate to file
  pmstack-ai generate code -l dart -o lib/services/api.dart "REST client for user management"

  # Generate with context
  pmstack-ai generate code -c lib/models/user.dart "Create CRUD service for this model"
```

### Generate Tests
```bash
pmstack-ai generate test <file> [options]

Options:
  -o, --output      Output test file path
  -f, --framework   Test framework (flutter_test, pytest, jest)

Examples:
  pmstack-ai generate test lib/services/api.dart
  pmstack-ai generate test lib/services/api.dart -o test/api_test.dart
  pmstack-ai generate test lib/services/api.dart -f flutter_test
```

### Generate Documentation
```bash
pmstack-ai generate docs <file> [options]

Options:
  -o, --output    Output file path
  -f, --format    Format (markdown, html)

Examples:
  pmstack-ai generate docs lib/services/api.dart
  pmstack-ai generate docs lib/services/api.dart -o docs/api.md
```

---

## Project Commands

Project-aware AI commands that understand your codebase.

### Initialize AI Context
```bash
pmstack-ai project init [options]

Options:
  -p, --path    Project path (default: current directory)
  -f, --force   Overwrite existing .ai/ folder

Examples:
  pmstack-ai project init
  pmstack-ai project init -p /path/to/project
  pmstack-ai project init --force
```

This creates a `.ai/` folder with:
- `SYSTEM_PROMPT.md` - Main system prompt (customize for your project)
- `PROJECT_KNOWLEDGE.json` - Project metadata and learned facts
- `prompts/` - Custom prompts directory

After initialization, all CLI commands will **automatically use your project context**.

### Analyze Project
```bash
pmstack-ai project analyze [options]

Options:
  -p, --path      Project path (default: current directory)
  -o, --output    Save analysis to file
  --compact       Generate compact context

Examples:
  pmstack-ai project analyze
  pmstack-ai project analyze -o project_context.md
  pmstack-ai project analyze --compact
```

### Build Components
```bash
pmstack-ai project build <component> [options]

Components:
  service    Generate a new service class
  screen     Generate a new screen/page
  widget     Generate a new widget
  model      Generate a new model class
  plugin     Generate a new plugin structure
  feature    Generate a feature module

Options:
  -p, --path      Project path
  -n, --name      Component name (required)
  -o, --output    Output directory

Examples:
  pmstack-ai project build service -n cache
  pmstack-ai project build screen -n settings
  pmstack-ai project build plugin -n git_integration
  pmstack-ai project build widget -n status_badge -o lib/widgets/
```

### Ask About Project
```bash
pmstack-ai project ask <question> [options]

Options:
  -p, --path    Project path
  -f, --file    Include specific file as context

Examples:
  pmstack-ai project ask "Where is authentication handled?"
  pmstack-ai project ask "How do plugins work?"
  pmstack-ai project ask -f lib/app.dart "Explain this file"
  pmstack-ai project ask "What's the best way to add a new screen?"
```

### Export Context
```bash
pmstack-ai project context [options]

Options:
  -p, --path        Project path
  -o, --output      Output file
  --compact         Compact format (default: true)
  -c, --clipboard   Copy to clipboard

Examples:
  pmstack-ai project context
  pmstack-ai project context -o .ai/context.md
  pmstack-ai project context --clipboard
```

---

## Config Commands

Manage CLI configuration.

### Show Config
```bash
pmstack-ai config show [options]

Options:
  --json    Output as JSON

Examples:
  pmstack-ai config show
  pmstack-ai config show --json
```

### Set Config Value
```bash
pmstack-ai config set <key> <value>

Keys (dot notation):
  lmStudio.url           Server URL
  lmStudio.autoStart     Auto-start server (true/false)
  lmStudio.defaultModel  Default model name
  generation.temperature Temperature for generation
  generation.maxTokens   Max tokens for generation

Examples:
  pmstack-ai config set lmStudio.url http://localhost:1234
  pmstack-ai config set generation.temperature 0.5
  pmstack-ai config set lmStudio.autoStart true
```

### Reset Config
```bash
pmstack-ai config reset [options]

Options:
  -f, --force    Skip confirmation

Examples:
  pmstack-ai config reset
  pmstack-ai config reset -f
```

---

## Configuration File

Location: `~/.config/pmstack/ai_config.json`

```json
{
  "lmStudio": {
    "url": "http://localhost:1234",
    "autoStart": false,
    "defaultModel": null
  },
  "generation": {
    "temperature": 0.7,
    "maxTokens": 4096,
    "streamResponses": true
  },
  "prompts": {
    "codeGeneration": "default",
    "codeReview": "default",
    "chat": "default"
  }
}
```

---

## Recommended System Prompts

### PM Stack Development Assistant
```bash
pmstack-ai chat -s "You are a PM Stack development assistant specializing in:
- Flutter/Dart development
- Local development environment management
- Database management (MySQL, PostgreSQL)
- Docker and containerization
- Git workflows

Always provide complete, runnable code. Be concise."
```

### Code Generator
```bash
pmstack-ai chat -s "You are a code generator. Output ONLY code, no explanations.
Follow existing project patterns. Include error handling."
```

### Code Reviewer
```bash
pmstack-ai chat -s "You are a senior code reviewer. Analyze code for:
1. Bugs and potential issues
2. Security vulnerabilities
3. Performance problems
4. Code style

Rate issues as: CRITICAL, WARNING, INFO"
```

---

## Examples

### First-Time Setup (New Project)

```bash
# 1. Initialize AI context for your project
pmstack-ai project init

# 2. Customize .ai/SYSTEM_PROMPT.md with your project details

# 3. Start LM Studio server
pmstack-ai server start

# 4. Chat with AI (auto-loads your project context!)
pmstack-ai chat
# Output: "Loaded project context from: /path/to/project/.ai/"
```

### Full Workflow Example

```bash
# 1. Start server
pmstack-ai server start

# 2. Check status
pmstack-ai server status

# 3. Chat (automatically uses project context if .ai/ exists)
pmstack-ai chat

# 4. Generate code (uses project patterns)
pmstack-ai generate code -l dart -o lib/services/cache_service.dart \
  "Create a caching service with TTL support"

# 5. Generate tests
pmstack-ai generate test lib/services/cache_service.dart \
  -o test/cache_service_test.dart

# 6. Generate documentation
pmstack-ai generate docs lib/services/cache_service.dart \
  -o docs/cache_service.md
```

### Project-Aware Generation

```bash
# Include existing code as context
pmstack-ai generate code \
  -c lib/plugins/ai/services/ai_service.dart \
  "Add a new method for code review that returns structured feedback"

# AI will match your project's code style automatically!
```

### Disable Auto-Context (if needed)

```bash
# Skip project context loading
pmstack-ai chat --no-context
pmstack-ai generate code --no-project-context "generic code"
```

---

## Troubleshooting

### Server not responding
```bash
# Check if LM Studio is running
pmstack-ai server status

# If not running, start it
pmstack-ai server start

# If still not working, check LM Studio GUI
# Make sure a model is loaded
```

### "lms" command not found
LM Studio CLI not installed. Either:
1. Open LM Studio GUI and use Developer tab
2. Install LM Studio CLI separately

### Slow responses
- Check VRAM usage in LM Studio
- Try a smaller model (Qwen3 VL 4B instead of 30B)
- Reduce max_tokens in config

---

## API Reference

The CLI uses LM Studio's OpenAI-compatible API:

```
Base URL: http://localhost:1234

Endpoints:
  GET  /v1/models              List models
  POST /v1/chat/completions    Chat completion
  POST /v1/embeddings          Embeddings (if supported)
```

See [LM Studio API Docs](https://lmstudio.ai/docs/api/) for full reference.

---

## AI Knowledge Base

The CLI uses a knowledge base to learn about your project. Files are stored in `.ai/` directory:

```
.ai/
├── SYSTEM_PROMPT.md          # Main system prompt for AI
├── PROJECT_KNOWLEDGE.json    # Project metadata and learned facts
└── prompts/
    ├── code_generator.md     # Prompt for code generation
    ├── code_reviewer.md      # Prompt for code review
    └── project_assistant.md  # Prompt for project questions
```

### Teaching the AI

The AI learns about your project through:

1. **Project Analysis** - Run `pmstack-ai project analyze` to generate context
2. **Knowledge Base** - Edit `.ai/PROJECT_KNOWLEDGE.json` to add custom facts
3. **Custom Prompts** - Create prompts in `.ai/prompts/` for specific tasks

### Using Project Context

When using chat or generate commands, include project context:

```bash
# Get project context and use in chat
pmstack-ai project context --clipboard
pmstack-ai chat  # Paste context as first message

# Or use project-aware commands directly
pmstack-ai project ask "How do I add a new plugin?"
pmstack-ai project build service -n notification
```

### Best Practices

1. **Keep knowledge up to date** - Re-run `project analyze` when structure changes
2. **Use specific prompts** - Create task-specific prompts in `.ai/prompts/`
3. **Include context** - Use `-c` flag to include relevant files when generating
4. **Review generated code** - AI suggestions should be reviewed before use
