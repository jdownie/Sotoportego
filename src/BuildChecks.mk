## Shared build checks for every Sotoportego binary, then the Haiku engine.
##
## Included at the END of each Makefile in src/* in place of the makefile-engine
## include, so that a fresh Haiku install gets one actionable line instead of a
## confusing failure deep in a parser or a missing-file error for a path nobody
## has seen before.

# 1) The engine comes from haiku_devel, which is NOT in the standard installer
#    image — Haiku's own build recipe adds it only to bootstrap images
#    (build/jam/images/HaikuImage, "if $(HAIKU_BUILD_TYPE) = bootstrap"). Same
#    package supplies the private headers the GUI needs.
DEVEL_DIRECTORY := \
	$(shell findpaths -r "makefile_engine" B_FIND_PATH_DEVELOP_DIRECTORY)
ifeq ($(strip $(DEVEL_DIRECTORY)),)
$(error no makefile-engine found -- on a fresh Haiku install run: pkgman install haiku_devel)
endif

# 2) A 32-bit *hybrid* image defaults to the legacy gcc 2.95, which cannot parse
#    this code (C++11 lambdas, e.g. VPNGateFetcher.cpp) and would also link
#    against BeOS stdc++.r4. The top-level Makefile re-runs itself under
#    'setarch x86' to get the modern compiler; a direct build of one directory
#    stops here instead of emitting a cascade of bogus parser errors.
CC_MAJOR := $(shell cc -dumpversion 2>/dev/null | cut -d. -f1)
ifeq ($(strip $(CC_MAJOR)),2)
ifdef SOTO_RELAUNCHED
# The top-level Makefile already tried to switch arches, so this image simply
# has no modern compiler -- typically a fresh install without haiku_devel.
$(error still gcc 2.95 under 'setarch x86' -- this image has no modern compiler; run: pkgman install haiku_devel)
else
$(error 'cc' here is gcc 2.95, which cannot build this code -- use: setarch x86 make)
endif
endif

## Include the Makefile-Engine.
include $(DEVEL_DIRECTORY)/etc/makefile-engine
