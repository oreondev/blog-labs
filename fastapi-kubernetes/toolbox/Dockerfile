FROM python:3.14.11-slim-trixie
RUN apt-get update && apt-get install -y --no-install-recommends curl && rm -rf /var/lib/apt/lists/*
COPY oha /usr/local/bin/oha
CMD ["sleep", "infinity"]
