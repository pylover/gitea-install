VERSION ?= $(shell sed -n 's/^version=//p' install.sh)

.PHONY: all
all: install


.PHONY: install
install:
	./install.sh


.PHONY: uninstall
uninstall:
	./uninstall.sh


.PHONY: dist
dist:
	mkdir -p dist
	tar --exclude='./.git' --exclude='./dist' --exclude='./dl' \
		--exclude='./vars.sh' --exclude='./vars.*.sh' \
		--transform='s,^\./,gitea-install/,' \
		-czf dist/gitea-install-$(VERSION).tar.gz .


.PHONY: clean
clean:
	rm -rf -- dist
