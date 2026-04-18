# Galène — built from the ON6ZQ branch (patches already applied to source)
FROM golang:1.22-bookworm AS build

WORKDIR /src

RUN apt-get update && apt-get install -y --no-install-recommends \
    nodejs npm wget ca-certificates tar \
    && rm -rf /var/lib/apt/lists/*

# Copy the already-patched source tree
COPY . .

# Install background-blur libraries (mediapipe)
RUN mkdir -p /tmp/mediapipe && \
    cd /tmp/mediapipe && \
    npm pack @mediapipe/tasks-vision && \
    tar xzf mediapipe-tasks-vision-*.tgz && \
    rm -rf /src/static/third-party/tasks-vision && \
    mv package /src/static/third-party/tasks-vision && \
    mkdir -p /src/static/third-party/tasks-vision/models && \
    wget -O /src/static/third-party/tasks-vision/models/selfie_segmenter.tflite \
      https://storage.googleapis.com/mediapipe-models/image_segmenter/selfie_segmenter/float16/latest/selfie_segmenter.tflite

# Build server + admin tool
RUN CGO_ENABLED=0 go build -ldflags='-s -w' -o /out/galene ./galene.go && \
    (cd galenectl && CGO_ENABLED=0 go build -ldflags='-s -w' -o /out/galenectl)

# ── runtime ─────────────────────────────────────────────────────────────────
FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates tini \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt/galene

COPY --from=build --chown=1001:1001 /out/galene      /opt/galene/galene
COPY --from=build --chown=1001:1001 /out/galenectl   /usr/local/bin/galenectl
COPY --from=build --chown=1001:1001 /src/static      /opt/galene/static

RUN mkdir -p /data /groups && chown 1001:1001 /opt/galene /data /groups

USER 1001:1001

ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["/opt/galene/galene"]
