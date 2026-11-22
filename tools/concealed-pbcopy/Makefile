all: install

prepare:
	mkdir -p ~/.local/libexec/pass-concealed

install: prepare
	swiftc -O concealed-pbcopy.swift -o ~/.local/libexec/pass-concealed/pbcopy
