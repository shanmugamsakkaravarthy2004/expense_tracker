# AI Expense Tracker

A local-first Flutter fintech application for tracking income and expenses,
planning budgets, analyzing spending, calculating EMIs, and receiving optional
AI-powered financial guidance.

## Run

```bash
flutter pub get
flutter run
```

The app works without an API key using deterministic offline estimates. Enable
OpenAI recommendations with compile-time environment values:

```bash
flutter run \
  --dart-define=OPENAI_API_KEY=your_key \
  --dart-define=OPENAI_MODEL=gpt-5.5
```

Never commit API keys. A direct mobile API call is included for the requested
local-only prototype. Before public distribution, route AI calls through a
small authenticated backend or Firebase Function so end users cannot extract
the provider key from the app binary.

## Architecture

- `models/`: immutable domain data
- `database/`: SQLite schema and indexes
- `repositories/`: storage abstraction and SQLite implementation
- `providers/`: Riverpod application controllers
- `services/`: OpenAI, settings, exports, and EMI logic
- `screens/` and `widgets/`: Material 3 responsive presentation

The repository interface is the boundary for a future Firebase implementation.
