PYTHON ?= python3
CFLAGS ?= -O2 -Wall -Wextra

ifndef OUT
OUT := build/$(shell $(CXX) -dumpmachine)
endif

PACKAGE := amd-native-final
BUILDER := amd-embedded/build.py
ARCHIVE := $(OUT)/libamd_embedded.a
HEADERS := $(wildcard $(PACKAGE)/include/*.h)

.PHONY: all example check verify
all: $(ARCHIVE)
example: $(OUT)/example

verify:
	cd "$(PACKAGE)" && sha256sum --check --strict --quiet SHA256SUMS

$(ARCHIVE): $(BUILDER) amd-embedded/loaders.patch amd-embedded/psampler_amd_assets.hpp $(PACKAGE)/SHA256SUMS | verify
	"$(PYTHON)" "$(BUILDER)" "$(PACKAGE)" "$@" --cc "$(CC)" --cxx "$(CXX)" --ar "$(AR)"

vpath %.c $(PACKAGE)/examples $(PACKAGE)/tests

$(OUT)/%.o: %.c $(HEADERS) | $(OUT)
	$(CC) $(CFLAGS) -std=c11 -I"$(PACKAGE)/include" -c "$<" -o "$@"

$(OUT)/%: $(OUT)/%.o $(ARCHIVE)
	$(CXX) -static -pthread "$<" "$(ARCHIVE)" -o "$@"

$(OUT):
	mkdir -p "$@"

check: $(OUT)/abi_test $(OUT)/batch_abi_test
	"$(OUT)/abi_test" . model/model.ort -
	"$(OUT)/batch_abi_test" . model/model.ort -
