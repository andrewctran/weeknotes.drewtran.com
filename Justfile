[private]
default:
    @just --list

# Serve the site at http://localhost:3000, rebuilding and reloading on save.
dev:
    bin/rheo watch . --open --html

# Build the deployable site into build/html.
build:
    bash build.sh

# Start this week's notes as content/<week>.typ, e.g. content/26w51.typ.
new-week:
    @bash bin/new-week

# Remove build/.
clean:
    rm -rf build
