## Top-level convenience Makefile.
##
## The Haiku makefile-engine builds one binary per Makefile, so each binary has
## its own Makefile under src/. This recurses into them.

SUBDIRS = src/server src/cli src/gui

# A 32-bit *hybrid* Haiku image ships the legacy gcc 2.95 as its default
# compiler, and that compiler cannot build this code: C++11 lambdas collapse its
# parser into a cascade of bogus errors, and makefile-engine would also select
# BeOS stdc++.r4 for the link. The fix a person would type is 'setarch x86', so
# do exactly that here and let a plain `make` work on either image.
#
# SOTO_RELAUNCHED makes the switch happen once. If the secondary toolchain is
# missing (a fresh install without haiku_devel), the sub-Makefiles say so
# instead of looping.
CC_MAJOR := $(shell cc -dumpversion 2>/dev/null | cut -d. -f1)
TOOLCHAIN :=
ifeq ($(strip $(CC_MAJOR)),2)
ifeq ($(SOTO_RELAUNCHED),)
TOOLCHAIN := SOTO_RELAUNCHED=1 setarch x86
$(info note: 'cc' is gcc $(shell cc -dumpversion 2>/dev/null) on this image; building with 'setarch x86')
endif
endif

.PHONY: all clean $(SUBDIRS)

all: $(SUBDIRS)

$(SUBDIRS):
	$(TOOLCHAIN) $(MAKE) -C $@

clean:
	@for dir in $(SUBDIRS); do \
		$(TOOLCHAIN) $(MAKE) -C $$dir clean; \
	done
