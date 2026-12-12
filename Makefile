SERVICES := $(wildcard services/*/)

.PHONY: build test fmt lint clean

build test fmt lint clean:
	@for d in $(SERVICES); do \
		$(MAKE) -C "$$d" $@ || exit 1; \
	done