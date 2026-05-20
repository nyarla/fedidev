DOCKER_HOST := unix:///run/user/$(shell id -u)/podman/podman.sock

all: gotosocial

.PHONY: gotosocial

gotosocial:
	test ! -e src/gotosocial/gotosocial || rm src/gotosocial/gotosocial
	(cd src/gotosocial && VERSION=git ./scripts/build.sh) || exit 1
	env DOCKER_HOST=$(DOCKER_HOST) arion build gotosocial
