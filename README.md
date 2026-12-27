# Expense Tracker

A Flutter finance app backed by Supabase. It includes email and password
accounts, expense and income tracking, savings goals, loans, daily budgets,
monthly savings, charts, and live updates across signed-in sessions.

## Run

```bash
flutter pub get
flutter run
```

The app uses the project's Supabase URL and publishable key by default. Both
are public client configuration, not database credentials. Override them with
`--dart-define=SUPABASE_URL=...` and
`--dart-define=SUPABASE_PUBLISHABLE_KEY=...` when needed.

Supabase Auth stores account credentials in its managed `auth.users` table.
The public `profiles` table stores the display name and is linked to the Auth
user ID. Passwords are never stored in the app's profile table.

For web sign-up, confirmation links redirect back to the current web origin.
In Supabase Dashboard, open **Authentication → URL Configuration**, set the
Site URL to the production app URL, and add that URL to Redirect URLs. For the
current Vercel domain, add
`https://expensetracker-peach-two.vercel.app/**`. This prevents confirmation
links from falling back to a local development address.

The database schema is tracked in `supabase/migrations/`. The first migration
creates finance tables; the second creates profiles and enables Realtime for
finance and profile changes. The second migration needs approval before it is
applied to the hosted project.

## Optional AI recommendations

The app works without an OpenAI API key. Configure AI recommendations with
compile-time values:

```bash
flutter run \
  --dart-define=OPENAI_API_KEY=your_key \
  --dart-define=OPENAI_MODEL=gpt-5.5
```

Never commit API keys. Before public distribution, route AI calls through an
authenticated backend so end users cannot extract the provider key from the
app binary.
