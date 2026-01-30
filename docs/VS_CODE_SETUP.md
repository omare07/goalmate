# VS Code Workspace Configuration

## Recommended Settings

Add these settings to your VS Code workspace or user settings for the best development experience.

## Workspace Configuration

Create a `goalmate.code-workspace` file in the project root with this content:

```json
{
  "folders": [
    {
      "name": "GoalMate",
      "path": "."
    },
    {
      "name": "App (Flutter)",
      "path": "app"
    },
    {
      "name": "Backend (Node.js)",
      "path": "backend"
    }
  ],
  "settings": {
    "editor.formatOnSave": true,
    "editor.tabSize": 2,
    "files.eol": "\n",
    "files.trimTrailingWhitespace": true,
    "[dart]": {
      "editor.defaultFormatter": "Dart-Code.dart-code"
    },
    "[typescript]": {
      "editor.defaultFormatter": "esbenp.prettier-vscode"
    }
  }
}
```

## Recommended Extensions

Install these extensions for the best experience:

- **Dart-Code.dart-code** - Dart language support
- **Dart-Code.flutter** - Flutter development
- **esbenp.prettier-vscode** - Code formatting
- **dbaeumer.vscode-eslint** - ESLint integration
- **eamodio.gitlens** - Git integration
- **prisma.prisma** - Prisma schema support

## File Exclusions

Add to settings to hide generated files:

```json
{
  "files.exclude": {
    "**/node_modules": true,
    "**/dist": true,
    "**/.dart_tool": true,
    "**/*.g.dart": true,
    "**/*.freezed.dart": true
  }
}
```
