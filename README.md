# Docker Lab

[![Main CI](https://github.com/seyfullahbilgic/docker-lab/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/seyfullahbilgic/docker-lab/actions/workflows/ci.yml?query=branch%3Amain)

Build a non-root HTTP counter using a multi-stage Dockerfile. The build stage compiles the application. The runtime stage copies the compiled artifact and runs it as UID 10001. Compose adds a named volume, a bridge network and a health check.

## Run and verify

Requires Docker with Compose v2 and curl.

```sh
docker compose up --build --wait
curl -fsS http://127.0.0.1:18080/healthz       # ok
curl -fsS -X POST http://127.0.0.1:18080/increment  # 1 on a fresh volume
docker compose run --rm client             # 1 via service DNS
docker compose exec web id -u              # 10001
docker compose up --force-recreate --wait web
curl -fsS http://127.0.0.1:18080/             # 1 after recreation
```

## Troubleshoot

- Use `docker compose ps` to see the health status and published port.
- Use `docker compose logs web` for requests and startup errors.
- Run `docker compose run --rm client` to test service discovery inside the bridge network. Use the service name and container port for container-to-container access.
- Check `docker compose exec web ls -ld /data` if writes fail. The volume should be writable by UID 10001.
- Use `docker compose down` to stop the lab while keeping data. Add `-v` only to delete the lab counter.

`bash tests/smoke.sh` uses an isolated Compose project and removes its test volume on exit.

[Maintainer website](https://seyfullahbilgic.com)

## License

[Apache License 2.0](LICENSE)
