.PHONY: all build test lint check web deploy clean

# Building ./cmd/locmaf as a package makes Go embed the version from git, which -version reports.
# The -X flags are for builds from a source archive, without git, where packagers replace the git commands.
LDFLAGS = -X github.com/Eyevinn/locmaf/internal.commitVersion=$$(git describe --tags --always HEAD) -X github.com/Eyevinn/locmaf/internal.commitDate=$$(git log -1 --format=%ct)

all: build test

build:
	go build ./...
	go build -ldflags "$(LDFLAGS)" -o out/locmaf ./cmd/locmaf

test:
	go test ./...

lint:
	golangci-lint run

check: lint test

web:
	cd web && npm run build

deploy: web
	./update_site.sh

# web/assets/social-preview.png is the social preview of the repository: a gopher and the logo on a card, at the 1280x640
# that GitHub asks for. GitHub has no API for it, so a new one is uploaded by hand in the repository settings.
web/assets/social-preview.png: web/assets/social-preview.svg web/assets/logomark-dark.svg
	rsvg-convert -o $@ $<

clean:
	rm -rf web/public out
