# Open Quantum Safe Testing

Spin up a post-quantum TLS test server (Dilithium for certs, Kyber for KEM) using the Open Quantum Safe (OQS) OpenSSL 3 image, and test pure PQ and hybrid (classical+PQ) handshakes.

What you get

* oqs_setup.sh — generates a Dilithium3 CA + server certs and starts an openssl s_server with Kyber groups.

* Instructions on how to connect to server using oqs-ossl3 client

Certs live in ./certs. A Docker network oqs-network and server container oqs-server are created for you.

## Quick Start
``` bash
chmod +x oqs_setup.sh

# 1) Setup (network + certs + server)
# Sets up oqs server with hostname -> oqs-server:4433
./oqs_setup.sh

# 2) Quick tests
# Test with pure Kyber768
docker run --network oqs-network --rm \
  -v "$PWD/certs":/certs:ro openquantumsafe/oqs-ossl3 \
  openssl s_client -connect oqs-server:4433 -groups kyber768 \
  -CAfile /certs/CA.crt

# Test with hybrid Kyber (classical + quantum)
docker run --network oqs-network --rm \
  -v "$PWD/certs":/certs:ro openquantumsafe/oqs-ossl3 \
  openssl s_client -connect oqs-server:4433 -groups p384_kyber768 \
  -CAfile /certs/CA.crt

# 3) Verbose test to see what was negotiated
docker run --network oqs-network --rm \
  -v "$PWD/certs":/certs:ro openquantumsafe/oqs-ossl3 \
  openssl s_client -connect oqs-server:4433 -groups p384_kyber768 \
  -CAfile /certs/CA.crt \
  -showcerts
```

## Teardown
``` bash
docker rm -f oqs-server || true
docker network rm oqs-network || true
rm -rf ./certs
```


## Prerequisites

* Docker engine

* Internet access to pull openquantumsafe/oqs-ossl3

* A shell with bash

> macOS/Linux paths are used. On Windows PowerShell, replace $(pwd) style with ${PWD} or use WSL.


## How it works (short version)

* Certificates: CA and server certificates are signed with Dilithium3 (ML-DSA).

* Key exchange: TLS 1.3 handshake negotiates a KEM group:

* Trust: The client trusts your demo CA via -CAfile ./certs/CA.crt (no system trust changes).



## References
1. https://hub.docker.com/u/openquantumsafe
2. https://openquantumsafe.org/