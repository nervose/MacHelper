# Makefile for MacHelper

.PHONY: all build clean help

# Default target
all: build

help:
	@echo "MacHelper build commands:"
	@echo "  make build    - Run build.sh to produce MacHelper_v1.0.zip"
	@echo "  make clean    - Remove local ZIPs, archives, and temp directories"
	@echo "  make help     - Show this help message"

# Wraps build.sh
build:
	@echo "Starting automated build..."
	@chmod +x build.sh
	@./build.sh

# Clean targets
clean:
	@echo "Cleaning build artifacts..."
	rm -rf *.xcarchive
	rm -rf Export/
	rm -f *.zip
	rm -f ExportOptions.plist
	@echo "Clean complete."
