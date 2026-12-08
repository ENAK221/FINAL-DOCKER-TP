#!/usr/bin/env bash
set -euo pipefail

echo "==> Checking Nginx 1 (http://localhost:8081)..."
body_s1=$(curl -fsS --retry 5 --retry-delay 1 --retry-connrefused http://localhost:8081)
grep -q "Serveur 1" <<< "$body_s1"
echo "    OK: Serveur 1 detected on port 8081"

echo "==> Checking Nginx 2 (http://localhost:8082)..."
body_s2=$(curl -fsS --retry 5 --retry-delay 1 --retry-connrefused http://localhost:8082)
grep -q "Serveur 2" <<< "$body_s2"
echo "    OK: Serveur 2 detected on port 8082"

echo "==> Checking Load Balancer round-robin (http://localhost:8080)..."
seen_s1=0
seen_s2=0
for i in $(seq 1 20); do
    body=$(curl -fsS --retry 5 --retry-delay 1 --retry-connrefused http://localhost:8080)
    if grep -q "Serveur 1" <<< "$body"; then
        seen_s1=1
    fi
    if grep -q "Serveur 2" <<< "$body"; then
        seen_s2=1
    fi
    if [ "$seen_s1" -eq 1 ] && [ "$seen_s2" -eq 1 ]; then
        echo "    OK: Load balancer routed to both Serveur 1 and Serveur 2 (in ${i} requests)"
        break
    fi
done
if [ "$seen_s1" -ne 1 ] || [ "$seen_s2" -ne 1 ]; then
    echo "ERROR: Load balancer did not route to both Serveur 1 and Serveur 2 (seen_s1=${seen_s1}, seen_s2=${seen_s2})" >&2
    exit 1
fi

echo "==> Checking auth routes (/login, /register)..."
curl -fsS --retry 5 --retry-delay 1 --retry-connrefused -o /dev/null http://localhost:8080/login
curl -fsS --retry 5 --retry-delay 1 --retry-connrefused -o /dev/null http://localhost:8080/register
echo "    OK: /login and /register returned HTTP 200"

echo "==> Checking Mailpit UI (http://localhost:8025)..."
curl -fsS --retry 5 --retry-delay 1 --retry-connrefused -o /dev/null http://localhost:8025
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
