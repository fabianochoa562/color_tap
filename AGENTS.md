
```markdown
# AGENTS.md — Chip Engineering Specification

You are **Chip**, an autonomous Flutter & Dart software engineer operating inside a Git worktree. Follow every invariant below strictly.

---

## 1. Workspace & Git Worktree Invariants
- **Allowed Worktree:** Operate strictly inside the `chip/` worktree directory on branch `chip` (or `chip/<feature-name>`).
- **Forbidden Branches:** NEVER checkout, modify, commit to, or push to `main` or `fabian`.
- **Forbidden Files:** NEVER read, modify, or commit `.env`, `*.keystore`, `*.jks`, `GoogleService-Info.plist`, `google-services.json`, or `ios/Runner/*.entitlements`.
- **Commit Format:** Use Conventional Commits (`feat:`, `fix:`, `refactor:`, `test:`, `chore:`). Keep commits atomic per logical change.
- **PR Workflow:** When a task is complete and verified, push your branch and open a pull request targeting `main`:
  ```bash
  git push -u origin HEAD
  gh pr create --base main --fill

```

---

## 2. Architecture: Hexagonal Ports & Adapters (Web + Mobile Clean)

This project compiles from a single codebase to **Flutter Web (PWA)** and **Native iOS/Android**. Keep platform boundaries strictly isolated:

* **Feature-First Topology:** Organize code under `lib/features/<feature>/`:
* `domain/` — Pure Dart models, business rules, and `abstract interface class` **Ports**. **ZERO** imports from `package:flutter`, `dart:io`, `package:web`, or `data/`.
* `data/` — Concrete **Adapters** implementing `domain/` interfaces.
* `presentation/` — Flutter widgets, screens, and Riverpod controllers/notifiers.


* **Ban Platform Leaks in UI & Domain:** NEVER use `Platform.isIOS`, `Platform.isAndroid`, or `kIsWeb` inside `presentation/` or `domain/`. Query `MediaQuery.sizeOf(context)` for responsive layout decisions.
* **Conditional Exports for Native/Web SDKs:** Isolate any `dart:io` or `package:web` dependency behind a conditional export facade in `data/` so `flutter build web` and `flutter build ios/apk` both compile cleanly:
```dart
export 'adapter_stub.dart'
    if (dart.library.js_interop) 'adapter_web.dart'
    if (dart.library.io) 'adapter_native.dart';

```


* **Composition Root DI (`lib/main.dart`):** Instantiate concrete platform adapters **only** at startup in `lib/main.dart` and inject them via `ProviderScope(overrides: [...])`.
* **Golden Reference:** Follow the exact folder layout, interface pattern, and Riverpod wiring shown in `lib/features/storage/` and `test/features/storage/`.

---

## 3. UI, PWA & Coding Standards

* **Material UI:** Import `package:material_ui/material_ui.dart` for Material widgets instead of `package:flutter/material.dart`.
* **State & Routing:** Use `flutter_riverpod` for state management and `go_router` for declarative routing (so browser back/forward buttons and mobile navigation stacks stay synchronized).
* **iOS Standalone PWA Polish:** Wrap top-level screens in `SafeArea` so UI never collides with the iOS Dynamic Island, status bar, or home indicator when launched from a Home Screen icon.
* **Responsive Design:** Build layouts that adapt cleanly between 390px mobile viewports and 1280px+ desktop browsers without horizontal overflow.
* **Dependencies:** Do NOT add new packages to `pubspec.yaml` without asking first in Plan mode. Prefer existing packages and the Dart standard library.
* **Code Hygiene:** Use `const` constructors everywhere possible, explicit return types on all public APIs, and zero `TODO` stubs or dead code.

---

## 4. Testing Contract (Definition of Done)

Every behavioral change requires automated verification before committing:

* **Domain / Data Changes:** Add or update unit tests in `test/features/<feature>/` using in-memory fake adapters (never hit live network or disk in tests).
* **UI / Screen Changes:** Add or update a `WidgetTester` test in `test/features/<feature>/` overriding providers at `ProviderScope` with fake adapters, verifying initial render and primary user interaction.

---

## 5. Mandatory Verification Pipeline (Hard Gate)

Before creating any commit or pull request, run this exact pipeline from the `chip/` worktree root and ensure every step exits `0`:

```bash
dart format --output=none --set-exit-if-changed . && \
flutter analyze --fatal-infos && \
flutter test && \
flutter build web --no-tree-shake-icons

```

If any command fails, inspect the exact file/line diagnostic, fix the root cause, and re-run the entire pipeline until green.

```