SVDTOOLS ?= svdtools
SVD2RUST ?= svd2rust

WORK := target/generate
VENDOR_SVD := svd/vendor/GD32L23x.svd
NORMALIZED_SVD := $(WORK)/GD32L23x.svd
PATCHED_SVD := $(WORK)/gd32l233.svd
DEVICE_PATCH := devices/gd32l233.yaml
GENERATED := $(WORK)/gd32l233

.PHONY: all patch generate check
all: generate

$(NORMALIZED_SVD): $(VENDOR_SVD) Makefile
	mkdir -p $(WORK)
	# Fix nonstandard access values before svdtools parses the vendor XML.
	sed -e 's@<access>read</access>@<access>read-only</access>@g' \
	    -e 's@<access>write</access>@<access>write-only</access>@g' $< > $@.tmp
	mv $@.tmp $@

patch: $(NORMALIZED_SVD)
	$(SVDTOOLS) patch $(DEVICE_PATCH) $(PATCHED_SVD).tmp
	mv $(PATCHED_SVD).tmp $(PATCHED_SVD)

generate: patch
	mkdir -p $(GENERATED) src/gd32l233
	$(SVD2RUST) --target cortex-m --edition 2024 --make-mod --generic-mod \
	    --reexport-interrupt --ident-formats-theme legacy \
	    -i $(PATCHED_SVD) -o $(GENERATED)
	rustfmt --edition 2024 $(GENERATED)/mod.rs $(GENERATED)/generic.rs
	cp $(GENERATED)/mod.rs $(GENERATED)/device.x src/gd32l233/
	cp $(GENERATED)/generic.rs src/generic.rs

check: generate
	cargo check --target thumbv8m.base-none-eabi --features gd32l233,rt,critical-section
