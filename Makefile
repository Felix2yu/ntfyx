# ntfyx —— 目标约定见 Felix2yu/.github/docs/makefile.md
# 本仓为 macOS Swift 客户端、无 Dockerfile，docker 目标豁免（见仓库登记 NO_DOCKER）。
# 可保留自有目标：run、open-xcode、open-vscode。

SWIFT := swift
PKG_NAME := ntfyx

SWIFT_BUILD_FLAGS ?=
SWIFT_RUN_FLAGS ?=
SWIFT_TEST_FLAGS ?=

.PHONY: help build dev run test lint lint-strict fmt clean open-xcode open-vscode

help:
	@echo "Makefile targets:"
	@echo "  make build        编译（swift build）"
	@echo "  make dev          运行客户端（等同 make run）"
	@echo "  make run          运行可执行文件（swift run）"
	@echo "  make test         测试（swift test）"
	@echo "  make lint         编译期类型检查（swift build）"
	@echo "  make lint-strict  追加 xcrun swift-format lint --strict（存量告警未清零）"
	@echo "  make fmt          xcrun swift-format format -i 写回"
	@echo "  make clean        swift package clean"
	@echo "  make open-xcode   打开 Xcode workspace/project，否则 xed ."
	@echo "  make open-vscode  在 VS Code 中打开仓库"

# Build using SwiftPM
build:
	@echo "Building package..."
	@$(SWIFT) build $(SWIFT_BUILD_FLAGS)

dev:
	@$(MAKE) run

lint: build

lint-strict: lint
	xcrun swift-format lint -r --strict Sources Tests

fmt:
	xcrun swift-format format -i -r Sources Tests

# Clean build artifacts
clean:
	@echo "Cleaning..."
	@$(SWIFT) package clean

# Run the executable via SwiftPM
run:
	@echo "Running $(PKG_NAME)..."
	@$(SWIFT) run $(SWIFT_RUN_FLAGS) $(PKG_NAME)

# Run tests via SwiftPM
test:
	@echo "Running tests..."
	@$(SWIFT) test $(SWIFT_TEST_FLAGS)

# Open Xcode workspace/project if present, otherwise open package with xed (if available)
open-xcode:
	@echo "Locating Xcode workspace/project..."
	@XWORKSPACE=$$(ls *.xcworkspace 2>/dev/null | head -n1 || true); \
	if [ -n "$$XWORKSPACE" ]; then \
		echo "Opening workspace: $$XWORKSPACE"; open "$$XWORKSPACE"; \
	else \
		XPROJ=$$(ls *.xcodeproj 2>/dev/null | head -n1 || true); \
		if [ -n "$$XPROJ" ]; then \
			echo "Opening project: $$XPROJ"; open "$$XPROJ"; \
		else \
			if command -v xed >/dev/null 2>&1; then \
				echo "No Xcode project found — opening package in Xcode via xed ."; \
				xed .; \
			else \
				echo "No Xcode project/workspace found and 'xed' is not available."; \
				echo "Open the Package.swift in Xcode manually or generate an Xcode project."; \
				exit 1; \
			fi; \
		fi; \
	fi

# Open repository in VS Code (prefers 'code' CLI if available, falls back to opening the app)
open-vscode:
	@if command -v code >/dev/null 2>&1; then \
		echo "Opening in VS Code (code .)"; \
		code .; \
	else \
		echo "'code' CLI not found — attempting to open VS Code application"; \
		open -a "Visual Studio Code" . || (echo "Failed to open VS Code. Install 'code' CLI from the Command Palette in VS Code." && exit 1); \
	fi
