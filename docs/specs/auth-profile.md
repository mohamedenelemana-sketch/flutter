# Spec — F1 Auth (signup + login)

| Field | Value |
|---|---|
| ID | F1 |
| Status | In progress |
| Depends on | none |

> **Scope of this iteration (homework "Brancher StudyBuddy sur Firebase Authentication")**
> Signup + Login + session redirect only, on **Firebase Authentication alone**.
> **No Firestore write of any kind** in this iteration (user data storage will be done later in class).
> Forgot password and Profile (former AC9–AC12) are moved to § 9 *Out of scope* for now.

## 1. Goal

Each student has a real account (Firebase Authentication, email + password) and lands on the app's home screen once signed in.

## 2. User stories

- As a visitor, I create an account with my full name, email and password.
- As a user, I sign in with my email and password and land on the home screen.
- As a user, I stay signed in across restarts, and I can sign out.

## 3. Acceptance criteria

**Signup (`/register`)**
- [ ] **AC1** — Given a valid full name, email and password, when I tap *Créer mon compte*, then an account is created in Firebase Authentication, the full name is saved as the user's `displayName` (Firebase Auth profile), and I land on `/subjects`. **No other data is stored** (no Firestore).
- [x] **AC2** — Given an email already in use, when I submit, then I see « Cette adresse e-mail est déjà utilisée. » and stay on the page.
- [x] **AC3** — Given an invalid field, when I submit, then the field shows its error under it and **no network call is made**.

**Login (`/login`)**
- [ ] **AC4** — Given correct credentials, when I tap *Se connecter*, then I am signed in with Firebase Authentication and land on `/subjects`.
- [x] **AC5** — Given wrong credentials, then I see « E-mail ou mot de passe incorrect. » (never which one is wrong).
- [x] **AC6** — While a request is running (login **and** signup), the button shows a progress indicator and is disabled: no double submission.

**Forms (both screens) — mandatory implementation constraints**
- [x] **AC7** — Each form is a `Form` widget driven by a `GlobalKey<FormState>`.
- [x] **AC8** — Every `TextFormField` has a `validator` **and** an `onSaved`. Values sent to Firebase come from `onSaved` only: no `TextEditingController` is read to build the request.
- [x] **AC9** — Submit order is `validate()` → if valid `save()` → Cubit → use case → Firebase. If `validate()` fails, nothing is called.

**Session**
- [ ] **AC10** — Given I was signed in, when I restart the app, then I open on `/subjects` without seeing `/login`.
- [ ] **AC11** — Given I'm signed out, when I open `/subjects`, then I'm redirected to `/login`. Given I'm signed in, `/login` and `/register` redirect to `/subjects`.
- [ ] **AC12** — On the home screen, *Se déconnecter* signs me out and I land on `/login`.

**Errors**
- [x] **AC13** — Every `FirebaseAuthException` code is translated into a readable French message (§ 7). A raw exception / stack trace is **never** shown on screen.

## 4. UI

| Screen | Content | States |
|---|---|---|
| Login `/login` | E-mail, Mot de passe (show/hide), *Se connecter*, link « Pas de compte ? Créer un compte » | idle · loading (spinner in button, button disabled) · field errors · error message (SnackBar) |
| Signup `/register` | Nom complet, E-mail, Mot de passe (show/hide), *Créer mon compte*, link « Déjà un compte ? Se connecter » | idle · loading · field errors · error message (SnackBar) |
| Home `/subjects` (placeholder until F2) | « Bonjour, {displayName} », *Se déconnecter* | success |

### Validation rules (pure Dart, domain layer)

| Field | Rule | Message under the field |
|---|---|---|
| Nom complet | trimmed, not empty | « Le nom complet est obligatoire. » |
| | 2–40 characters | « Le nom doit contenir entre 2 et 40 caractères. » |
| E-mail | trimmed, not empty | « L'e-mail est obligatoire. » |
| | valid format (`local@domain.tld`) | « Format d'e-mail invalide. » |
| Mot de passe | not empty | « Le mot de passe est obligatoire. » |
| | ≥ 6 characters (Firebase Auth minimum) | « Le mot de passe doit contenir au moins 6 caractères. » |

Login only checks password "not empty" + ≥ 6 (same rules), so that obviously invalid input never reaches the network.

## 5. Data

- Entity `AppUser { id, email, displayName }` (displayName nullable).
- Firebase Authentication only: `createUserWithEmailAndPassword` → `User.updateDisplayName(fullName)` → `reload()`.
- **Firestore: none in this iteration.** (The `users/{uid}` document of `docs/architecture.md` § 8 will be added later in class.)

## 6. Architecture slice

- core: `error/failure.dart` (sealed `Failure`), `di/injection.dart` (get_it), `router/app_router.dart` (go_router, `redirect` + `refreshListenable` on auth state), `app.dart`, `main.dart` (`Firebase.initializeApp`).
- domain: `AppUser`; `AuthRepository` (`authStateChanges`, `currentUser`, `signIn`, `register`, `signOut`); use cases `SignIn`, `Register`, `SignOut`, `WatchAuthState`; `AuthValidators` (pure Dart).
- data: `AppUserModel` (from `firebase_auth.User`), `AuthRepositoryImpl` (FirebaseAuth only, maps `FirebaseAuthException.code` → `AuthFailure` / `NetworkFailure`).
- presentation: `LoginCubit` + `LoginState`, `RegisterCubit` + `RegisterState`, `LoginPage`, `RegisterPage`, `HomePage` (placeholder), shared `AuthTextField` widget.
- No widget imports `firebase_auth`.

## 7. Errors and edge cases

| `FirebaseAuthException.code` | Message shown |
|---|---|
| `invalid-credential`, `wrong-password`, `user-not-found`, `INVALID_LOGIN_CREDENTIALS` | « E-mail ou mot de passe incorrect. » |
| `email-already-in-use` | « Cette adresse e-mail est déjà utilisée. » |
| `invalid-email` | « Adresse e-mail invalide. » |
| `weak-password` | « Mot de passe trop faible (6 caractères minimum). » |
| `user-disabled` | « Ce compte a été désactivé. » |
| `too-many-requests` | « Trop de tentatives. Patientez un moment puis réessayez. » |
| `network-request-failed` | « Pas de connexion Internet. Réessayez. » |
| `operation-not-allowed` | « La connexion par e-mail est désactivée pour cette application. » |
| any other code / unexpected error | « Une erreur est survenue. Réessayez. » |

| Situation | Expected behavior |
|---|---|
| Email with spaces / uppercase | Trimmed and lowercased before sending |
| Account created but `updateDisplayName` fails | Error shown; the account exists, the name can be set later (no Firestore rollback needed) |

## 8. Tests required

- Validation: name, email, password rules (pure Dart).
- Use cases: `SignIn`, `Register`, `SignOut` — success + failure (mock `AuthRepository`).
- Data: `AuthRepositoryImpl` error-code mapping (mock `FirebaseAuth`).
- Cubits: `LoginCubit` emits `[loading, success]` and `[loading, failure]`; same for `RegisterCubit`.
- Widget: Login page and Register page — submit with empty fields shows the field errors and never calls the Cubit's submit; loading state shows a progress indicator and a disabled button.

## 9. Out of scope

- Any Firestore write (`users/{uid}`) — later, in class.
- Forgot password, profile screen / edit display name (former AC9–AC12) — next iteration.
- Password confirmation field (signup is limited to 3 fields).
- Google/Apple sign-in, email verification gate, account deletion, profile photo upload.

## Implementation status

- Ticked criteria are covered by automated tests (`flutter test`).
- AC1, AC4, AC10, AC11, AC12 are implemented; they need a real Firebase project, so they are checked manually on a device (demo video / screenshots), then ticked.

## 10. Open questions

- None.
