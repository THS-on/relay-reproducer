KDIR  ?= /lib/modules/$(shell uname -r)/build
CFLAGS = -O2 -Wall -Wextra -std=c11

all: module client

module:
	$(MAKE) -C $(KDIR) M=$(CURDIR)/mod modules

client: client/relay_repro_client.c
	$(CC) $(CFLAGS) -o client/relay_repro_client client/relay_repro_client.c

clean:
	$(MAKE) -C $(KDIR) M=$(CURDIR)/mod clean
	rm -f client/relay_repro_client

.PHONY: all module client clean
