## Haiku Generic Makefile v2.6 ##
##
## Builds the Sotoportego daemon (sotoportego_server).

# The name of the binary.
NAME = sotoportego_server

# The type of binary, must be one of:
#	APP:	Application
#	SHARED:	Shared library or add-on
#	STATIC:	Static library archive
#	DRIVER: Kernel driver
TYPE = APP

# If you plan to use localization, specify the application's MIME signature.
APP_MIME_SIG = application/x-vnd.VePro-SotoportegoServer

# Source files. Shared code under common/ and the backends under backend/ are
# compiled straight into the daemon.
SRCS = \
	main.cpp \
	SotoportegoServer.cpp \
	ProfileStore.cpp \
	GeoLookup.cpp \
	VPNGateFetcher.cpp \
	../backend/VPNBackend.cpp \
	../backend/OpenVPNBackend.cpp \
	../backend/OpenVPNManagement.cpp \
	../backend/TunDevice.cpp \
	../backend/WireGuardBackend.cpp \
	../backend/WireGuardCrypto.cpp \
	../backend/tailscale/TailscaleBackend.cpp \
	../backend/tailscale/TSIdentity.cpp \
	../backend/tailscale/TSNoise.cpp \
	../backend/tailscale/TSControl.cpp \
	../backend/tailscale/TSControlClient.cpp \
	../backend/tailscale/TSControlConn.cpp \
	../backend/tailscale/TSControlSession.cpp \
	../backend/tailscale/TSHttp2.cpp \
	../backend/tailscale/TSHpack.cpp \
	../backend/tailscale/TSRegister.cpp \
	../backend/tailscale/TSMap.cpp \
	../backend/tailscale/TSJson.cpp \
	../backend/tailscale/TSNetmap.cpp \
	../backend/tailscale/NaClBox.cpp \
	../backend/tailscale/TSStun.cpp \
	../backend/tailscale/TSDisco.cpp \
	../backend/tailscale/TSDerp.cpp \
	../backend/tailscale/MagicSock.cpp \
	../backend/tailscale/WGPeer.cpp \
	../backend/tailscale/PeerPath.cpp \
	../backend/tailscale/TSMagicDns.cpp \
	../backend/tailscale/TSPeerSet.cpp \
	../backend/tailscale/TSSessionState.cpp \
	../backend/tailscale/TSTls.cpp \
	../backend/tailscale/TSBackoff.cpp \
	../backend/tailscale/TSRoutes.cpp \
	../common/OpenVPNConfigParser.cpp \
	../common/WireGuardConfigParser.cpp \
	../common/WireGuardRoutes.cpp \
	../common/CountryCentroids.cpp \
	../common/TSConfig.cpp \
	../common/VPNProfile.cpp \
	../common/VPNState.cpp \
	../common/VPNStats.cpp

# Resource definition files. NOTE: the variable read by makefile-engine is
# RDEFS (plural); using the wrong name silently skips the resource compile.
RDEFS = Sotoportego_server.rdef
RSRCS =

# Libraries to link against. libbe provides BApplication / BMessage / etc.;
# libnetwork carries the POSIX socket API the backends use; libcrypto (OpenSSL)
# provides X25519 and ChaCha20-Poly1305 for the WireGuard handshake; libssl is
# the TLS client transport for the Tailscale control channel and DERP.
# $(STDCPPLIBS) pulls in libstdc++/libsupc++ — the makefile-engine links with
# `cc`, which does not add the C++ runtime itself.
# OpenSSL 3 is a real dependency, not an optional one: libcrypto gives the
# WireGuard/Tailscale crypto and libssl the control-channel TLS. On a hybrid
# image the usable libraries come from the _x86-suffixed package (a primary-arch
# openssl3 is built with the legacy compiler), so probe both paths and name the
# right package rather than letting the link die with "cannot find -lcrypto".
HAVE_LIBCRYPTO := \
	$(shell ls /boot/system/develop/lib/x86/libcrypto.so /boot/system/develop/lib/libcrypto.so 2>/dev/null | head -n 1)
ifeq ($(strip $(HAVE_LIBCRYPTO)),)
$(error no libcrypto for this arch -- run: pkgman install openssl3_x86_devel on a hybrid image, or pkgman install openssl3_devel on 64-bit)
endif

LIBS = be network crypto ssl $(STDCPPLIBS)

# Additional paths to directories following the standard libXXX.so layout.
LIBPATHS =

# Additional paths to look for system headers.
SYSTEM_INCLUDE_PATHS =

# Additional paths to look for local headers.
LOCAL_INCLUDE_PATHS = ../common ../backend ../backend/tailscale

# Level of optimization: NONE, SOME or FULL. The engine matches uppercase only, so
# a lowercase value silently falls through to FULL (-O3).
OPTIMIZE := SOME

# Locales.
LOCALES =

# Preprocessor symbols to define.
DEFINES =

# Warning level: ALL or NONE, uppercase only -- anything else emits neither -Wall nor
# -w (i.e. the compiler defaults), so this is not a cosmetic difference.
WARNINGS = ALL

# Keep debugging symbols in the image (yes/no via SYMBOLS/DEBUGGER).
SYMBOLS :=
DEBUGGER :=

# Extra compiler/linker flags.
COMPILER_FLAGS =
LINKER_FLAGS =

# The version of the application.
APP_VERSION :=

# (DRIVER only) where the driver lives.
DRIVER_PATH =

## Shared checks (haiku_devel present, not the legacy gcc2) + the Makefile-Engine.
include ../BuildChecks.mk
