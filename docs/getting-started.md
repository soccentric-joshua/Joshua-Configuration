# Getting started with Joshua-Configuration

## Prerequisites

- Docker usable without sudo, and GNU Make.

## Build

```bash
make setup
make build     # production image joshua-webconfigd
```

## Run

```bash
make run       # https://localhost:8443, state in ./data
make run-mock  # fake sysroot, no hardware
```

## Test

```bash
make test
make test-sanitize
make lint
```

## Troubleshooting

No known issues recorded.
