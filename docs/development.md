# Development

## Environment

Enter the Nix development shell for Go and Git:

```sh
nix develop
```

Without Nix, install Go 1.22+ and Git.

## Build, check, and test

```sh
make build          # build binary
make install        # install binary
make fmt            # format Go sources with gofmt
make check          # static checks (go vet, formatting)
make test           # run Go tests (go test -race ./...)
```

Or run Go commands directly:

```sh
go test -race ./...
go vet ./...
go run . --reachable
```

## Contributing

Issues and pull requests are welcome. Keep changes focused and include regression tests in `scan_test.go` for parser or link-resolution changes. CI runs on Linux, macOS, and Windows.
