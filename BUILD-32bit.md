# Building Sotoportego on 32-bit Haiku (x86)

Sotoportego builds and runs on 32-bit Haiku too. The top-level `make` takes care
of the toolchain switch by itself; this page explains what it is doing, and what
to type when you build a single directory by hand.

## Why `setarch x86`?

The standard 32-bit Haiku image is a **"hybrid" (gcc2h)** system: the legacy
**gcc2** is the *primary* compiler and a **modern gcc** is the *secondary* one.
Sotoportego uses modern C++, which **gcc2 cannot compile**. `setarch x86`
switches your shell to the secondary (modern) toolchain, so the build uses the
right compiler — and the top-level Makefile now detects the legacy default and
re-runs itself under it, so a plain `make` works either way. Build one directory
directly (`make -C src/server`) and you still need the prefix yourself.

## 1. Confirm you're on 32-bit Haiku

```
getarch
```

`getarch` reports the architecture of your current shell:

* **`x86_gcc2`** → you're on the standard 32-bit (hybrid) image. This is the
  usual case; keep going and use `setarch x86` as shown below.
* **`x86`** → you're on a 32-bit image where the modern gcc is already primary.
  You can build directly; the `setarch x86` prefix is harmless, so the steps
  below still work as-is.
* **`x86_64`** → you're on 64-bit. This guide isn't for you; use the normal
  [Build section of the README](README.md#build).

## 2. Install the build dependencies

You need the development package, `git`, and the OpenSSL 3 **development**
package for the secondary (x86) architecture:

```
pkgman install haiku_devel git openssl3_x86_devel
```

`haiku_devel` is the one people miss: it is **not** in the standard installer
image (Haiku adds it only to bootstrap images), and it is what provides
`makefile-engine`, the compilers and the headers the GUI builds against. Without
it, `make` stops with `no makefile-engine found`.

On a hybrid system, packages for the secondary architecture carry the **`_x86`**
suffix, which is why it's `openssl3_x86_devel` and not `openssl3_devel`. If
`pkgman` says it can't find that exact name, list what's available and pick the
`openssl3…x86…devel` one:

```
pkgman search openssl3
```

(On a non-hybrid x86 image, drop the suffix: `pkgman install openssl3_devel`.)

## 3. Get the source

```
git clone https://github.com/atomozero/Sotoportego.git
cd Sotoportego
```

## 4. Build

Just:

```
make
```

On a hybrid image the top-level Makefile sees that the default `cc` is gcc 2.95
and re-runs itself under `setarch x86`, printing
`note: 'cc' is gcc … on this image; building with 'setarch x86'`. Giving the
prefix yourself (`setarch x86 make`) still works and does the same thing without
the note; it is also what to use if you build one directory directly
(`setarch x86 make -C src/server`).

This builds the daemon, the CLI and the GUI. The binaries land in each
subdirectory's `objects.x86-cc<version>-release/` folder (for example
`objects.x86-cc15-release` — the `cc<version>` part is the compiler that was
used, so a `cc2` directory means the legacy toolchain got through somehow). To
start clean later:

```
make clean
```

## 5. (Optional) Build an installable package

```
setarch x86 ./scripts/make-hpkg.sh
```

The script names the file after the image's **package** architecture, which on a
hybrid image is `x86_gcc2` — even though `setarch x86` has put your shell on the
`x86` *toolchain*. So expect `dist/sotoportego-<version>-x86_gcc2.hpkg`, and that
is correct: it matches how HaikuPorts labels its own secondary-arch builds for
this image (`openvpn_x86-<version>-x86_gcc2.hpkg`). Build directories keep using
the toolchain name (`objects.x86-cc15-release`); the two are different things.
Install it with:

```
pkgman install dist/sotoportego-*-x86.hpkg
```

…or drop the `.hpkg` into `~/config/packages/`.

## 6. Run

If you didn't build the package, launch the GUI straight from the build folder:

```
./src/gui/objects.x86-*-release/Sotoportego
```

It starts the background daemon automatically.

## Troubleshooting

* **`Makefile: … *** 'cc' is gcc 2.95, which cannot build this code`** → you are
  building one directory directly, or the automatic switch was skipped. Run
  `setarch x86 make`, or `setarch x86 make -C src/server`. If instead it says
  `still gcc 2.95 under 'setarch x86'`, the image has no modern compiler at all —
  install the development package (`pkgman install haiku_devel`).
* **C++ errors from an older checkout** (unknown types, `-std=` complaints,
  template failures) → gcc2 compiled the code. The object directory name records
  which toolchain ran: `objects.x86-cc2-release` is GCC 2.95,
  `objects.x86-cc15-release` is the modern one. A single lambda is enough to
  produce a cascade ending in `parse error before '['` plus bogus "undeclared"
  and "At top level" errors — only the first message is real.
* **Linker error: `cannot find -lcrypto` / `-lssl`** → the OpenSSL 3 devel
  package for x86 is missing. The Makefiles now check for it up front and print
  the `pkgman install` line to run (see step 2).
* **`pkgman install` says `package sotoportego-… is not installable`**, with no
  dependency detail → the package is labelled `architecture=x86`. On a hybrid
  image that label has to be the image's *primary* architecture (`x86_gcc2`)
  even though the binaries came from the secondary toolchain; `make-hpkg.sh`
  now derives it with `getarch -p`. Rebuild it.
* **`make-hpkg.sh` refuses with `'cc' is gcc2`** → you ran it without
  `setarch x86`. It stops up front instead of building, and possibly packaging,
  gcc2 output.
