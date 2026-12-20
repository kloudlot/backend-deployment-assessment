
# Build stage
FROM golang:1.25.1 AS builder

WORKDIR /src

# Copy dependency manifests first for better layer caching
COPY much-to-do/Server/MuchToDo/go.mod much-to-do/Server/MuchToDo/go.sum ./

RUN go mod download

# Copy application source
COPY much-to-do/Server/MuchToDo/ ./

# Build static Go binary
RUN CGO_ENABLED=0 GOOS=linux go build \
    -trimpath \
    -ldflags="-s -w" \
    -o /out/much-to-do ./cmd/api

# Runtime stage
FROM alpine:3.22

WORKDIR /app

# Create an unprivileged application user
RUN addgroup -S app && adduser -S -G app app

# Copy binary and trusted CA certificates
COPY --from=builder /out/much-to-do /app/much-to-do
COPY --from=builder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/

RUN chown app:app /app/much-to-do

USER app

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
    CMD wget -qO- http://127.0.0.1:8080/health || exit 1

ENTRYPOINT ["/app/much-to-do"]
