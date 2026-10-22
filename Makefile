# Redirige el comando "make" simple hacia el Makefile.qemu compilando el main.
all:
	make -f Makefile.qemu SRC=src/main.s

clean:
	make -f Makefile.qemu clean