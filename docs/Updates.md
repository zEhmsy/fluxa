# Fluxa Direct updates

## Current release — 3.1.0 (30)

[Release v3.1.0](https://github.com/zEhmsy/fluxa/releases/tag/v3.1.0) uses build **30** and is the
item the production feed advertises. Published 2026-12-13 from `main` at `08db879`, feed commit
`015d813` on `codex/updates-feed`. Signed with the stable **Fluxa Code Signing** certificate; the
archive signature was verified with `sign_update --account fluxa.direct --verify` and the downloaded
public assets match:

```
263ae044f376b2429a87e558f0ed12fc7307ba37733bb3a1385a06429b033517  Fluxa.zip
d0bf31e74b1dad4dfd9d971576b8c869dc712cef5f4fc8716563b25684c7d37a  Fluxa.dmg
```

Contains: the Open Ports window (ticket 20; TCP LISTEN sockets via libproc, confirmed Stop with
SIGTERM then SIGKILL), a Ports button beside Customize, icon-only footers with tooltips in Classic
and Cyber, a Draw button in the Cyber footer, and a red Quit in every appearance.

### Earlier: release 3.0.2 (29)


[Release v3.0.2](https://github.com/zEhmsy/fluxa/releases/tag/v3.0.2) uses build **29**. Published 2026-11-27 from `main` at `7c6ef80`, feed commit
`141e837` on `codex/updates-feed`. Signed with the stable **Fluxa Code Signing** certificate; the
archive signature was verified with `sign_update --account fluxa.direct --verify` and the downloaded
public assets match:

```
8ec28b4f630f21c07d45565e4d48ab03861f04e80c5b8f7e3dc246514c3ad5a2  Fluxa.zip
370c76e25e04e098e867a24e941458f3bbc878d40ce58746bcce498f01e986cf  Fluxa.dmg
```

Contains one change: Agent Usage shows Antigravity quota for the `agy` CLI by running its own
`agy -p "/usage" --output-format json` (no token read) when the IDE helper isn't running.

### Earlier: release 3.0.1 (28)

Fluxa Direct uses Sparkle **2.9.4**, pinned in `Package.swift` and `Package.resolved`.
The source and app contain the real public signing key and the production
[HTTPS appcast](https://zehmsy.github.io/fluxa/updates/appcast.xml).

[Release v3.0.1](https://github.com/zEhmsy/fluxa/releases/tag/v3.0.1) uses build **28** and is the
item the production feed advertises. Published 2026-10-13 from `main` at `ecba652`, with the feed
commit `69f11e3` on `codex/updates-feed`. Signed with the stable **Fluxa Code Signing** certificate.

Before publication the archive signature was verified with the pinned
`sign_update --account fluxa.direct --verify` command, and the downloaded public assets matched these hashes:

```
941ef12a08e19e91629f6fa14835a625eff664569b704c490bc690eeea832583  Fluxa.zip
a93197cef94799bd56042bb39971465d7ac521e3b66afe82bd4e445ea1361ee6  Fluxa.dmg
```

### What 3.0.1 contains

Screen Draw keeps each drawing on the display it was drawn on (eraser, laser and spotlight follow the active display), the toolbar collapses and expands with an animation behind a left-pointing chevron, and arrow shafts no longer poke past the head. Full notes are embedded in the feed item and in the GitHub release.

### Earlier: release 3.0.0 (27)

[Release v3.0.0](https://github.com/zEhmsy/fluxa/releases/tag/v3.0.0) uses build **27** and was the
item the production feed advertised. Published 2026-10-06 from `feature/onboarding-3.0` at `606fe9d`, with the feed
commit `1c7a6d0` on `codex/updates-feed`. Signed with the stable **Fluxa Code Signing** certificate.

Before publication the archive signature was verified with the pinned
`sign_update --account fluxa.direct --verify` command, and again on the downloaded public asset. Hashes:

```
99249e47fc9c98ac05fbde053f982a21909355b9ab9404c6bb614c539e9649c0  Fluxa.zip
df2058f9aeaae6bd424fcd7323a45675e8a2df9bab24733ee60616834eef852a  Fluxa.dmg
```

Contents:

A first-run card under the menu bar icon that points new users at Fluxa, and an Accessibility setup that opens System Settings with a helper docked to the window: drag the Fluxa tile into the list, and the guide notices the grant on its own. Also fixes the missing Hide Desktop Icons symbol when the action is on. Full notes are embedded in the feed item and in the GitHub release.

### Earlier: release 2.11.0 (26)

[Release v2.11.0](https://github.com/zEhmsy/fluxa/releases/tag/v2.11.0) uses build **26** and was the
item the production feed advertised. Published 2026-10-03 from `main` at `b7151a7`, with the feed
commit `a4d23e1` on `codex/updates-feed`. Signed with the stable **Fluxa Code Signing** certificate.

Before publication the archive signature was verified with the pinned
`sign_update --account fluxa.direct --verify` command, and again on the downloaded public asset. Hashes:

```
2fc2d482e5ebc2dc85477016f2829b1088c2bd529541665714d46520d96ea0cc  Fluxa.zip
f26edc2f25fcdd8aaac699461b52fb4a56e3e17ea19ed8ee98299210d3b1bcd4  Fluxa.dmg
```

Contents:

Screen Draw: on-screen annotation and presenter tools (pen, highlighter, shapes, text, laser, spotlight, eraser) with a themed floating toolbar hidden from screen sharing by default, keyboard shortcuts, Shift-constrained shapes and an annotated screenshot to the clipboard. Full notes are embedded in the feed item and in the GitHub release.

### Earlier: release 2.10.2 (25)

[Release v2.10.2](https://github.com/zEhmsy/fluxa/releases/tag/v2.10.2) uses build **25**. Published 2026-10-03 from `main` at `8d81fa8`. Signed with the stable **Fluxa Code Signing** certificate.

```
3f0e70b0b979f05915d4e29084ee345c8dc68dcaab2cbf765a16caed48ac848f  Fluxa.zip
c11fd8111492cfc2c9dd6431cb453a36184399c459092dcdf7e5c9743e2bf1f0  Fluxa.dmg
```

The menu bar strip collapses to the Fluxa logo when the notch would hide it, including when it only touches the notch's right edge, with a short note in the popover in every appearance. The Keep Awake power assertion now uses an ASCII name. Full notes are embedded in the feed item and in the GitHub release.

### Withdrawn: 2.10.1 (24)

Build **24** was published on 2026-10-02 and withdrawn on 2026-10-03: the feed item was removed and the GitHub release deleted. A strip whose window started exactly at the notch's right edge was treated as visible, so macOS hid the item, and the collapse note only existed in the Classic dashboard. The `v2.10.1` tag remains at `d5c57d0`. Anyone who installed 2.10.1 is offered 2.10.2 normally.

### Earlier: release 2.10.0 (23)

[Release v2.10.0](https://github.com/zEhmsy/fluxa/releases/tag/v2.10.0) uses build **23**. Published 2026-09-18 from `main` at `e797bf5`, with the feed commit `880ac4f` on `codex/updates-feed`. Signed with the stable **Fluxa Code Signing** certificate.

```
760b7276268e60ffa222cb283a43f2abb0c029e7940f8ee336fb800571a9e28a  Fluxa.zip
501fb874ffee3bc8cc105d85e41f91549c62c198e615fd35be4947a8329d6c74  Fluxa.dmg
```

5-State Visual Appearance Architecture (`Auto`, `Classic`, `Classic Dark`, `Cyber`, `Cyber Dark`), full Classic Light Mode with WCAG 2.1 AA compliance and Aqua bridging, interactive macOS System Settings-style visual preview tile selector in Customize > General, and sleek overlay scrollbars in long customization views.

### Earlier: release 2.9.3 (22)

[Release v2.9.3](https://github.com/zEhmsy/fluxa/releases/tag/v2.9.3) uses build **22**. Published 2026-09-15 from `main` at `f2456d4`, with the feed commit `67fad37` on `codex/updates-feed`. Signed with the stable **Fluxa Code Signing** certificate.

```
0cc0158fdaac6ba696232ceea9c2d88bd61e085291804740f4b5bbd9807842ac  Fluxa.zip
951f8b546b7895a7bca91c282ccc76acae9e49875b14df8b70fe6c5150771fcf  Fluxa.dmg
```

Claude Keychain access persistence via `/usr/bin/security` (ticket 19), inverted battery severity bands, enlarged menu bar glyphs up to 17pt, and independent system symbol sizing.

### Earlier: release 2.9.2 (21)

[Release v2.9.2](https://github.com/zEhmsy/fluxa/releases/tag/v2.9.2) uses build **21**. Published 2026-09-13 from `main` at `ccfa1fe`, feed commit `58a0d8d`. Contained the menu bar icon fix (ticket 18), Customize tab scrolling, two-column agent chips, Antigravity permissions card, and tickets 16/17.

Build **19** was prepared but never published, and its release notes claimed the icon bug was fixed
when it was not. Nothing advertises build 19 or 20; the feed goes 18 → 21 → 22.

### Earlier: release 2.6.1 (10)

[Release v2.6.1](https://github.com/zEhmsy/fluxa/releases/tag/v2.6.1) uses build **10**.
Its `Fluxa.zip` preserves the exact bytes accepted by the owner; `Fluxa.dmg` packages the same
signed app. The installer name, volume title, artwork and English first-launch guide are preserved.
Versions v2.5.0 and earlier do not include Sparkle: install the new DMG manually once.

### Acceptance record

On 2026-08-28 the owner completed the real **2.6.0 (9) → 2.6.1 (10)** update through an isolated
HTTPS feed and reported success. The installed app's version and signature were verified, then the
temporary `SUFeedURL` preference was removed. The Mac now uses the production feed again.
A fresh release build also matched the accepted archive file-for-file, mode-for-mode and link-for-link.

This establishes the observed owner-run upgrade path, not exhaustive regression or clean-machine
coverage. No assistant-run functional/UI tests or automated test suite were performed. Ad-hoc code
identity changes can still require renewed OS permission or credential-access approval.

The acceptance feed and immutable archive remain under `updates-test/` on Pages as historical test
assets. They are not the production update source. Private rollback files and signing backups stay
outside the repository and release assets.

## App behavior

`AppDelegate` owns `AppSettings` and the app-lifetime `PopoverViewModel`. Its launch callback starts
the model's single `UpdateService`, which owns `SPUStandardUpdaterController`. Nothing waits for
the popover to appear. Sparkle's standard windows handle checking, downloading and installation.
The About action dismisses the popover before showing the update window. Normal termination still
calls `PopoverViewModel.cleanup()` to release keyboard locks, overlays and active assertions.

About exposes readiness and the most recent check/error. Customize observes Sparkle's
`automaticallyChecksForUpdates` and changes it only on user action. There is no duplicate
`AppSettings` preference or custom update timer. `SUEnableAutomaticChecks` is omitted so Sparkle
asks for consent on its normal schedule (normally the second launch). The default interval is
daily. `SUAllowsAutomaticUpdates=false` keeps download/installation behind user confirmation;
system profiling is disabled. These choices follow the
[Sparkle configuration guide](https://sparkle-project.org/documentation/customization/) and
[programmatic setup](https://sparkle-project.org/documentation/programmatic-setup/).

## Hosted feed and deferred product website

Pages serves the isolated **`codex/updates-feed`** branch at `/`. Application source lives on `main`;
the publishing branch contains the technical root redirect, `.nojekyll`, production appcast and
historical acceptance files. Production appcast updates must preserve all existing archives and
use immutable GitHub Release enclosure URLs. Upload and verify release assets before advertising them.

The owner deferred the product presentation website to a later implementation. A future site can
replace the root redirect, but must retain `/fluxa/updates/appcast.xml` in every complete Pages
deployment. If switching to an Actions-built site, include the feed and preserved acceptance assets
in the deployment artifact. Keep production app downloads on GitHub Releases.

## Trust configuration and verified backup

The key is in the developer's login Keychain, account **`fluxa.direct`**, service
`https://sparkle-project.org`. A backup was exported directly into an AES-256 encrypted disk image
under `~/Library/Application Support/Fluxa/Signing Backups`, outside the checkout. The directory
is 0700 and the image is 0600. The owner chose and confirmed the password in native hidden macOS
dialogs; it was not sent through chat, command arguments or logs. No plaintext private-key file
was written outside the encrypted volume. The backup was detached, mounted read-only, verified by
deriving the public key again, and detached. Recovery instructions accompany the image.

A copy on this Mac does not protect against loss of the computer. Retain an additional encrypted
copy on a separate medium before wider distribution, and keep its password separately accessible.
Losing the sole signing key can strand an ad-hoc installation. See
[Sparkle's signing guidance](https://sparkle-project.org/documentation/).

Sparkle's pinned tools are under `.build/artifacts/sparkle/Sparkle/bin/`. Reuse this Keychain account
for every release; do not generate a replacement key by habit. `generate_keys --account fluxa.direct -p`
reads only the public key into its output. Export with `-x` only to an approved encrypted destination,
never into the repository, logs, chat or release artifacts. Restore with `-f` only from a verified
backup on an authorized Mac, without overwriting an unrelated existing account.

Only these public values belong in `Sources/Fluxa/Resources/Info.plist`:

- `SUFeedURL`: `https://zehmsy.github.io/fluxa/updates/appcast.xml`.
- `SUPublicEDKey`: `CkRk7WevzhjWm8DTQDDI4eqXc2Tvx+aGvmWFPCSfEe0=`.

Keep increasing `CFBundleVersion`: 9 was the local bootstrap, 10 is release 2.6.1, 21 is release
2.9.2, 22 is release 2.9.3, 23 is release 2.10.0, 24 is the withdrawn 2.10.1, 25 is release 2.10.2, 26 is release 2.11.0, 27 is release 3.0.0, and **28** is the current release 3.0.1. Use a build greater than 28 for the next changed release or candidate. Builds
19 and 20 were prepared and never published, so the numbers are spent either way — a prepared build
number is never reused, whether or not it shipped. Do not reuse any already published release or
mutate its assets. Rebuild after any plist edit; both the executable
and the bundle contain that plist. Default builds and packagers require both real trust fields.
`--development` permits only an unconfigured local build with both fields absent, never a release.

Updates require an Ed25519 archive signature and HTTPS. `SUVerifyUpdateBeforeExtraction=true`
enforces verification before unpacking. This integration does **not** enable `SURequireSignedFeed`:
an archive signature does not also authenticate feed text or release notes. Feed signing is a
separate possible extension. Developer ID, notarization and CI secrets remain separate work; no verification or Gatekeeper bypass is part of this setup.

## Building and preserving the signed bundle

`build.sh` forces arm64, resolves the pinned package, and relinks even for plist-only changes.
It copies the entire Sparkle framework with `ditto`, preserving symlinks, executable permissions,
vendor architectures and helpers. Fluxa is arm64 only; the upstream framework/helpers retain
their universal slices. The app has `@executable_path/../Frameworks` in its runtime search paths.
The development Xcode toolchain rpath is removed from **Fluxa's executable**, before signing.

Ad-hoc builds preserve all Sparkle signatures byte-for-byte. A certificate identity — which is the
default for releases since 2.9.1 (18) — uses Sparkle's documented inside-out signing order,
preserving Downloader entitlements, then signs the outer app. There is no recursive `--deep`
signing. This is not a notarization workflow. See
[Sparkle helper signing](https://sparkle-project.org/documentation/sandboxing/#code-signing).

`packaging/verify-bundle.py` checks signatures, the app architecture and OS/build metadata,
matching embedded/packaged plists, framework version against the lockfile, helper executability,
runpaths and trust fields. With `--vendor-source`, it also compares every upstream file, mode
and symlink target. These are static artifact checks, not launch or upgrade tests.

`FLUXA_STABLE_LOCAL_REQUIREMENT=1` is for local builds only. Both distribution packagers reject
the weaker identifier-only signing requirement. Never reset TCC, remove quarantine or disable
Gatekeeper to make a build/update work.

Releases before 2.9.1 (18) were ad-hoc signed, so their designated requirement was the binary's own
cdhash and every update presented itself to macOS as a different app — which is why each one asked
users for keychain and Accessibility access again. The release identity is now a stable self-signed
certificate, so those grants carry across updates. The 2.9.1 update is the last that re-asks, since
it is itself the identity change. Gatekeeper is unaffected either way: a self-signed certificate is
not Apple-trusted, so first launch of a download still needs explicit approval.

## Preparing an authorized release

Keep the approved manual installer (`Fluxa.dmg`, volume **Fluxa**, English guide) unchanged.
A separate **Fluxa.zip** is used for Sparkle, from the same signed app. Build once and package
both before rebuilding or installing a different signing identity.

The following recipe was exercised locally for the bootstrap and acceptance ZIP. For a new release, set
`FLUXA_RELEASE_DIR` to a new local release directory and `FLUXA_RELEASE_TAG` to the explicitly
chosen new tag; these commands do not pick a version or publish anything.

```bash
: "${FLUXA_RELEASE_DIR:?Choose a new release directory}"
: "${FLUXA_RELEASE_TAG:?Choose the new immutable release tag}"
mkdir -p "$FLUXA_RELEASE_DIR/update"
./build.sh
./package-dmg.sh --output "$FLUXA_RELEASE_DIR/Fluxa.dmg"
./package-update.sh --output "$FLUXA_RELEASE_DIR/update/Fluxa.zip"
```

Paths should be absolute. Both packagers refuse existing output files. The ZIP packager extracts
a private copy and checks that every signed file, mode and symlink survived; it never runs Fluxa.
It does not access the signing key, and the ZIP is **not yet Ed25519-signed**.

For subsequent releases, copy the current authoritative `appcast.xml` into the new `update/`
directory first. Archive the old feed and every old signed ZIP/DMG separately, preserving their
checksums and signatures. Do not put the DMG beside the ZIP in the generator's input folder:
they contain the same build. With the agreed Keychain account and backup available:

```bash
.build/artifacts/sparkle/Sparkle/bin/generate_appcast \
  --account fluxa.direct \
  --maximum-deltas 0 --maximum-versions 0 \
  --download-url-prefix "https://github.com/zEhmsy/fluxa/releases/download/$FLUXA_RELEASE_TAG/" \
  -o "$FLUXA_RELEASE_DIR/update/appcast.xml" \
  "$FLUXA_RELEASE_DIR/update"
```

The Keychain account and encrypted backup are verified. Generation accesses the private key through
Sparkle. Never pass private key bytes as command-line arguments or add `--disable-nested-code-check`.

Inspect the generated item: correct increasing build, marketing version, macOS 14 minimum,
arm64 requirement, archive length, signature and **tag-specific HTTPS enclosure URL**. Verify
the signature with the pinned `sign_update --account fluxa.direct --verify` command and ensure
the signing account's public key matches the app's `SUPublicEDKey`. The verify tool also accesses
the Keychain; keep that step owner-controlled. Compare previous feed items to ensure their URLs,
lengths and signatures remain unchanged. Both prepared ZIP signatures passed the pinned verification
tool and an independent OpenSSL Ed25519 verification using only the configured public key.

Do not use `/releases/latest/download/Fluxa.zip` (or `Fluxa.dmg`) as a signed enclosure: old items
must always download their original bytes. Only after explicit publication authorization, upload
the assets to the chosen release, check their downloaded hashes, then publish the updated feed.
Keep earlier assets available. See [publishing updates](https://sparkle-project.org/documentation/publishing/).

## Acceptance checklist for future releases

The initial owner-run 9 → 10 upgrade passed as recorded above. Before subsequent releases, arrange
owner checks in proportion to the changed behavior:

1. Check About/Customize and the three appearances without resetting preferences.
2. Perform an upgrade from an older build, including normal cleanup and relaunch.
3. Check manual/automatic consent, offline operation, interruption, skipped versions, rejected
   signatures and unwritable install locations. Installation must require confirmation.
4. Check preferences/history and OS permission behavior, including explicit Claude reconnection
   after a changed ad-hoc identity. Include a clean non-developer Apple-silicon Mac when available.

The installed accepted build 10 has the normal ad-hoc release signature. Any older local-only
identifier-signed rollback app must never be distributed. Keep earlier apps/archives available for
recovery; do not reset TCC or remove quarantine to make an update pass.

Local release artifacts are retained in ignored `.build/releases/`, one directory per release —
`2.9.3-22` is the current one, alongside `2.9.2-21` and the earlier `v2.6.1/` — each holding the exact published ZIP
and DMG, the appcast before and after, hashes and release notes. The private signing key is not in
any release folder.

### 2.9.2 (21) — acceptance status

**Not owner-accepted as an upgrade.** The artifacts were verified statically, as recorded above, and
the build was installed and run from `/Applications` on the owner's Mac, where the menu bar item was
confirmed present through the Accessibility API. No Sparkle upgrade from an older build was
exercised for this release, and none of items 2 through 4 of the checklist above were performed.

Two behaviours in this release deserve owner attention at the next opportunity:

- Updating from **2.9.0 or earlier** crosses the ad-hoc → certificate identity change and re-asks for
  Accessibility and keychain access once. 2.9.1 and 2.9.2 both cross it for anyone who skipped 2.9.1.
- A user whose icon is missing because of the Control Center allow-list (ticket 18, defect B) cannot
  be helped by this or any other build. The release notes say so and invite an issue. There is no
  in-app detection for it, which is worth considering as its own ticket.
