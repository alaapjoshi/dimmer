.PHONY: install run test lint release clean

APP := build/Dimmer.app
MACOS := $(APP)/Contents/MacOS
RESOURCES := $(APP)/Contents/Resources
SOURCES := Sources/DimmerLogic.swift Sources/DimmerApp.swift
VERSION := 1.0.0

all: app

app:
	mkdir -p $(MACOS) $(RESOURCES)
	swiftc -O $(SOURCES) -o $(MACOS)/Dimmer
	cp Info.plist $(APP)/Contents/Info.plist
	codesign --force --sign - $(APP)

install: app
	rm -rf /Applications/Dimmer.app
	ditto $(APP) /Applications/Dimmer.app

run: app
	open $(APP)

test: app
	$(MACOS)/Dimmer --selftest
	swiftc Sources/DimmerLogic.swift tests/DimmerGeometryTests.swift tests/DimmerGeometryTestRunner.swift -o build/dimmer-tests
	./build/dimmer-tests

lint:
	mkdir -p build
	swiftc -warnings-as-errors $(SOURCES) -o build/dimmer-lint

release: app
	mkdir -p dist
	rm -f dist/Dimmer-$(VERSION).zip
	ditto -c -k --sequesterRsrc --keepParent $(APP) dist/Dimmer-$(VERSION).zip
	shasum -a 256 dist/Dimmer-$(VERSION).zip

clean:
	rm -rf build dist
