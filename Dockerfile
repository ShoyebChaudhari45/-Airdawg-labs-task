FROM python:3.11-slim

WORKDIR /app

RUN apt-get update && apt-get install -y \
    jq \
    coreutils \
    && rm -rf /var/lib/apt/lists/*

COPY . .

RUN mkdir -p /data/logs /output

CMD ["bash"]
