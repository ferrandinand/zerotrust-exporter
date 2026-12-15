# Build stage
# Floating patch tag, so rebuilds pick up Go security releases
FROM golang:1.27-alpine AS build

WORKDIR /app

# Dependencies are cached unless go.mod or go.sum change
COPY go.mod go.sum ./
RUN go mod download

COPY . .

# Static binary, so it can run in an image without libc
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /zerotrust-exporter .

# Runtime stage: no shell or package manager, only CA certificates and tzdata
FROM gcr.io/distroless/static-debian13:nonroot

COPY --from=build /zerotrust-exporter /zerotrust-exporter

EXPOSE 9184

# Configured through environment variables (see README); flags can be appended
ENTRYPOINT ["/zerotrust-exporter"]
