# OMPAY Console Testing Guide

## Vue d'ensemble

Cette application console Dart permet de tester tous les endpoints de l'API OMPAY Laravel. L'application suit un flux d'authentification complet avec OTP et fournit un accès à toutes les fonctionnalités de l'API.

## Prérequis

- Backend Laravel OMPAY en cours d'exécution
- Configuration correcte dans `lib/core/config/env.dart`
- Tokens valides stockés (ou nouvelle inscription)

## Flux d'Application

```
Démarrage → Vérification tokens → Dashboard (si authentifié)
                                    ↓
Menu Auth → Register → Request OTP → Verify OTP → Dashboard
         ↓
       Login → Dashboard
```

## Démarrage de l'Application

```bash
cd ompay_client
dart run bin/ompay_client.dart
```

## 1. Test d'Inscription (Register)

### Endpoint: `POST /auth/register`

**Étapes dans la console:**

1. Au menu principal, choisissez `1. Register`
2. Entrez les informations demandées:
   - Téléphone: `771234567`
   - Nom: `Diop`
   - Prénom: `Amadou`
   - Mot de passe: `password123`
   - Confirmation: `password123`
   - CNI: `AB123456789`
   - Sexe: `Homme`
   - Date naissance: `1990-01-01`
   - Type compte: `simple` (optionnel)

**Réponse attendue:**
```
Registration successful
=== OMPAY OTP ===
1. Request OTP
0. Quit
Choose an option:
```

## 2. Test de Demande OTP (Request OTP)

### Endpoint: `POST /auth/request-otp`

**Étapes dans la console:**

1. Après inscription, choisissez `1. Request OTP`
2. L'application utilise automatiquement le téléphone de l'inscription

**Réponse attendue:**
```
OTP sent successfully
=== OMPAY OTP Verification ===
1. Verify OTP
0. Quit
Choose an option:
```

## 3. Test de Vérification OTP (Verify OTP)

### Endpoint: `POST /auth/verify-otp`

**Étapes dans la console:**

1. Choisissez `1. Verify OTP`
2. Entrez le code OTP reçu par SMS: `123456`

**Réponse attendue:**
```
OTP verified successfully
=== OMPAY Dashboard ===
1. Transactions
2. Accounts
3. Dashboard
0. Logout
Choose an option:
```

## 4. Test de Connexion (Login)

### Endpoint: `POST /auth/login`

**Étapes dans la console:**

1. Au menu principal, choisissez `2. Login`
2. Entrez les informations:
   - Téléphone: `771234567`
   - Mot de passe: `password123`

**Réponse attendue:**
```
Login successful
=== OMPAY Dashboard ===
1. Transactions
2. Accounts
3. Dashboard
0. Logout
Choose an option:
```

## 5. Test du Dashboard

### Endpoint: `GET /dashboard`

**Étapes dans la console:**

1. Au menu Dashboard, choisissez `3. Dashboard`

**Réponse attendue:**
```
=== Dashboard ===
User: Amadou Diop
Account: OMXXXXXXX - Balance: 1500.50 FCFA
Recent Transactions:
depot: 1000.0 - reussi
transfert: 500.0 - reussi
```

## 6. Test des Transactions

### 6.1 Dépôt (Deposit)

**Endpoint:** `POST /ompay/deposit`

**Étapes:**
1. Menu Dashboard → `1. Transactions`
2. Choisissez `1. Deposit`
3. Entrez le montant: `1000`
4. Description optionnelle: `Dépôt test`

**Réponse attendue:**
```
Deposit successful. Reference: TXN202511152300034086
```

### 6.2 Retrait (Withdraw)

**Endpoint:** `POST /ompay/withdraw`

**Étapes:**
1. Menu Transactions → `2. Withdraw`
2. Montant: `500`
3. Description: `Retrait test`

**Réponse attendue:**
```
Withdraw successful. Reference: TXN202511152259204561
```

### 6.3 Transfert (Transfer)

**Endpoint:** `POST /ompay/transfer`

**Étapes:**
1. Menu Transactions → `3. Transfer`
2. Téléphone destinataire: `772345678`
3. Montant: `200`
4. Description: `Transfert test`

**Réponse attendue:**
```
Transfer successful. Reference: TXN202511152302356175
```

### 6.4 Paiement Marchand (Payment)

**Endpoint:** `POST /paiement/marchand`

**Étapes:**
1. Menu Transactions → `4. Payment`
2. Numéro/code: `MCHABC123456`
3. Montant: `150`

**Réponse attendue:**
```
Payment successful. Reference: TXN202511152302356175
```

## 7. Test des Comptes

### 7.1 Solde (Balance)

**Endpoint:** `GET /ompay/balance/{numero_compte}`

**Étapes:**
1. Menu Dashboard → `2. Accounts`
2. Choisissez `1. Balance`
3. Entrez numéro compte: `OM12345678`

**Réponse attendue:**
```
Balance: 1500.50 FCFA
```

### 7.2 Historique (History)

**Endpoint:** `GET /ompay/transactions/{numero_compte}`

**Étapes:**
1. Menu Accounts → `2. History`
2. Numéro compte: `OM12345678`
3. Page: `1` (optionnel)

**Réponse attendue:**
```
Transactions:
depot: 1000.0 - reussi - 2025-11-24 10:30:00.000
transfert: 500.0 - reussi - 2025-11-24 10:25:00.000
Page 1/3
```

## 8. Test de Déconnexion (Logout)

### Endpoint: `POST /ompay/logout`

**Étapes:**
1. Menu Dashboard → `0. Logout`

**Réponse attendue:**
```
Logged out successfully
=== OMPAY Auth ===
1. Register
2. Login
0. Quit
Choose an option:
```

## Codes d'Erreur à Tester

### Erreurs d'Authentification
- **Téléphone déjà utilisé:** Essayez de vous inscrire avec un téléphone existant
- **OTP invalide:** Entrez un code OTP incorrect
- **OTP expiré:** Attendez plus de 5 minutes avant vérification
- **Identifiants invalides:** Mot de passe incorrect lors du login

### Erreurs de Transaction
- **Solde insuffisant:** Essayez un retrait > solde disponible
- **Montant invalide:** Montant < 100 FCFA
- **Destinataire inexistant:** Téléphone non enregistré

### Erreurs d'Accès
- **Token manquant:** Supprimez les tokens et accédez aux endpoints protégés
- **Compte non trouvé:** Utilisez un numéro de compte inexistant

## Données de Test

### Utilisateur Test
- **Téléphone:** `771234567`
- **Nom:** `Diop`
- **Prénom:** `Amadou`
- **Mot de passe:** `password123`
- **CNI:** `AB123456789`
- **Sexe:** `Homme`
- **Date naissance:** `1990-01-01`

### Compte Test
- **Numéro:** `OM12345678`
- **Solde initial:** `1500.50 FCFA`

## Commandes Utiles

### Vérifier les logs Laravel
```bash
tail -f teamLaravel/storage/logs/laravel.log
```

### Redémarrer l'application console
```bash
# Arrêter avec Ctrl+C puis relancer
dart run bin/ompay_client.dart
```

### Vider les tokens (pour test auth)
```bash
# Modifier token_manager.dart temporairement pour clearTokens()
```

## États de l'Application

### États d'Authentification
- **Non authentifié:** Menu Auth affiché
- **Authentifié:** Menu Dashboard affiché
- **En cours d'OTP:** Menus OTP affichés

### États de Transaction
- **Succès:** Message de confirmation + référence
- **Échec:** Message d'erreur descriptif
- **En cours:** Rare, principalement synchrone

## Dépannage

### Problème: "Invalid option"
**Cause:** Saisie incorrecte ou vide
**Solution:** Entrez uniquement le numéro de l'option

### Problème: "Error: Connection refused"
**Cause:** Backend non démarré
**Solution:** Lancez le serveur Laravel

### Problème: "Token expired"
**Cause:** Token expiré (15 min par défaut)
**Solution:** Relancez l'authentification

### Problème: Menu qui boucle
**Cause:** Erreur dans le flux
**Solution:** Redémarrez l'application

## Structure des Réponses API

Toutes les réponses suivent ce format:
```json
{
  "success": true|false,
  "message": "Description",
  "data": { ... } // Présent uniquement si success=true
}
```

Les erreurs suivent:
```json
{
  "success": false,
  "message": "Erreur descriptive"
}
```

---

**Note:** Cette application console teste exhaustivement tous les endpoints de l'API OMPAY. Assurez-vous que le backend Laravel est correctement configuré et en cours d'exécution avant les tests.