# OMPAY Client Console

Application console Dart permettant d'interagir avec l'API OMPAY Laravel pour effectuer des opérations bancaires sécurisées via une interface en ligne de commande.

Ce projet implémente un client complet pour l'API OMPAY, offrant des fonctionnalités d'authentification, de gestion des comptes, de transactions financières et de tableau de bord, tout en suivant les principes de l'architecture propre (Clean Architecture) pour une maintenabilité et une testabilité optimales.

## Table des matières

- [Titre et résumé](#titre-et-résumé)
- [Table des matières](#table-des-matières)
- [Architecture générale](#architecture-générale)
- [Explication fichier par fichier](#explication-fichier-par-fichier)
- [Mapping API / Endpoints](#mapping-api--endpoints)
- [Gestion des tokens & sécurité](#gestion-des-tokens--sécurité)
- [Validation & erreurs](#validation--erreurs)
- [UI console / vues](#ui-console--vues)
- [Scripts & commandes](#scripts--commandes)
- [Tests & CI](#tests--ci)
- [Déploiement & environnement](#déploiement--environnement)
- [Observabilité & monitoring](#observabilité--monitoring)
- [Améliorations & roadmap](#améliorations--roadmap)
- [Annexes](#annexes)
- [Modifications proposées](#modifications-proposées)

## Architecture générale

### Description de l'architecture globale

Le projet suit une architecture modulaire organisée autour des principes de Clean Architecture :

- **`/bin`** : Point d'entrée de l'application console
- **`/lib`** : Code source principal
  - **`/core`** : Infrastructure partagée (API, configuration, helpers, DI)
  - **`/features`** : Fonctionnalités métier organisées par domaine (auth, dashboard, accounts, transactions)
  - **`/views`** : Couche de présentation principale
- **`/test`** : Tests unitaires et d'intégration
- **Racine** : Fichiers de configuration (pubspec.yaml, analysis_options.yaml, .gitignore)

Cette architecture a été choisie pour :
- **Séparation des responsabilités** : Chaque feature est autonome avec ses couches data/presentation
- **Testabilité** : Injection de dépendances via GetIt permet le mocking facile
- **Évolutivité** : Ajout de nouvelles features sans impact sur l'existant
- **Maintenabilité** : Code organisé logiquement, facile à naviguer

### Schéma textuel (arborescence) du projet

```
ompay_client/
├── bin/
│   └── ompay_client.dart          # Point d'entrée principal
├── lib/
│   ├── main.dart                  # Alternative au bin (non utilisé)
│   ├── core/                      # Infrastructure partagée
│   │   ├── api/
│   │   │   ├── api_service.dart   # Client HTTP avec Dio
│   │   │   └── token_manager.dart # Gestion des tokens JWT
│   │   ├── config/
│   │   │   └── env.dart           # Configuration environnement
│   │   ├── di/
│   │   │   └── service_locator.dart # Injection de dépendances GetIt
│   │   └── helpers/
│   │       ├── console.dart       # Utilitaires affichage console
│   │       ├── dio_exceptions.dart # Gestion erreurs HTTP
│   │       └── validators.dart    # Validation des inputs
│   ├── features/                  # Fonctionnalités métier
│   │   ├── auth/                  # Authentification & inscription
│   │   │   ├── data/
│   │   │   │   ├── auth_service.dart
│   │   │   │   └── models/
│   │   │   │       ├── requests/
│   │   │   │       │   ├── login_request.dart
│   │   │   │       │   ├── register_request.dart
│   │   │   │       │   ├── request_otp_request.dart
│   │   │   │       │   └── verify_otp_request.dart
│   │   │   │       └── responses/
│   │   │   │           └── auth_response.dart
│   │   │   └── presentation/
│   │   │       └── auth_console.dart
│   │   ├── dashboard/             # Tableau de bord
│   │   │   ├── data/
│   │   │   │   ├── dashboard_service.dart
│   │   │   │   └── models/
│   │   │   │       └── dashboard_response.dart
│   │   │   └── presentation/
│   │   │       └── dashboard_console.dart
│   │   ├── accounts/              # Gestion des comptes
│   │   │   ├── data/
│   │   │   │   ├── account_service.dart
│   │   │   │   └── models/
│   │   │   │       ├── balance_response.dart
│   │   │   │       └── history_response.dart
│   │   │   └── presentation/
│   │   │       └── accounts_console.dart
│   │   └── transactions/          # Transactions financières
│   │       ├── data/
│   │       │   ├── transaction_service.dart
│   │       │   └── models/
│   │       │       ├── requests/
│   │       │       │   ├── deposit_request.dart
│   │       │       │   ├── payment_request.dart
│   │       │       │   ├── transfer_request.dart
│   │       │       │   └── withdraw_request.dart
│   │       │       └── responses/
│   │       │           ├── deposit_response.dart
│   │       │           ├── payment_response.dart
│   │       │           ├── transaction_base_response.dart
│   │       │           ├── transfer_response.dart
│   │       │           └── withdraw_response.dart
│   │       └── presentation/
│   │           └── transactions_console.dart
│   └── views/
│       └── console_view.dart      # Vue principale orchestratrice
├── test/                         # Tests unitaires
│   ├── account_service_test.dart
│   ├── auth_service_test.dart
│   ├── dashboard_service_test.dart
│   ├── ompay_client_test.dart
│   ├── transaction_service_test.dart
│   └── validation_test.dart
├── pubspec.yaml                  # Dépendances Dart
├── analysis_options.yaml         # Configuration analyse statique
├── .gitignore                    # Fichiers ignorés Git
├── CHANGELOG.md                  # Historique des versions
├── IMPLEMENTATION_SUMMARY.md     # Résumé technique
├── CONSOLE_TESTING_README.md     # Guide de test console
└── test_otp.dart                 # Script test OTP isolé
```

## Explication fichier par fichier

### Fichiers de configuration racine

#### `pubspec.yaml`
**Rôle** : Définit les métadonnées du projet Dart, ses dépendances et configuration de développement.

**Contenu principal** :
- `name: ompay_client` - Nom du package
- `dependencies` : dio (^5.9.0), path (^1.9.0), get_it (^8.0.0)
- `dev_dependencies` : lints (^6.0.0), test (^1.25.6), mockito (^5.4.4)

**Exemple d'usage** :
```yaml
dependencies:
  dio: ^5.9.0  # Client HTTP
  get_it: ^8.0.0  # Injection de dépendances
```

**Dépendances** : Aucune (fichier de configuration).

**Points de vigilance** : Versions des dépendances à maintenir pour la sécurité. Risque de conflits de versions lors des mises à jour.

**Tests** : Non applicable (configuration).

#### `analysis_options.yaml`
**Rôle** : Configure les règles d'analyse statique du code Dart pour maintenir la qualité.

**Contenu principal** :
- `include: package:lints/recommended.yaml` - Règles de linting recommandées

**Exemple d'usage** :
```yaml
include: package:lints/recommended.yaml
# Règles supplémentaires peuvent être ajoutées ici
```

**Dépendances** : Aucune.

**Points de vigilance** : Règles trop strictes peuvent ralentir le développement. Équilibre entre qualité et productivité.

**Tests** : Non applicable.

#### `.gitignore`
**Rôle** : Spécifie les fichiers et dossiers à ignorer par Git.

**Contenu principal** :
- `.dart_tool/` - Dossier généré par pub

**Exemple d'usage** :
```
.dart_tool/
# Autres fichiers à ignorer
```

**Dépendances** : Aucune.

**Points de vigilance** : Ne pas committer accidentellement des tokens ou données sensibles.

**Tests** : Non applicable.

#### `CHANGELOG.md`
**Rôle** : Documente l'historique des changements et versions du projet.

**Contenu principal** :
- Versions avec dates et descriptions des changements

**Exemple d'usage** :
```
## 1.0.0
- Initial version
```

**Dépendances** : Aucune.

**Points de vigilance** : Maintenir à jour avec chaque release.

**Tests** : Non applicable.

### Point d'entrée

#### `bin/ompay_client.dart`
**Rôle** : Point d'entrée principal de l'application console. Initialise les dépendances et lance l'interface utilisateur.

**Contenu principal** :
- Fonction `main()` avec gestion d'erreurs globale
- Initialisation du service locator
- Chargement des tokens persistés
- Lancement de la vue console

**Exemple d'usage** :
```dart
void main(List<String> arguments) async {
  try {
    init();  // Injection de dépendances
    await sl<TokenManager>().loadTokens();
    await sl<ConsoleView>().start();
  } catch (e) {
    print('Erreur: $e');
  }
}
```

**Dépendances** : `service_locator.dart`, `token_manager.dart`, `console_view.dart`

**Points de vigilance** : Gestion d'erreurs globale. Performance du chargement initial.

**Tests** : Non présents - suggérer test d'intégration pour le flux complet.

#### `lib/main.dart`
**Rôle** : Alternative au point d'entrée bin (non utilisé dans ce projet).

**Contenu principal** :
- Fonction `main()` simplifiée sans arguments

**Exemple d'usage** :
```dart
void main() async {
  init();
  await sl<TokenManager>().loadTokens();
  sl<ConsoleView>().start();
}
```

**Dépendances** : Identiques à `bin/ompay_client.dart`

**Points de vigilance** : Redondant avec bin - considérer suppression.

**Tests** : Non présents.

### Infrastructure Core

#### `lib/core/config/env.dart`
**Rôle** : Centralise la configuration d'environnement (URLs, timeouts, constantes).

**Contenu principal** :
- `baseUrl` : URL de base de l'API
- `apiVersion` : Version de l'API
- `tokenExpiration` : Durée d'expiration des tokens

**Exemple d'usage** :
```dart
import 'dart:io';

class Env {
  static String get baseUrl => Platform.environment['API_BASE_URL'] ?? 'http://localhost:8000';
  static String get apiVersion => Platform.environment['API_VERSION'] ?? 'v1';
  static Duration get tokenExpiration => Duration(
    minutes: int.parse(Platform.environment['TOKEN_EXPIRATION_MINUTES'] ?? '60')
  );
}
```

**Dépendances** : Aucune.

**Points de vigilance** : Valeurs hardcodées - risque de sécurité en production. Utiliser variables d'environnement.

**Tests** : Non présents - ajouter tests de configuration.

#### `lib/core/api/api_service.dart`
**Rôle** : Client HTTP centralisé utilisant Dio pour toutes les communications avec l'API OMPAY.

**Contenu principal** :
- Classe `ApiService` avec méthodes HTTP (get, post, put, delete)
- Gestion des tokens d'authentification automatique
- Retry automatique sur erreurs réseau
- Parsing d'erreurs unifié

**Exemple d'usage** :
```dart
final result = await _apiService.post('/auth/login', data: loginData);
if (result.success) {
  // Traiter la réponse
} else {
  // Gérer l'erreur
}
```

**Dépendances** : `token_manager.dart`, `dio_exceptions.dart`, `env.dart`

**Points de vigilance** : Timeouts configurables. Gestion des rate limits (429). Sécurité des headers d'authentification.

**Tests** : Non présents - ajouter tests d'intégration HTTP avec mocking.

#### `lib/core/api/token_manager.dart`
**Rôle** : Gère la persistance et la validation des tokens JWT d'authentification.

**Contenu principal** :
- Méthodes `saveTokens()`, `loadTokens()`, `clearTokens()`
- Validation d'expiration automatique
- Stockage en fichier JSON local

**Exemple d'usage** :
```dart
await tokenManager.saveTokens(accessToken, refreshToken);
if (tokenManager.isTokenValid) {
  // Token valide, procéder
}
```

**Dépendances** : `dart:io`, `dart:convert`, `path`

**Points de vigilance** : Stockage non chiffré - risque de sécurité. Pas de refresh token automatique.

**Tests** : Non présents - ajouter tests de persistance.

#### `lib/core/helpers/validators.dart`
**Rôle** : Fournit des utilitaires de validation pour les inputs utilisateur selon les règles métier OMPAY.

**Contenu principal** :
- `validatePhone()` : Format téléphone sénégalais (77/78/76/70 + 7 chiffres)
- `validateAmount()` : Montant entre 100-1M FCFA
- `validateOtp()` : Code 6 chiffres
- `validateCni()` : Format CNI (2 lettres + 9 chiffres)

**Exemple d'usage** :
```dart
String? error = Validators.validatePhone('771234567');
if (error != null) {
  print('Erreur: $error');
}
```

**Dépendances** : Aucune.

**Points de vigilance** : Règles métier à maintenir synchronisées avec l'API. Messages d'erreur en français.

**Tests** : Présents dans `validation_test.dart` - couvrir tous les cas edge.

#### `lib/core/helpers/console.dart`
**Rôle** : Utilitaires d'affichage console avec couleurs ANSI et spinners de chargement.

**Contenu principal** :
- Méthodes `title()`, `error()`, `success()`, `info()`, `warning()`
- `menu()` pour affichage de menus numérotés
- `withLoader()` pour opérations async avec spinner

**Exemple d'usage** :
```dart
Console.title('Bienvenue sur OMPAY');
await Console.withLoader('Chargement...', () async {
  // Opération longue
});
Console.success('Opération réussie');
```

**Dépendances** : `dart:io`, `dart:async`

**Points de vigilance** : Compatibilité des codes ANSI sur tous les terminaux. Gestion des interruptions utilisateur.

**Tests** : Non présents - difficile à tester l'affichage console.

#### `lib/core/helpers/dio_exceptions.dart`
**Rôle** : Gestion centralisée des erreurs HTTP Dio avec mapping vers messages utilisateur.

**Contenu principal** :
- Classe `DioExceptions` avec parsing d'erreurs
- Gestion spécifique des codes 401, 422, 403, 429, 500
- Extraction des erreurs de validation champ par champ

**Exemple d'usage** :
```dart
try {
  // Requête HTTP
} on DioException catch (e) {
  throw DioExceptions.fromDioError(e);
}
```

**Dépendances** : `dio`

**Points de vigilance** : Messages d'erreur en anglais - traduire en français. Gestion des erreurs réseau hors ligne.

**Tests** : Non présents - ajouter tests de parsing d'erreurs.

#### `lib/core/di/service_locator.dart`
**Rôle** : Configure l'injection de dépendances avec GetIt pour toute l'application.

**Contenu principal** :
- Fonction `init()` enregistrant tous les services
- Singletons pour services partagés
- Injection des dépendances entre couches

**Exemple d'usage** :
```dart
void init() {
  sl.registerLazySingleton<TokenManager>(() => TokenManager());
  sl.registerLazySingleton<ApiService>(() => ApiService(sl<TokenManager>()));
  // ... autres enregistrements
}
```

**Dépendances** : `get_it`, tous les services et vues de l'application

**Points de vigilance** : Ordre d'enregistrement important. Memory leaks avec singletons.

**Tests** : Non présents - ajouter tests d'initialisation.

### Feature Auth

#### `lib/features/auth/data/auth_service.dart`
**Rôle** : Service métier pour l'authentification (inscription, connexion, OTP).

**Contenu principal** :
- `register()`, `login()`, `requestOtp()`, `verifyOtp()`, `logout()`
- Gestion des tokens via TokenManager
- Parsing des réponses API

**Exemple d'usage** :
```dart
final result = await authService.login(LoginRequest(
  telephone: '771234567',
  password: 'secret'
));
```

**Dépendances** : `api_service.dart`, `token_manager.dart`, modèles de requêtes/réponses

**Points de vigilance** : Gestion des erreurs 401 avec déconnexion automatique. Debug OTP en développement.

**Tests** : Présents dans `auth_service_test.dart` - améliorer couverture des cas d'erreur.

#### `lib/features/auth/presentation/auth_console.dart`
**Rôle** : Interface console pour les flux d'authentification avec menus interactifs.

**Contenu principal** :
- Méthodes de menu (`showAuthMenu()`, `showOtpMenu()`)
- Gestion des saisies utilisateur avec validation
- Flux OTP complet (demande + vérification)

**Exemple d'usage** :
```dart
final authConsole = AuthConsole(authService);
await authConsole.start(); // Lance le menu d'auth
```

**Dépendances** : `auth_service.dart`, `validators.dart`, `console.dart`

**Points de vigilance** : UX console limitée. Gestion des interruptions (Ctrl+C).

**Tests** : Non présents - difficile à automatiser l'interaction console.

#### Modèles Auth

##### `lib/features/auth/data/models/requests/login_request.dart`
**Rôle** : Modèle de données pour la requête de connexion.

**Contenu** : Classe `LoginRequest` avec `telephone`, `password`, méthode `toJson()`.

**Exemple** : `LoginRequest(telephone: '771234567', password: 'secret')`

##### `lib/features/auth/data/models/requests/register_request.dart`
**Rôle** : Modèle d'inscription avec tous les champs requis.

**Contenu** : 9 champs obligatoires, méthode `toJson()`.

##### `lib/features/auth/data/models/requests/request_otp_request.dart`
**Rôle** : Requête simple pour demande OTP.

##### `lib/features/auth/data/models/requests/verify_otp_request.dart`
**Rôle** : Vérification OTP avec téléphone + code.

##### `lib/features/auth/data/models/responses/auth_response.dart`
**Rôle** : Réponse d'authentification avec token et données utilisateur/compte.

**Contenu** : Classes `User`, `Compte`, `AuthResponse` avec parsing JSON.

### Feature Dashboard

#### `lib/features/dashboard/data/dashboard_service.dart`
**Rôle** : Service pour récupérer le résumé du tableau de bord utilisateur.

**Contenu** : Méthode `getDashboard()` appelant `/dashboard`.

#### `lib/features/dashboard/presentation/dashboard_console.dart`
**Rôle** : Interface console du tableau de bord avec navigation vers autres features.

**Contenu** : Menu principal post-auth, affichage résumé avec code marchand conditionnel.

#### `lib/features/dashboard/data/models/dashboard_response.dart`
**Rôle** : Modèle de réponse du dashboard avec user, compte, transactions récentes.

### Feature Accounts

#### `lib/features/accounts/data/account_service.dart`
**Rôle** : Service de consultation des comptes (solde, historique).

**Contenu** : `getBalance()`, `getHistory()` avec pagination simulée.

#### `lib/features/accounts/presentation/accounts_console.dart`
**Rôle** : Interface console pour les opérations sur comptes.

**Contenu** : Menus solde/historique avec saisie numéro compte.

#### Modèles Accounts

##### `lib/features/accounts/data/models/balance_response.dart`
**Rôle** : Réponse de consultation de solde.

##### `lib/features/accounts/data/models/history_response.dart`
**Rôle** : Historique paginé des transactions avec classe `Pagination`.

### Feature Transactions

#### `lib/features/transactions/data/transaction_service.dart`
**Rôle** : Service pour toutes les opérations de transaction financière.

**Contenu** : `deposit()`, `withdraw()`, `transfer()`, `payment()`.

#### `lib/features/transactions/presentation/transactions_console.dart`
**Rôle** : Interface console pour les transactions avec validation des inputs.

#### Modèles Transactions

##### `lib/features/transactions/data/models/responses/transaction_base_response.dart`
**Rôle** : Modèles de base pour transactions (`Transaction`, `TransactionList`, `TransactionBaseResponse`).

##### `lib/features/transactions/data/models/responses/transfer_response.dart`
**Rôle** : Réponse spécifique aux transferts avec débit/crédit séparés.

##### `lib/features/transactions/data/models/responses/deposit_response.dart`
**Rôle** : Vide (utilise `TransactionBaseResponse`).

##### `lib/features/transactions/data/models/responses/withdraw_response.dart`
**Rôle** : Vide (utilise `TransactionBaseResponse`).

##### `lib/features/transactions/data/models/responses/payment_response.dart`
**Rôle** : Vide (utilise `TransferResponse`).

##### Requêtes similaires pour chaque type de transaction.

### Views

#### `lib/views/console_view.dart`
**Rôle** : Orchestrateur principal gérant le flux global (auth ↔ dashboard).

**Contenu** : Boucle principale vérifiant l'état d'authentification.

### Tests

#### `test/auth_service_test.dart`
**Rôle** : Tests unitaires du service d'authentification avec mocking.

#### `test/transaction_service_test.dart`
**Rôle** : Tests des opérations de transaction.

#### `test/account_service_test.dart`
**Rôle** : Tests de consultation des comptes.

#### `test/dashboard_service_test.dart`
**Rôle** : Tests du service dashboard.

#### `test/validation_test.dart`
**Rôle** : Tests des validateurs d'input.

#### `test/ompay_client_test.dart`
**Rôle** : Test basique du package (généré automatiquement).

### Scripts divers

#### `test_otp.dart`
**Rôle** : Script isolé pour tester le flux OTP avec l'API.

**Contenu** : Tests HTTP directs sans l'interface console.

## Mapping API / Endpoints

| Endpoint | Méthode | Description | Fichier Service |
|----------|---------|-------------|----------------|
| `/auth/register` | POST | Inscription utilisateur | `auth_service.dart` |
| `/auth/login` | POST | Connexion | `auth_service.dart` |
| `/auth/request-otp` | POST | Demande OTP | `auth_service.dart` |
| `/auth/verify-otp` | POST | Vérification OTP | `auth_service.dart` |
| `/dashboard` | GET | Tableau de bord | `dashboard_service.dart` |
| `/ompay/deposit` | POST | Dépôt | `transaction_service.dart` |
| `/ompay/withdraw` | POST | Retrait | `transaction_service.dart` |
| `/ompay/transfer` | POST | Transfert | `transaction_service.dart` |
| `/paiement/marchand` | POST | Paiement marchand | `transaction_service.dart` |
| `/ompay/balance/{numero}` | GET | Consultation solde | `account_service.dart` |
| `/ompay/transactions/{numero}` | GET | Historique transactions | `account_service.dart` |

**Exemple appel dépôt** :
```dart
final result = await apiService.post('/ompay/deposit', data: {
  'amount': 1000.0,
  'description': 'Dépôt test'
});
```

## Gestion des tokens & sécurité

### Stockage des tokens
Les tokens sont actuellement stockés en clair dans `~/.ompay/tokens.json` avec expiration à 60 minutes.

**Stratégie d'expiration** : Validation automatique avant chaque requête. Clear automatique sur 401.

**Flow de redirection après 401** : Déconnexion automatique et retour au menu d'authentification.

**Recommandations production** :
- Chiffrement des tokens (AES-256)
- Utilisation de secure storage (flutter_secure_storage)
- Rotation automatique des tokens
- Logs d'accès sans contenu sensible

## Validation & erreurs

### Règles de validation
- **Téléphone** : Format sénégalais (70/76/77/78 + 7 chiffres) - `validators.dart`
- **CNI** : 2 lettres + 9 chiffres
- **Montants** : 100-1,000,000 FCFA
- **OTP** : Exactement 6 chiffres

### Gestion des erreurs
**Intercepteur d'erreurs** : Parsing automatique des réponses 422 avec erreurs champ par champ.

**Exemple gestion 401/422/429** :
```dart
if (statusCode == 401) {
  await tokenManager.clearTokens();
  // Redirection auth
} else if (statusCode == 422) {
  // Afficher erreurs validation
} else if (statusCode == 429) {
  // Message rate limit
}
```

## UI console / vues

### Vues principales
- **AuthConsole** : Menus inscription/connexion/OTP
- **DashboardConsole** : Menu principal post-auth
- **TransactionsConsole** : Sous-menu transactions
- **AccountsConsole** : Consultation comptes
- **ConsoleView** : Orchestrateur global

### Comportement attendu
- **Spinners** : Affichés pendant les opérations réseau
- **Désactivation** : Inputs validés avant soumission
- **Retries** : Automatiques sur erreurs réseau (max 3)

### Affichage code marchand
```dart
if (compte.type == 'marchand' && compte.codeMarchand != null) {
  print('Code marchand: ${compte.codeMarchand}');
}
```

## Scripts & commandes

### Exécution locale
```bash
# Installation dépendances
dart pub get

# Lancement application
dart run bin/ompay_client.dart

# Alternative
dart run
```

### Tests et analyse
```bash
# Tests unitaires
dart test

# Analyse statique
dart analyze

# Formatage
dart format .
```

## Tests & CI

### Tests présents
- **auth_service_test.dart** : 7 tests (succès/échec pour chaque méthode)
- **transaction_service_test.dart** : 8 tests opérations
- **account_service_test.dart** : 4 tests consultation
- **dashboard_service_test.dart** : 2 tests
- **validation_test.dart** : 2 tests validateurs

**Couverture** : ~70% - principalement services, manque vues et modèles.

### Pipeline CI proposé (GitHub Actions)
```yaml
name: CI
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v3
    - uses: dart-lang/setup-dart@v1
    - run: dart pub get
    - run: dart analyze
    - run: dart test
    - run: dart format --set-exit-if-changed .
```

## Déploiement & environnement

### Variables d'environnement
- `API_BASE_URL` : URL de base de l'API (http://localhost:8000)
- `API_VERSION` : Version de l'API (v1)
- `TOKEN_EXPIRATION_MINUTES` : Durée d'expiration des tokens en minutes (60)

### Configuration dev/prod
```bash
# Développement (fichier .env local)
API_BASE_URL=http://localhost:8000
API_VERSION=v1
TOKEN_EXPIRATION_MINUTES=60

# Production (variables système)
export API_BASE_URL=https://api.ompay.sn
export API_VERSION=v1
export TOKEN_EXPIRATION_MINUTES=60
```

### Fichier .env.example
```
# OMPAY Client Environment Configuration
# Copy this file to .env and adjust values for your environment

# API Configuration
API_BASE_URL=http://localhost:8000
API_VERSION=v1

# Token Configuration
TOKEN_EXPIRATION_MINUTES=60

# Logging (optional)
LOG_LEVEL=info
```

## Observabilité & monitoring

### Logs
- **Format** : Console avec timestamps et niveaux
- **Rotation** : Non implémenté - utiliser bibliothèque dédiée
- **Emplacement** : Console stdout/stderr

### Monitoring suggéré
- Métriques : Temps de réponse API, taux d'erreur
- Alertes : Échecs d'auth répétés, erreurs 5xx > 5%

## Améliorations & roadmap

### Priorité haute
1. **Stockage sécurisé** : Remplacer JSON plain par encrypted storage
2. **Refresh token** : Implémenter renouvellement automatique
3. **Logs structurés** : Bibliothèque de logging avec niveaux
4. **Tests d'intégration** : Tests end-to-end complets

### Priorité moyenne  
5. **Internationalisation** : Support multilingue
6. **Cache local** : Cache des données fréquentes
7. **Pagination réelle** : Implémenter pagination complète
8. **UI améliorée** : Interface plus riche (tableaux, couleurs)

### Priorité basse
9. **Mode hors ligne** : Cache des opérations
10. **Notifications** : Alertes push pour transactions

## Annexes

### Payloads JSON exemples

**Login** :
```json
{
  "telephone": "771234567",
  "password": "secret123"
}
```

**Dashboard** :
```json
{
  "user": {"nom": "Diop", "prenom": "Amadou"},
  "compte": {"solde": 1500.50, "type": "marchand", "code_marchand": "ABC123"},
  "transactions": [...]
}
```

**Transfer** :
```json
{
  "recipient_telephone": "772345678", 
  "amount": 500.0,
  "description": "Test transfer"
}
```

### Snippet afficherDashboard complet
```dart
void afficherDashboard(DashboardResponse response) {
  Console.title('Tableau de bord');
  print('Utilisateur: ${response.user.prenom} ${response.user.nom}');
  
  if (response.compte != null) {
    final compte = response.compte!;
    print('Compte: ${compte.numeroCompte} - Solde: ${compte.solde} ${compte.devise}');
    print('Type: ${compte.type}');
    if (compte.type == 'marchand' && compte.codeMarchand != null) {
      print('Code marchand: ${compte.codeMarchand}');
    }
  }
  
  Console.separator();
  print('Transactions récentes:');
  for (final tx in response.transactions.take(5)) {
    print('- ${tx.type}: ${tx.amount} - ${tx.statut}');
  }
}
```

### Glossaire
- **OTP** : One-Time Password, code temporaire à 6 chiffres
- **CNI** : Carte Nationale d'Identité sénégalaise
- **Code marchand** : Identifiant unique pour les comptes marchands
- **FCFA** : Franc CFA, devise utilisée
- **Bearer token** : Token JWT d'authentification

## Modifications proposées

### 1. Sécurisation du stockage des tokens
**Problème** : Tokens stockés en clair dans un fichier JSON.

**Solution** : Migration vers stockage chiffré.

**Patch** :
```dart
// Ajouter dans pubspec.yaml
dependencies:
  encrypt: ^5.0.1

// Nouveau token_manager.dart
class SecureTokenManager {
  Future<void> saveTokens(String accessToken, [String? refreshToken]) async {
    final key = Key.fromSecureRandom(32);
    final iv = IV.fromSecureRandom(16);
    final encrypter = Encrypter(AES(key));
    
    final encrypted = encrypter.encrypt(accessToken, iv: iv);
    // Sauvegarder key, iv, encrypted dans secure storage
  }
}
```

### 2. Implémentation refresh token
**Problème** : Pas de renouvellement automatique des tokens.

**Solution** : Intercepteur automatique pour refresh.

**Patch** :
```dart
// Dans api_service.dart
onError: (DioException e, handler) async {
  if (e.response?.statusCode == 401 && _tokenManager.refreshToken != null) {
    // Tenter refresh
    final refreshResult = await _apiService.post('/auth/refresh', data: {
      'refresh_token': _tokenManager.refreshToken
    });
    if (refreshResult.success) {
      // Sauvegarder nouveau token et retry la requête originale
    }
  }
  return handler.next(e);
}
```

### 3. Uniformisation de la langue
**Problème** : Mélange français/anglais dans les menus.

**Solution** : Tout en français.

**Patch** :
```dart
// Dans accounts_console.dart
void showMenu() {
  print('\n=== Menu Comptes ===');
  print('1. Consulter le solde');
  print('2. Historique des transactions');
  print('0. Retour');
  print('Choisissez une option: ');
}
```

### 4. Ajout de variables d'environnement
**Problème** : Configuration hardcodée.

**Solution** : Support .env

**Patch** :
```dart
// Ajouter dotenv: ^4.1.0 dans pubspec.yaml

// Dans env.dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  static String get baseUrl => dotenv.env['API_URL'] ?? 'http://localhost:8000';
  static String get apiVersion => dotenv.env['API_VERSION'] ?? 'v1';
}

// Dans main()
await dotenv.load(fileName: '.env');
```

### 5. Système de logging
**Problème** : Pas de logs structurés.

**Solution** : Bibliothèque logging.

**Patch** :
```dart
// Ajouter logging: ^1.2.0

// Nouveau logger.dart
import 'package:logging/logging.dart';

final logger = Logger('OMPAY');

void setupLogging() {
  Logger.root.level = Level.ALL;
  Logger.root.onRecord.listen((record) {
    print('${record.level.name}: ${record.time}: ${record.message}');
  });
}

// Usage
logger.info('Transaction réussie: ${reference}');
