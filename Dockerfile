FROM python:3.12.12-slim AS build
WORKDIR /build
COPY app.py .
RUN python -m py_compile app.py && python -m compileall -b app.py

FROM python:3.12.12-slim AS runtime
RUN groupadd --gid 10001 lab && useradd --uid 10001 --gid lab lab \
    && install -d -o lab -g lab /data
WORKDIR /app
COPY --from=build /build/app.pyc .
USER 10001:10001
EXPOSE 8080
CMD ["python", "-u", "/app/app.pyc"]
