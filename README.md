# TP final DECODE — le projet Laravel: OUSMANE,NAJAT ET DAVID


Code de départ de l'épreuve finale du cours **Docker — De zéro à Docker Compose**.
L'énoncé complet est distribué à part (`Epreuve_finale.pdf`).

C'est une application Laravel 12 avec authentification (Laravel Breeze, Blade) :
page d'accueil, inscription, connexion, tableau de bord et profil. Elle utilise une base
**MySQL**.

La stack Docker Compose est définie dans `compose.yaml`, avec une image PHP personnalisée partagée entre deux instances PHP-FPM, deux serveurs Nginx, un **Load Balancer Nginx**, **MySQL 8.4** et **Mailpit**.

## Architecture

```mermaid
flowchart LR
    Client["Navigateur"] --> LB["lb (Nginx :8080)"]
    Client --> N1["nginx1 (:8081)"]
    Client --> N2["nginx2 (:8082)"]
    LB --> N1
    LB --> N2

    subgraph frontend ["Réseau frontend"]
        LB
        N1 --> P1["php1 (Serveur 1)"]
        N2 --> P2["php2 (Serveur 2)"]
    end

    subgraph backend ["Réseau backend (isolé de Nginx)"]
        P1 --> DB[("db (MySQL 8.4)")]
        P2 --> DB
        P1 --> MP["mailpit (:8025 / SMTP :1025)"]
        P2 --> MP
    end
```

### Points clés de l'infrastructure
- **Load Balancer (`lb`, port `8080`)** : répartit les requêtes en round-robin entre `nginx1` (Serveur 1) et `nginx2` (Serveur 2) avec bascule automatique en cas de panne (`proxy_next_upstream`).
- **Isolation réseau** : séparation en deux réseaux Docker (`frontend` et `backend`) afin que les conteneurs Nginx/LB ne puissent pas accéder directement à MySQL.
- **Image PHP partagée & volumes nommés** : une seule image PHP (`final-docker-tp-php:local`) est construite et partagée par `php1` et `php2`, avec des volumes dédiés (`vendor_data`, `node_modules_data`) pour des démarrages rapides et fiables sur Linux, macOS et Windows.
- **Nginx durci** : `server_tokens off`, en-têtes de sécurité (`X-Frame-Options`, `X-Content-Type-Options`, `Referrer-Policy`), compression `gzip`, cache long des assets `/build/` et healthchecks sur chaque service.

## Démarrage rapide

```bash
cp .env.example .env
docker compose up -d --build
```

Au premier démarrage, `php1` exécute automatiquement (de façon idempotente) :
1. `composer install`
2. `npm ci && npm run build`
3. `php artisan key:generate`
4. `php artisan migrate:fresh --seed`

Le seed crée un compte de test : `test@example.com` / `password`.

## Accès aux services

| Service        | URL                     | Rôle                                                 |
| -------------- | ----------------------- | ---------------------------------------------------- |
| Load Balancer  | <http://localhost:8080> | Point d'entrée réparti entre Serveur 1 et Serveur 2 |
| Nginx 1        | <http://localhost:8081> | Accès direct au **Serveur 1** (`php1`)               |
| Nginx 2        | <http://localhost:8082> | Accès direct au **Serveur 2** (`php2`)               |
| Mailpit (bonus)| <http://localhost:8025> | Interface de consultation des e-mails capturés       |

## Vérifier

- `/` : page d'accueil avec le label serveur (`Serveur 1` / `Serveur 2`) et les liens **Log in** / **Register**
- `/register` puis `/login` : inscription et connexion
- `/dashboard` : accessible une fois connecté
- `/forgot-password` : déclenche un e-mail de réinitialisation visible dans Mailpit (`http://localhost:8025`)

### Vérification automatisée

```bash
bash scripts/verify-stack.sh
```

Ce script contrôle les ports `8081`, `8082`, la répartition de charge sur `8080`, les routes d'authentification, Mailpit, l'isolation réseau entre `nginx1` et `db`, puis exécute `php artisan test`.
