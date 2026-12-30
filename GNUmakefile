# SPDX-FileCopyrightText: 2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# The Unix contract for a library that ships no program. SwiftPM builds a
# dependency from source, so `install` places the sources under PREFIX, where
# a package can use them with `.package(path:)`.
PREFIX ?= /usr/local
DESTDIR ?=
SOURCE_DIR = $(DESTDIR)$(PREFIX)/share/swift/SwiftCoreWave

include Makefile

.DEFAULT_GOAL := all
.PHONY: all install uninstall

all:
	$(SWIFT) build -c release

install:
	install -d "$(SOURCE_DIR)"
	git ls-files -z Package.swift LICENSE LICENSE-APACHE LICENSE-MIT Sources | while IFS= read -r -d '' f; do \
	  install -d "$(SOURCE_DIR)/$$(dirname "$$f")" && install -m 0644 "$$f" "$(SOURCE_DIR)/$$f"; done

uninstall:
	rm -rf "$(SOURCE_DIR)"
