.PHONY: all check install
all: bloody-restish

# Only the generated workspace is changed. The package cache stays pristine.
build/native/.ready: src native tls prepare $(wildcard src/*.blood native/*.blood tls/*.blood prepare/*.blood) package.blood package.lock Makefile
	blood pkg fetch
	test ! -L build && test ! -L build/native
	rm -rf build/native/app build/native/pkg
	cd prepare && blood run
	touch $@

bloody-restish: build/native/.ready
	cd build/native && blood build bloody_restish.main --release --offline -o ../../bloody-restish

check: bloody-restish
	cd prepare && blood check && blood lint && blood test --engine native
	cd build/native && blood check app --offline && blood lint app && blood test app --engine native --offline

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
ci: check check-signer check-fixtures check-plugins check-redact

.PHONY: check-fixtures compare
RESTISH ?= $(shell command -v restish)

build/bench: bench $(wildcard bench/*.blood) Makefile
	mkdir -p build
	cd bench && blood build --release -o ../build/bench

check-fixtures: check-bench bloody-restish
	./build/bench --fixtures ./bloody-restish

compare: build/bench bloody-restish
	test -n "$(RESTISH)" || { echo "Set RESTISH to the path to Restish 2.3.0" >&2; exit 2; }
	./build/bench --compare ./bloody-restish "$(RESTISH)"

check-bench: build/bench
	cd bench && blood check && blood lint && blood test --engine native

check-plugins: csv-plugin signer redact
	./bloody-restish plugin debug ./build/restish-csv
	./bloody-restish plugin debug ./build/restish-pkcs11
	./bloody-restish plugin debug ./build/restish-redact

.PHONY: redact check-redact
redact:
	mkdir -p build
	cd plugins/redact && blood build --release -o ../../build/restish-redact

check-redact: redact
	cd plugins/redact && blood check && blood lint && blood test --engine native
