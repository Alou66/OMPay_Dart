# Résumé d'Implémentation - OMPAY Client Console

## Endpoints Découverts

### Authentification (non protégé)
- `POST /v1/auth/register` - Inscription utilisateur
- `POST /v1/auth/request-otp` - Demande OTP
- `POST /v1/auth/verify-otp` - Vérification OTP
- `POST /v1/auth/login` - Connexion

### Transactions (protégé)
- `POST /v1/ompay/deposit` - Dépôt
- `POST /v1/ompay/withdraw` - Retrait
- `POST /v1/ompay/transfer` - Transfert
- `POST /v1/paiement/marchand` - Paiement marchand

### Comptes (protégé)
- `GET /v1/ompay/balance/{numero_compte}` - Solde
- `GET /v1/ompay/transactions/{numero_compte}` - Historique

### Dashboard (protégé)
- `GET /v1/dashboard` - Résumé

## DTO Générés

### Auth
- **Requests**: RegisterRequest, LoginRequest, RequestOtpRequest, VerifyOtpRequest
- **Responses**: AuthResponse (User, Compte)

### Transactions
- **Requests**: DepositRequest, WithdrawRequest, TransferRequest, PaymentRequest
- **Responses**: TransactionBaseResponse (Transaction)

### Accounts
- **Responses**: BalanceResponse, HistoryResponse (avec Pagination)

### Dashboard
- **Responses**: DashboardResponse

## Services Implémentés

- **AuthService**: register, login, requestOtp, verifyOtp, logout
- **TransactionService**: deposit, withdraw, transfer, payment
- **AccountService**: getBalance, getHistory
- **DashboardService**: getDashboard

## Vues Console

- **AuthConsole**: Menus pour inscription, connexion, OTP
- **TransactionsConsole**: Menus pour dépôt, retrait, transfert, paiement
- **AccountsConsole**: Solde et historique
- **DashboardConsole**: Affichage résumé
- **ConsoleView**: Menu principal

## Injection de Dépendances

Utilise GetIt pour enregistrer :
- TokenManager (lazy singleton)
- ApiService (avec TokenManager)
- Tous les services
- Toutes les vues console

## Gestion d'Erreurs

- DioExceptions pour parser les erreurs HTTP
- Gestion spécifique 401, 422, 403, 429, 500
- Affichage des erreurs de validation champ par champ

## Authentification

- Tokens Bearer via Sanctum
- Persistance des tokens dans fichier JSON (~/.ompay/tokens.json)
- Intercepteur Dio pour ajouter automatiquement Authorization header
- Gestion expiration (24h)

## Instructions d'Exécution

1. Configurer `env.dart` avec l'URL du backend
2. `dart pub get`
3. `dart run` pour lancer l'application console
4. Naviguer dans les menus avec les numéros

## Tests

- Tests unitaires basiques pour les DTO
- Validation des structures JSON
- Mock Dio possible avec mockito (ajouté dans pubspec)