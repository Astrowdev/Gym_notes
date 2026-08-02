# Minimalist Gym App - Agent Instructions

## Tech Stack & Architecture
- Framework: Flutter (Dart).
- Architecture: Feature-first directory layout (`lib/features/workout`, `lib/features/history`, etc.).
- State Management: Provider (Keep state classes isolated in `*_provider.dart`).
- Local Storage: SQLite (`sqflite` package).

## Code Style & Formatting
- Strict Types: Avoid `dynamic`. Use explicit Dart typing.
- Naming: PascalCase for classes, camelCase for functions/variables, snake_case for file names.
- Widget Splitting: No single file should exceed 180 lines. Extract sub-widgets into `lib/widgets/`.
- Imports: Always use package imports (`import 'package:minimalist_gym_notes/...'`), never relative imports.

## Token Efficiency Constraints
- Modify ONLY the target files requested.
- Do NOT generate non-essential comments or placeholder text.
- Do NOT rewrite existing working widgets unless explicitly asked to refactor them.