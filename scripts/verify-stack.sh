#!/usr/bin/env bash
set -euo pipefail

echo "==> Checking Nginx 1 (http://localhost:8081)..."
curl -fsS http://localhost:8081 | grep -q "Serveur 1"
echo "    OK: Serveur 1 detected on port 8081"

echo "==> Checking Nginx 2 (http://localhost:8082)..."
curl -fsS http://localhost:8082 | grep -q "Serveur 2"
echo "    OK: Serveur 2 detected on port 8082"

echo "==> Checking Load Balancer round-robin (http://localhost:8080)..."
seen_s1=0
seen_s2=0
for i in 1 2 3 4; do
    body=$(curl -fsS http://localhost:8080)
    if echo "$body" | grep -q "Serveur 1"; then
        seen_s1=1
    fi
    if echo "$body" | grep -q "Serveur 2"; then
        seen_s2=1
    fi
done
if [ "$seen_s1" -ne 1 ] || [ "$seen_s2" -ne 1 ]; then
    echo "ERROR: Load balancer did not route to both Serveur 1 and Serveur 2" >&2
    exit 1
fi
echo "    OK: Load balancer routed to both Serveur 1 and Serveur 2"

echo "==> Checking auth routes (/login, /register)..."
curl -fsS -o /dev/null http://localhost:8080/login
curl -fsS -o /dev/null http://localhost:8080/register
echo "    OK: /login and /register returned HTTP 200"

echo "==> Checking Mailpit UI (http://localhost:8025)..."
curl -fsS -o /dev/null http://localhost:8025
echo "    OK: Mailpit UI reachable on port 8025"

echo "==> Checking network isolation (nginx1 must not resolve db)..."
if docker compose exec -T nginx1 getent hosts db >/dev/null 2>&1; then
    echo "ERROR: nginx1 should not be able to resolve db!" >&2
    exit 1
fi
echo "    OK: nginx1 is isolated from backend network"

echo "==> Running Laravel test suite inside php1..."
docker compose exec -T php1 php artisan test

echo ""
echo "All stack checks passed!"
