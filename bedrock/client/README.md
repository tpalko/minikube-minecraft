# mcpelauncher — Minecraft Bedrock fails to load (missing `@LIBC` symbols)

Root-cause analysis and fix for `mcpelauncher-client` crashing on load with
Minecraft Bedrock **1.26.33.1** on Gentoo.

Two symbols were missing from the shim for this MC version:
`pthread_sigmask` and `ldiv`. Both are fixed by the single patch in this folder.

## Status (2026-07-26)

**Partially resolved — the shim symbol fixes work, but 1.26.33.1 still does not
launch.** Current state:

- ✅ **Shim gaps fixed.** With `pthread_sigmask` + `ldiv` added, *all* native
  libraries load — no more "cannot locate symbol" errors. A scan of all 9
  shipped `.so` files confirms these were the only two missing `@LIBC` symbols.
- ❌ **Now crashes inside the game's own native startup** (SIGSEGV / exit code
  11), *after* window creation and library loading, at the "Loading Minecraft
  library" stage. The fault lands in the `libminecraftpe.so` /
  `libPlayFabMultiplayer.so` mapped region — **not** in our shim, and **not**
  fixable by adding more shim symbols.

**Why the crash can't be pinned precisely:** the Android `.so` files ship
**without unwind info (CFI)**, so gdb falls back to stack-scanning. The reported
frame addresses land mid-instruction and are partly stale stack data, not a
reliable call chain. All we can say for certain is that it dies in the game's
native init, not in a symbol lookup.

**Upstream context:** Minecraft **1.26.x is not reliably supported** by
mcpelauncher. Multiple open, unresolved crash-on-startup issues exist for 1.26.x
(exit code 11) at various points, with no documented fixes or workarounds. These
builds also ship `libpairipcore.so` (Google Play's PAIRIP anti-tamper layer),
which is part of why recent versions are hard to run. See:
- https://github.com/minecraft-linux/mcpelauncher-manifest/issues/1679 (1.26.0.2)
- https://github.com/minecraft-linux/mcpelauncher-manifest/issues/1819 (1.26.13.1)
- https://github.com/minecraft-linux/mcpelauncher-manifest/issues/1740 (1.26.10.4, exit code 11)
- https://github.com/minecraft-linux/mcpelauncher-manifest/issues/1364 (1.21.111.1, libpairipcore)

**Update (2026-07-27): confirmed PAIRIP is the wall.** Tried **1.21.132.1** as a
fallback — it crashes with the *identical* signature (SIGSEGV in a launcher
trampoline called from the game's native-lib region, no symbol error). It also
ships `libpairipcore.so`. So the anti-tamper layer, not the specific version, is
the blocker, and 1.21.132.1 is not old enough.

**Diagnostic — test for PAIRIP before launching a version.** A build that ships
`libpairipcore.so` will almost certainly crash this way; one without it is
pre-anti-tamper and a good candidate:

```bash
ls ~/.local/share/mcpelauncher/versions/<version>/lib/x86_64/libpairipcore.so 2>/dev/null \
  && echo "PAIRIP present — will likely crash" \
  || echo "no PAIRIP — good candidate"
```

### Next steps

1. **Get playing on a pre-PAIRIP version.** PAIRIP appears throughout the 1.21.x
   line (1.21.132.1 has it), so drop to the **1.20.x** line (e.g. latest
   1.20.8x) and run the diagnostic above before launching — pick one with no
   `libpairipcore.so`. If that launches, the launcher build + the two shim fixes
   here are solid and the newer versions are simply ahead of what the launcher
   supports.

2. **Capture the real last output** (the UI swallows late stderr). Run the
   client directly and save everything printed right before the fault — a clean
   abort message, assertion, or PAIRIP log line would change the diagnosis:
   ```bash
   mcpelauncher-client -dg ~/.local/share/mcpelauncher/versions/1.26.33.1 2>&1 \
     | tee /tmp/mcpe-run.log
   ```

3. **Inspect the coredump** (already captured) for a better picture if needed:
   ```bash
   coredumpctl info mcpelauncher-cl        # list; note the PID
   coredumpctl debug <PID> --debugger-arguments="-batch -ex 'bt' -ex 'info proc mappings' -ex quit"
   ```
   Remember: frames past `<signal handler called>` are unreliable without CFI;
   cross-reference addresses against `info proc mappings` to see which shipped
   `.so` they fall in (that's how the `libminecraftpe`/`libPlayFabMultiplayer`
   region was identified here).

4. **The shim fixes are still worth upstreaming** (PR section below) — they help
   *any* recent version get past library loading, independent of the 1.26 native
   crash.

**Not recommended:** deep reverse-engineering of the 1.26 native crash through
stripped, CFI-less, anti-tampered Android code — high effort, low odds of a small
fix. Better to wait for upstream 1.26 support or run a supported version.

## Symptom

`mcpelauncher-ui-qt` launches and downloads the game, but starting the client
crashes immediately — first on `pthread_sigmask`, then (after that's fixed) on
`ldiv`:

```
Error [MinecraftUtils] Failed to load Minecraft: dlopen failed:
  cannot locate symbol "pthread_sigmask" referenced by
  "/home/<user>/.local/share/mcpelauncher/versions/1.26.33.1/lib/x86_64/libminecraftpe.so"...
Signal 11 received
```
```
Error [MinecraftUtils] Failed to load Minecraft: dlopen failed:
  cannot locate symbol "ldiv" referenced by ".../libminecraftpe.so"...
Process exited with unexpected exit code: 11
```

## Root cause

mcpelauncher loads the Android native library `libminecraftpe.so` (and the
other `.so` files shipped with the game) using a ported **AOSP bionic linker**.
Undefined symbols versioned `@LIBC` are resolved against a fake `libc.so`
provided by the **`libc-shim`** submodule (`minecraft-linux/libc-shim`), *not*
the host glibc. Any `@LIBC` symbol the shim doesn't register fails to resolve →
the load aborts with SIGSEGV.

Minecraft **1.26.33.1** imports two `@LIBC` symbols the shim never registered:

```
$ nm -D .../lib/x86_64/libminecraftpe.so | grep -E 'pthread_sigmask|ldiv'
                 U ldiv@LIBC
                 U pthread_sigmask@LIBC
```

At the commit the qt6 manifest pins (`4ed0e44`, also current `libc-shim`
`master`) neither symbol is present. This is an **upstream gap** for this MC
version, not a Gentoo-specific misbuild.

## The fix

Add both symbols to `libc-shim/src/common.cpp`:

- **`pthread_sigmask`** → a no-op stub returning `0`, in
  `add_signal_shimmed_symbols()` next to `sigprocmask`. The shim deliberately
  neuters signal handling in the Android code (the launcher owns host signals),
  so a no-op is correct and consistent.
- **`ldiv`** → mapped directly to the host `ldiv` in
  `add_stdlib_shimmed_symbols()` next to `qsort`. `ldiv_t` (`{ long quot; long
  rem; }`) has identical layout on glibc and bionic and the x86-64 return-by-
  value ABI matches, so the real function is ABI-safe.

```c
/* add_stdlib_shimmed_symbols */
{"ldiv", ldiv},

/* add_signal_shimmed_symbols */
{"pthread_sigmask", +[](int __how, const void * __set, void * __oset) -> int {
    return 0;
}},
```

### Patch files in this folder

| File | Path prefix | Use for |
|------|-------------|---------|
| `pthread_sigmask-shim.patch` | `src/common.cpp` | Upstream `libc-shim` repo root (the PR) |
| `mcpelauncher-add-pthread_sigmask.patch` | `libc-shim/src/common.cpp` | Gentoo overlay ebuild (applies from `mcpelauncher-manifest` root `${S}`) |

Both contain the same two hunks; only the path prefix differs. (Filename kept
from the original single-symbol patch so the ebuild's `PATCHES` line is
unchanged.)

## Applying on Gentoo (local overlay: `thegreatmcpain`)

The package is the live ebuild `games-action/mcpelauncher-linux-9999`, built from
`mcpelauncher-manifest` (qt6 branch) with submodules. The overlay-prefixed patch
is wired into the ebuild's `PATCHES`. The overlay is root-owned, so use `sudo`.

**First-time setup** (only needed once — adds the patch to `PATCHES`):

```bash
sudo cp mcpelauncher-add-pthread_sigmask.patch \
  /var/db/repos/thegreatmcpain/games-action/mcpelauncher-linux/files/

sudo sed -i 's#\(\t\${FILESDIR}/0001-Make-compatible-with-nlohmann_json-3.12.0.patch\)#\1\n\t${FILESDIR}/mcpelauncher-add-pthread_sigmask.patch#' \
  /var/db/repos/thegreatmcpain/games-action/mcpelauncher-linux/mcpelauncher-linux-9999.ebuild

sudo emerge -1av games-action/mcpelauncher-linux
```

Resulting `PATCHES` block in the ebuild:

```bash
PATCHES="
	${FILESDIR}/0001-Use-system-nlohmann_json.patch
	${FILESDIR}/0001-Make-compatible-with-nlohmann_json-3.12.0.patch
	${FILESDIR}/mcpelauncher-add-pthread_sigmask.patch
"
```

**Updating the patch** (e.g. this two-symbol version, or a future add) — just
overwrite the file and rebuild; the `PATCHES` line stays the same:

```bash
sudo cp mcpelauncher-add-pthread_sigmask.patch \
  /var/db/repos/thegreatmcpain/games-action/mcpelauncher-linux/files/
sudo emerge -1av games-action/mcpelauncher-linux
```

No `Manifest` regen is needed — `FILESDIR` patches aren't tracked there.

### Verify the rebuild

Both must print `1` or more (they were `0` before). Use **exact NUL-delimited**
matching — a plain substring grep gives false positives (`ldiv` matches inside
`lldiv`):

```bash
grep -a -z -F -x -c -- pthread_sigmask /usr/bin/mcpelauncher-client
grep -a -z -F -x -c -- ldiv            /usr/bin/mcpelauncher-client
```

Then launch Minecraft — it should load past both failures.

## Finding *all* missing symbols in one pass (diagnostic method)

Rather than fixing one crash at a time (each is a full rebuild), scan every
`.so` the game ships and diff their `@LIBC` imports against what the built
client actually provides. This is how `ldiv` was found before it crashed.

```bash
LIBDIR=/home/tpalko/.local/share/mcpelauncher/versions/1.26.33.1/lib/x86_64
CLIENT=/usr/bin/mcpelauncher-client

# Union of @LIBC undefined imports across every shipped lib
for so in "$LIBDIR"/*.so; do
  nm -D "$so" 2>/dev/null | awk '$1=="U"{print $2}' | grep '@LIBC$' | sed 's/@LIBC$//'
done | sort -u > /tmp/all_libc_undef.txt

# Ones NOT present as an EXACT NUL-delimited string in the client shim table
while read -r s; do
  [ -z "$s" ] && continue
  grep -a -z -F -x -q -- "$s" "$CLIENT" || echo "MISSING: $s"
done < /tmp/all_libc_undef.txt
```

Key points:

- **Only `@LIBC`-versioned symbols are the shim's job.** Symbols like
  `_ZNSt6__ndk1…` (Android libc++), `@LIBHTTPCLIENT`, PlayFab `PF…`, and
  Microsoft telemetry are resolved against *other* libraries the game ships
  (`libc++_shared.so`, `libHttpClient.Android.so`, …) — ignore them.
- **Use exact NUL-delimited matching** (`grep -a -z -F -x`). The shim stores
  each symbol name as a standalone NUL-terminated C string; a substring grep
  wrongly reports short names like `ldiv` as present.
- Each missing symbol goes in the matching `add_*_shimmed_symbols()` list:
  real function if the glibc ABI matches (`ldiv`), or a no-op stub if the shim's
  design neuters that area (`pthread_sigmask`).

For MC 1.26.33.1, this scan across all 9 shipped libs returned exactly two
missing symbols — both fixed by this patch.

---

## Upstream PR — `minecraft-linux/libc-shim`

**File:** `src/common.cpp` · **Patch:** `pthread_sigmask-shim.patch` (this folder)

### Title

```
Add pthread_sigmask and ldiv shim symbols for Minecraft 1.26.33+
```

### Commit message

```
Add pthread_sigmask and ldiv shim symbols

Minecraft 1.26.33.1's libminecraftpe.so imports pthread_sigmask@LIBC and
ldiv@LIBC. Neither is registered by the shim, so the bionic linker fails
with "cannot locate symbol ..." and the client crashes on load (SIGSEGV)
before the game starts.

- pthread_sigmask: no-op stub returning 0, matching the existing
  sigprocmask/sigaction signal stubs in add_signal_shimmed_symbols. The
  launcher deliberately owns host signal handling and does not let the
  Android code alter the thread signal mask.
- ldiv: mapped to the host ldiv in add_stdlib_shimmed_symbols. ldiv_t has
  identical layout on glibc and bionic and the x86-64 return-by-value ABI
  matches, so the real function is ABI-safe.
```

### Diff

```diff
diff --git a/src/common.cpp b/src/common.cpp
--- a/src/common.cpp
+++ b/src/common.cpp
@@ -587,6 +587,7 @@ void shim::add_stdlib_shimmed_symbols(std::vector<shim::shimmed_symbol> &list) {
         {"realpath", realpath},
         {"bsearch", bsearch},
         {"qsort", qsort},
+        {"ldiv", ldiv},
         {"mblen", mblen},
         {"mbtowc", mbtowc},
         {"wctomb", wctomb},
@@ -849,6 +850,9 @@ void shim::add_signal_shimmed_symbols(std::vector<shim::shimmed_symbol> &list) {
         {"sigprocmask", +[](int __how, const void * __set, void * __oset) -> int {
             return 0;
         }},
+        {"pthread_sigmask", +[](int __how, const void * __set, void * __oset) -> int {
+            return 0;
+        }},
         {"sigemptyset", +[](void*) -> int {
             return 0;
         }},
```

### PR description

```markdown
## Problem

Loading Minecraft **1.26.33.1** fails immediately:

    Failed to load Minecraft: dlopen failed:
    cannot locate symbol "pthread_sigmask" referenced by ".../libminecraftpe.so"
    Signal 11 received

and, once that's resolved, again on `ldiv`. Both are `@LIBC` imports the shim
doesn't provide:

    $ nm -D libminecraftpe.so | grep -E 'pthread_sigmask|ldiv'
                     U ldiv@LIBC
                     U pthread_sigmask@LIBC

## Fix

- `pthread_sigmask`: no-op stub returning `0` in `add_signal_shimmed_symbols`,
  matching the adjacent `sigprocmask` / `sigaction` stubs.
- `ldiv`: mapped to host `ldiv` in `add_stdlib_shimmed_symbols` (`ldiv_t` layout
  and return-by-value ABI are identical between glibc and bionic).

A scan of every `.so` shipped with 1.26.33.1 shows these are the only two
`@LIBC` symbols missing from the shim.

## Testing

Built mcpelauncher with the patched shim; both symbols now resolve
(`grep -a -z -F -x` on `mcpelauncher-client` succeeds) and Minecraft 1.26.33.1
loads past the previous failures.
```

### Push from a fork

```bash
git clone https://github.com/<your-username>/libc-shim.git
cd libc-shim
git checkout -b add-pthread_sigmask-ldiv-shims
git apply /path/to/pthread_sigmask-shim.patch
git commit -am "Add pthread_sigmask and ldiv shim symbols"   # use message above
git push -u origin add-pthread_sigmask-ldiv-shims
# then open the PR against minecraft-linux/libc-shim:master
```

## Reference

- Shim repo: https://github.com/minecraft-linux/libc-shim
- Manifest (qt6): https://github.com/minecraft-linux/mcpelauncher-manifest
- Pinned `libc-shim` commit at time of writing: `4ed0e447a38250435ec3c4fb596a53491465341c`
