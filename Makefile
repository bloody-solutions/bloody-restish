.PHONY: all check install
all: bloody-restish

bloody-restish: $(wildcard src/*.blood) package.blood package.lock Makefile
	blood build --release -o ./bloody-restish

check: bloody-restish
	blood check
	blood lint
	blood test --engine native

PREFIX ?= $(HOME)/.local
install: bloody-restish
	install -d "$(DESTDIR)$(PREFIX)/bin"
	install -m 755 bloody-restish "$(DESTDIR)$(PREFIX)/bin/bloody-restish"

.PHONY: signer check-signer
signer:
	mkdir -p build
	cd plugins/pkcs11 && blood build --release -o ../../build/restish-pkcs11

check-signer: signer
	cd plugins/pkcs11 && blood check && blood lint && blood test --engine native

.PHONY: csv-plugin
csv-plugin: bloody-restish
	mkdir -p build
	cp bloody-restish build/restish-csv

# Each package has its own build graph. Reuse the release binaries for protocol checks.
.PHONY: ci check-bench check-plugins
ci: check check-signer check-bench check-plugins

check-bench:
	cd bench && blood check && blood lint && blood test --engine native

check-plugins: csv-plugin signer
	./bloody-restish plugin debug ./build/restish-csv
	./bloody-restish plugin debug ./build/restish-pkcs11
