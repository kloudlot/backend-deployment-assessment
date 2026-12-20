
# Build stage
FROM golang:1.25.1-alpine AS builder

WORKDIR /src

RUN apk add --no-cache git ca-certificates

# Copy Go dependency manifests first for layer caching
COPY much-to-do/Server/MuchToDo/go.mod \
     much-to-do/Server/MuchToDo/go.sum ./

RUN go mod download

# Copy application source
COPY much-to-do/Server/MuchToDo/ ./

# Build a static Linux binary
RUN CGO_ENABLED=0 GOOS=linux go build \
    -trimpath \
    -ldflags="-s -w" \
    -o /out/much-to-do ./cmd/api

# Runtime stage
FROM alpine:3.22

RUN apk add --no-cache ca-certificates wget \
    && addgroup -S app \
    && adduser -S -G app app

WORKDIR /app

COPY --from=builder /out/much-to-do /app/much-to-do

RUN chown -R app:app /app

USER app

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s \
    --start-period=20s --retries=3 \
    CMD wget -qO- http://127.0.0.1:8080/health || exit 1

ENTRYPOINT ["/app/much-to-do"]
