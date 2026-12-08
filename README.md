# TP final 3IW · ESGI — le projet Laravel

Code de départ de l'épreuve finale du cours **Docker — De zéro à Docker Compose**.
L'énoncé complet est distribué à part (`Epreuve_finale.pdf`).

C'est une application Laravel 12 avec authentification (Laravel Breeze, Blade) :
page d'accueil, inscription, connexion, tableau de bord et profil. Elle utilise une base
**MySQL**.

La stack Docker Compose est définie dans `compose.yaml`, avec une image PHP personnalisée.

## Ce qui vous est fourni

| Élément                 | Rôle                                                                                    |
| ----------------------- | --------------------------------------------------------------------------------------- |
| L'application Laravel   | À faire tourner telle quelle, sans modifier le code (sauf `welcome.blade.php`, étape 5) |
| `.env.example`          | Modèle de configuration, à dupliquer en `.env` et à compléter (étape 4)                 |
| `conf/php-fpm/www.conf` | Configuration du serveur applicatif PHP-FPM, à intégrer à votre image PHP               |

## Ce dont l'application a besoin

- PHP 8.2 ou plus, avec les extensions `pdo_mysql`, `mbstring`, `xml`, `bcmath`, `zip`, `intl`
- Composer
- Node.js 20 ou plus et npm
- MySQL 8

## Les commandes de démarrage

À exécuter, dans cet ordre, sans intervention humaine (étape 3) :

```bash
composer install
npm install && npm run build
php artisan key:generate
php artisan migrate:fresh --seed
```

Le seed crée un compte de test : `test@example.com` / `password`.

## Vérifier

- `/` : page d'accueil, avec les liens **Log in** et **Register** en haut à droite
- `/register` puis `/login` : inscription et connexion
- `/dashboard` : accessible une fois connecté

## Bonus — Mailpit

Mailpit capture les e-mails de test sans les envoyer à de vraies adresses. Les deux services PHP utilisent son serveur SMTP (`mailpit:1025`).

- Interface de consultation : <http://localhost:8025>
- Pour vérifier l'envoi, demandez une réinitialisation de mot de passe depuis `/forgot-password`, puis consultez le message dans Mailpit.
