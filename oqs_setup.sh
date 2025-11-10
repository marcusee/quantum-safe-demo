#!/usr/bin/env bash
set -euo pipefail

# Hard-coded settings
CERTS_DIR="$PWD/certs"

mkdir -p "$CERTS_DIR"

echo "[1/4] Ensure docker network 'oqs-network' exists..."
docker network inspect "oqs-network" >/dev/null 2>&1 || docker network create "oqs-network"

echo "[2/4] Generate quantum-safe CA and server certs into '$CERTS_DIR'..."
docker run --rm -v "$CERTS_DIR":/data openquantumsafe/oqs-ossl3 sh -c "
  set -e
  cd /data
  # CA (Dilithium3)
  openssl req -x509 -new -newkey dilithium3 -keyout CA.key -out CA.crt -nodes \
    -subj '/CN=OQS Test CA' -days 365
  # Server key+CSR (Dilithium3)
  openssl req -new -newkey dilithium3 -keyout server.key -out server.csr -nodes \
    -subj '/CN=oqs-server'
  # Sign server cert with our CA
  openssl x509 -req -in server.csr -CA CA.crt -CAkey CA.key -CAcreateserial \
    -out server.crt -days 365
"

echo "[3/4] (Re)start oqs TLS server container 'oqs-server' on :4433..."
docker rm -f "oqs-server" >/dev/null 2>&1 || true

docker run -d --name "oqs-server" --network "oqs-network" -p 4433:4433 \
  -v "$CERTS_DIR":/certs \
  openquantumsafe/oqs-ossl3 \
  openssl s_server -accept 4433 \
    -cert /certs/server.crt -key /certs/server.key \
    -CAfile /certs/CA.crt -www \
    -groups kyber768:p384_kyber768:x25519_kyber768

echo "[4/4] Waiting a moment for server to come up..."
sleep 2
echo "✅ OQS TLS server is (likely) up at 127.0.0.1:4433 (container: oqs-server, net: oqs-network)"
echo "Try: docker run --network oqs-network --rm \
  -v "$PWD/certs":/certs:ro openquantumsafe/oqs-ossl3 \
  openssl s_client -connect oqs-server:4433 -groups p384_kyber768 \
  -CAfile /certs/CA.crt "
