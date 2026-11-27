APP := md-orphans
BIN := bin/$(APP)
PREFIX ?= $(HOME)/.local
INSTALL_BIN := $(PREFIX)/bin/$(APP)

.PHONY: help build install fmt check test clean

help:
	@printf "targets:\n"
	@printf "  make build   build binary\n"
	@printf "  make install install binary to $(PREFIX)/bin\n"
	@printf "  make fmt     format go code\n"
	@printf "  make check   verify formatting and run go vet\n"
	@printf "  make test    run tests with race detector\n"
	@printf "  make clean   remove build output\n"

build:
	@mkdir -p bin
	go build -o $(BIN) .

install: build
	@mkdir -p $(PREFIX)/bin
	install -m 755 $(BIN) $(INSTALL_BIN)

fmt:
	gofmt -w $$(find . -type f -name '*.go')

check:
	@unformatted=$$(gofmt -l $$(find . -type f -name '*.go')); \
		if [ -n "$$unformatted" ]; then echo "Unformatted Go files:"; echo "$$unformatted"; exit 1; fi
	go vet ./...

test:
	go test -race ./...

clean:
	rm -rf bin
