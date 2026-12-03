[![Crafted, by Rao Studios: drop a folder, download an agent for Craft. On a warm black plate, the title Crafted in silver italic. Below it, two folders sit at the left: a designer's work, with paint swatches and a page peeking out, on a brass thread, and an engineer's project, with lines of code peeking out, on a blue thread. Both threads run right into the eye of one steel needle, one model on this Mac, and the needle stitches them onto a cream tile ringed with French knots, an agent for the Craft Agent Store. The legend reads: Inkling 2 Mini, looks and codes; designer, style agent; engineer, ported agent.](Docs/README_Assets/hero.png)](Docs/README_Assets/hero.png)

# Crafted

<img src="Docs/README_Assets/icon.png" alt="Crafted's app icon: on a cream plate inside a ring of brass French knots, a line-drawn folder with a stitched seam, a threaded needle passing through it and its thread trailing up to the right." width="132" align="left">

Drop a folder, and download an agent for Craft.

Crafted is a macOS app in the Rao Studios line, a companion to [Craft](https://craft.rao.nyc). It does one thing. You drag a folder in, and one on-device model, [Inkling 2 Mini](https://huggingface.co/rao-studios/Inkling-2-Mini), prepares a Craft agent from it: a Swift package on Granite's agent standard, with its listing and icon, zipped as a repository ready to push for the Craft Agent Store. Nothing leaves your Mac until you push it.

<br clear="left">

## What your Mac needs

Crafted runs its model on your Mac, with nothing sent anywhere, so it asks a lot of the machine. Today it needs:

| | | |
| --- | --- | --- |
| **Chip** | Apple silicon | MLX runs the model on the Mac's own GPU |
| **Memory** | 32 GB of unified memory | Inkling 2 Mini holds 19.6 GB while it works |
| **Disk** | About 22 GB free | 19.6 GB for the model, shared with Craft and Adverb if you have them |
| **System** | macOS 27 | |
| **Tools** | Xcode, or the Command Line Tools, with Swift 6.4 | To build, test and install the agent it makes. An engineer's agent needs them; a designer's agent can be made without them, marked "not built here" |

<p align="center"><img src="Docs/README_Assets/mac.png" alt="32 GB, for now: one model on your Mac, loaded once for the whole run. A run at its peak, on a bar from 0 to 32 GB: Inkling 2 Mini's weights, its vision tower among them, 19.6 GB; its context at 24,000 tokens, about 1 GB; a swift build beside it, about 3 GB; macOS and your other apps, about 8 GB; about 31.6 GB in all, little to spare on a 32 GB Mac while the agent builds. The Macs it runs on: 32 GB, with little to spare, 48 GB, with room to spare, and 64 GB or more, all with Inkling 2 Mini at 19.6 GB, today; a smaller model for 16 GB and 24 GB is planned." width="800"></p>

One model does everything, and it loads once for the whole run. A designer's run does all its looking first, with the vision tower Inkling's own checkpoint carries (0.6 GB of its 19.6), then all its writing, so nothing is swapped. The weights are the model's own and the context is worked out from its configuration; the build and the system figures are typical, not measured.

### Bringing it to smaller Macs

Today's 32 GB floor is the price of one model that both sees and codes. Memory is the most expensive part of a Mac, so we are working to bring Crafted to smaller ones, as the plate above shows:

- **A smaller model.** Crafted's model catalog takes a new model as a single entry, and Rao Studios mirrors every model it offers on Hugging Face.
- **Retries guard quality.** A smaller model may need more attempts, because every unit it writes is compiled and tested before it counts. A run on a smaller Mac should take longer and may leave more out, but it will not ship a command that fails its checks.
- **Designers first.** We expect the designer's path to come to smaller Macs first: there the model only writes the style document, which is a far smaller job than a port.

None of this is in 0.0.2. Until then, the onboarding tells you plainly when a Mac falls short.

## Craft, and why Crafted exists

<p align="center"><a href="https://craft.rao.nyc"><img src="Docs/README_Assets/craft.jpg" alt="Craft, by Rao Studios: a coding tool that runs entirely on your Mac. The title Craft in silver italic over a watercolour of Lyon: the Fourvière basilica on its wooded hill at the left, the red roofs of the old town and the cathedral below at the right, under a pale gold sky. craft.rao.nyc." width="760"></a></p>

[Craft](https://craft.rao.nyc) is a coding tool that runs entirely on your Mac. Its model calls on **agents** for work it cannot do alone: drawing an infographic, filtering a photo, building an app's design system. Anyone can make an agent and list it in the **Craft Agent Store**, where people find it and install it into Craft. An agent can be free, or priced per request in Credits. Its creator earns **90% of every call and every sale**; Rao keeps 10% and pays the card fees. Selling an agent with a price needs Rao Plus.

**Why Crafted exists.** Many designers and engineers already have the work that would make a good agent: a design system refined over years of pieces, or an old project whose rules still hold. Until now, turning that into an agent meant learning Swift, Granite and the agent standard. Crafted does that part for you. Drop the folder, and the work you have already done becomes an agent in the store, credited to you and paid for every time someone uses it. That is your style, or your logic, earning for you from the moment it is listed, as more and more work is done with A.I.

## Two kinds of folder

**A designer's work.** Drop a folder of your pieces: posters, brochures, PDFs, SVGs, fonts, a `tokens.css`. Crafted reads your design system in three passes:

1. Code measures what can be measured: the palette in OKLab weighted by area, type families and their licences, margins and marks.
2. Inkling 2 Mini looks at the pieces one at a time, with its own vision tower, and names layout, hierarchy, type character and motifs. It refers to colours only by the letters of the measured palette, so it can never invent a hex.
3. The same model then writes one design system from both, `style.json`, where a measured fact always wins over a guess.

The agent you download is a fixed, pre-tested template carrying that design system. Anyone can then ask it for a brochure, a poster, a flyer, a social card or a slide in your style. It writes the words as blocks, its kit lays them out, and every piece credits you.

**An engineer's project.** Drop a project in any language. The model walks every file and writes a card for each one, citing every claim to the lines it came from. Code checks each card against the source before it counts. The cards are reduced to use cases (an entry, the rules it applies, the data, the effects, the author's intent). From those, Crafted offers three agents the project could become:

- **Whole:** the product as one agent.
- **Core:** its strongest capability, done deeply.
- **Material:** what it knows, prepared for Craft's Canvas or for other agents.

You pick one, or steer with your own words. Crafted then ports it to Swift inside a fixed skeleton, one small unit at a time. Each unit is compiled and tested against vectors taken from the project's own tests, and is repaired until it passes. A unit that cannot pass is set aside and you choose what happens to it: nothing ships stubbed.

<p align="center"><img src="Docs/README_Assets/how.png" alt="How a folder becomes an agent. The designer's path: your folder of pieces, PDFs, SVG, fonts, CSS and design tokens; measure the palette in OKLab, type, margins and marks by code, with no model; look at one piece at a time, layout, hierarchy and motifs, with Inkling and its own tower; synthesise one design system where measured facts win, with Inkling, into style.json. The engineer's path: your project in any language, every file, secrets never read; walk it, a card per file, every claim cited to its lines, with Inkling; use cases, entry, rule, data, effect and intent, then three agents you choose from; port to Swift, unit by unit, compile, test, repair, with Inkling and swift build. Both run into your agent: a Swift package on Granite, its listing and icon yours; gates for store rules, secrets, build and install; a zip, a repo ready to push. It credits the designer and makes PNG, PDF, data and hand-offs. Along the foot: Inkling 2 Mini, looks and codes, 19.6 GB; loaded once for the whole run, shared with Craft and Adverb in ~/.rao/models, nothing leaves this Mac until you push." width="800"></p>

Both paths follow the rule PlateAgent taught Craft: **the model says what it means, and fixed code places it.** A model writes meaning into small typed slots: a style document, a file card, a command spec, one Swift function behind a contract the compiler checks. The wiring, the layout, the conformance to `granite-agent/1` and every check are fixed code. Accuracy matters more than speed here. A run can take a long time, and every answer a model gives is kept on disk, so a cancelled or interrupted run resumes where it stopped and asks nothing twice.

## How long a run takes

Crafted is built for accuracy, not speed: it reads everything, checks every claim against the source, and compiles and tests every unit it writes. On-device models are slower than a data centre's, so expect a run to be measured in minutes for a designer's folder and in hours for a large project. You can leave it running: it holds the Mac awake while it works, and anything it has already asked a model is kept on disk.

| What you drop | The model's time | Builds, tests, install | All together, on an M4 Max |
| --- | --- | --- | --- |
| A designer's folder, 24 pieces looked at | ~14 min | 1–5 min | **~15–25 min** |
| A small project, ~10 files | ~25 min | 2–5 min | **~30–45 min** |
| A medium project, ~100 files, ~10,000 lines | ~1.7 h | 10–15 min | **~2–3 h** |
| A large project, ~500 files | ~5–6 h | ~30 min | **~6–8 h**, best left overnight |

**Where these numbers come from:**

- **Measured.** Inkling 2 Mini writes 48.6 tokens a second with 1,000 tokens of context and 42.7 with 32,000, and reads a prompt at about 700 tokens a second ([Frigate](https://github.com/rao-studios/Frigate), release build, on an M4 Max with 128 GB). Only 3.4 billion of its parameters work on each token, so its pace holds up as the context grows.
- **Measured in this release.** A designer's folder of five pieces (the `swiss-mono` fixture) ran end to end on Inkling 2 Mini in about four minutes, three of them the model's: it looked at a piece in 23 to 36 seconds, answering in 650 to 760 tokens, and wrote each part of the design system in 7 to 12. The parts that need no model, with warm caches: building, testing and installing the agent, and calling each of its commands. They took about a minute. A first build and install of a new package took about two and a half minutes.
- **Estimated.** Everything else: how many tokens each stage asks for on a larger folder or a project, read at the speeds above.

These are estimates until measured runs replace them. Another chip will differ, mostly with its memory bandwidth. Memory beyond what a run needs does not make it faster.

<p align="center"><img src="Docs/README_Assets/time.png" alt="Where the time goes, minutes across and memory in use going up, on an M4 Max. Inkling 2 Mini and its context, about 20.6 GB, are in memory from the first minute to the last of each run. A designer's folder, 24 pieces looked at, about 15 to 25 minutes: a minute to load the model and read the folder; measuring and then looking at one piece at a time, about 30 seconds each, until minute 13; writing the design system until 15; then a swift build beside it, about 3 GB more, to build, test and install the agent and draw the proofs, until about 22. A small project, about 10 files, about 30 to 45 minutes: load, then walk a card per file until minute 11 and a half; use cases until 18; three agents for you to choose until 23; plan, then port, writing, building and testing one unit at a time, with a short swift build at each try, until 35; then test, install and call each command until about 41. Both stay under the 32 GB floor. Estimates, from Inkling 2 Mini's measured speed and a measured run of five pieces." width="800"></p>

The plates are rebuilt by `Docs/README_Assets/src/build.sh`.

## The model

| Model | Size | What it does |
| --- | --- | --- |
| [`rao-studios/Inkling-2-Mini`](https://huggingface.co/rao-studios/Inkling-2-Mini) (MLX; NVFP4 and MXFP8 experts) | 19.6 GB | Looks at a designer's pieces with its own vision tower, one picture per ask; walks a project, offers three agents, writes the port |

Inkling 2 Mini is Thinking Machines Lab's model (Apache-2.0): 26 billion parameters, 3.4 billion of them at work for each token, so it is quick for its size. It carries its own vision tower, so reading a designer's pieces loads no second model. Crafted asks it for answers, not thoughts: its template is told `reasoning_effort: "none"` and Crafted opens the answer for it, so every token an ask is allowed goes to the answer.

The onboarding downloads it at a pinned revision of Rao Studios' mirror. It is kept in the model home every Rao app shares, `~/.rao/models` (`AII_HOME` moves it), so a copy Craft or Adverb already downloaded is found and never fetched twice. It loads once for a whole run: a run does all its looking first, then all its writing. It runs in-process on MLX through [Frigate](https://github.com/rao-studios/Frigate).

## What you download

The archive is a repository named for your agent, in the shape the Craft Agent Store lists:

```
InvoiceTotalsAgent/
  Package.swift  Package.resolved      a library product named for the package, on Granite
  Sources/InvoiceTotalsCore/           the ported guts (engineer) — or InvoiceTotalsKit, the style kit (designer)
  Sources/InvoiceTotalsAgent/          the GraniteAgentPackage, its two-line roster record, the router and emitters
  Tests/                               conformance, and the vectors the port was held to
  Assets/listing.json  Assets/icon.png the store listing and icon you edited in Crafted
  README.md  LICENSE  NOTICE  PROVENANCE.md
```

Push it to GitHub and list it in the store, or install it into Craft directly with `craft agents add <folder>`. Before Crafted offers a download, the package passes these gates:

- **Store rules:** a port of the store's own static validator.
- **Secrets:** a scan for secrets and private paths.
- **Build:** a `swift build`.
- **Install:** where a toolchain is present, a real install through Granite's installer, with one call over the wire for each command.

## Using it

- **Onboarding.** It downloads Inkling 2 Mini (or finds it), then asks whether you are a designer or an engineer. You can change that later in Settings › General.
- **Home.** Drop a folder on the painting, or on the Dock icon. Below the painting is the library: every generation you have made, kept in Crafted's own folder (`~/Library/Application Support/nyc.rao.crafted`).
- **Generating.** The painting washes in as the run goes. Beside it are the stage, the file being read or written, the counts and the model's speed. Questions only you can answer appear as cards: which fonts may ship, a unit that would not port.
- **Listing & icon.** Open the form at any time during a run, and it is the page you land on when the run finishes. Edit the name, word, tagline, category, keywords, licence and credit, and add an icon. The store's rules are checked as you type. Your edits are never overwritten by the run.
- **Download.** The package is assembled again from the run with your listing and icon, checked, and zipped. Reopen any generation from the library to edit it, update it from a changed folder (unchanged files are not read again), and download again.

## Build and run

The requirements are in [What your Mac needs](#what-your-mac-needs).

### The installer

**Installing Crafted.**

1. Download `Crafted-<version>.pkg` from [Releases](https://github.com/rao-studios/Crafted/releases).
2. Open it, and follow the installer through. It runs only on Apple silicon and macOS 27, and it puts `Crafted.app` in `/Applications`.
3. If an older Crafted is running, the installer quits it first, then opens the new one when it finishes.
4. On first launch, the onboarding downloads Inkling 2 Mini, or finds it if Craft or Adverb already has.

The pkg is signed with Rao Studios' Developer ID and notarized by Apple, so it opens without a Gatekeeper warning. To check a download yourself:

```sh
pkgutil --check-signature Crafted-0.0.2.pkg          # Developer ID Installer: Rao Studios, LLC.; notarized
spctl --assess --type install -vv Crafted-0.0.2.pkg   # accepted · source=Notarized Developer ID
sudo installer -pkg Crafted-0.0.2.pkg -target /       # the same install, from Terminal (it neither quits nor reopens the app)
```

**Making the installer.** `./Scripts/release/release.sh` turns a clean, committed checkout into a notarized pkg:

```sh
./Scripts/release/release.sh                      # this version and build again
./Scripts/release/release.sh 0.1.0 2              # set version 0.1.0, build 2, and release it
SKIP_NOTARIZE=1 ./Scripts/release/release.sh      # stop at the signed .pkg
```

1. **Version.** Given a version and build, it writes them to `Support/Info.plist` and commits that change on its own, so the build stamps a clean commit.
2. **The app.** `make-app.sh` makes a release build, then assembles the bundle:
   - MLX's `mlx.metallib` beside the executable;
   - the resource bundles and both agent templates in `Contents/Resources`;
   - the icon, compiled by `actool`.

   It then signs everything from the inside out, with the hardened runtime and a timestamp.
3. **The package.** `pkgbuild` makes a component that installs to `/Applications`, is never relocated, and carries a preinstall and a postinstall script. `productbuild` wraps it with `Distribution.xml`, which allows arm64 on macOS 27 or later, and signs it as Developer ID Installer.
4. **Notarization.** `notarytool submit --wait` sends it to Apple. Then `stapler` staples the ticket to both the pkg and the app, and `spctl` assesses each.
5. **Out.** You get `build/Crafted-<version>.pkg`, and a manifest of the commits it was built from. Those commits are also stamped into the app's Info.plist. The script prints the tag to push. A release is then:

   ```sh
   git tag -a v0.1.0 -m 'Crafted 0.1.0 (2)' && git push origin main v0.1.0
   gh release create v0.1.0 build/Crafted-0.1.0.pkg --title 'Crafted 0.1.0'
   ```

It needs a Developer ID Application identity and a Developer ID Installer identity in the keychain. It also needs a notarytool keychain profile, `xcrun notarytool store-credentials rao-notary --apple-id <id> --team-id <team>` (`NOTARY_PROFILE` names another).

The installer's own files, `Support/Pkg/{Distribution.xml, scripts/preinstall, scripts/postinstall}`, are kept on the maintainer's Mac, not in this repository. A fork that ships its own installer writes its own. Here is what ours do:

- **Distribution.xml** allows Apple silicon and macOS 27 or later, with one choice, installed to `/Applications`.
- **The preinstall script** quits a running `/Applications/Crafted.app` for the signed-in user: politely first, then by force after ten seconds.
- **The postinstall script** opens the new app for that user.

Both scripts do nothing on a command-line install.

### From source

```sh
swift build --build-system native            # every target (the native build system: see Scripts/dev/dev.sh)
./Scripts/dev/test.sh                         # the tests that need no model
CRAFTED_MLX_LIVE=1 ./Scripts/dev/test.sh --filter InklingLive   # Inkling 2 Mini itself: an answer, and a poster read by its tower
./Scripts/dev/dev.sh                          # build, install MLX's metallib, sign, run
./Scripts/build/make-app.sh                   # build/Crafted.app, icon compiled, signed
./Scripts/release/release.sh                  # a notarized .pkg (needs Developer ID identities)
```

`crafted-check` runs the forge from the terminal:

```sh
swift build --build-system native --product crafted-check
.build/debug/crafted-check forge --role engineer --models scripted --choose 1 --zip out.zip Fixtures/projects/py-unit-converter
.build/debug/crafted-check forge --role designer --models scripted --zip out.zip Fixtures/design/swiss-mono
.build/debug/crafted-check validate <package>     # the store and ship gates on any agent package
```

`--models scripted` replaces the model with canned answers, one script per folder in `Fixtures/scripts` (`CRAFTED_SCRIPTS` moves them). It runs the real pipeline, templates, builds and zip without loading a model. The fixtures are small, real inputs:

- `py-unit-converter`: a Python CLI with tests.
- `js-invoice-calculator`: JavaScript with no tests and a rates table.
- `swift-textstats`: a Swift library, so code is lifted rather than ported.
- `swiss-mono` and `velvet-night`: two design folders, one light and one dark. velvet-night names a typeface it does not include, so the agent must stand one in, and carries a client's logo that must never ship.

Each project also carries a fake key and a `.env`, so the run proves it withholds them.

The app takes the same switch. This drives the real services headlessly through a run, a listing edit, a new icon and a download:

```sh
CRAFTED_MODELS=scripted CRAFTED_HOME="$(mktemp -d)" ./Scripts/dev/dev.sh        # the app, no model loaded
CRAFTED_SELFTEST=Fixtures/design/swiss-mono CRAFTED_MODELS=scripted CRAFTED_HOME="$(mktemp -d)" ./Scripts/dev/dev.sh
```

## Layout

| | |
| --- | --- |
| `Sources/CraftedCore` | Roles, the model, naming, the listing and the store's rules, generations on disk, export |
| `Sources/CraftedForge` | The forge: folder in, package out. The designer and engineer pipelines, the ledger, structured asks, assembly, the gates. No UI, no MLX |
| `Sources/CraftedMLX` | The model home, downloads, and the MLX runtime: Inkling's answers and its own vision tower |
| `Sources/CraftedToolchain` | `swift build` and `swift test`, and Granite's installer for the install gate |
| `Sources/CraftedRuntime` | The Granite services: models, preferences, the library, the forge |
| `Sources/CraftedApp` | The Mac app: a Granite component per page, a service per subsystem, one root holding the relays |
| `Templates/` | The two agent templates, each a Swift package that builds and tests on its own |
| `Fixtures/` | Design folders and projects to drop, and the scripted answers that stand in for the model |
| `Shaders/`, `Design/`, `Scripts/art` | The watercolour wash, the icon glyphs, and the scripts that render them |

## Status

This is 0.0.2. Crafted now runs on one model, Inkling 2 Mini, which reads a designer's pieces with its own vision tower and writes everything else; it replaces the two models 0.0.0 named. The whole flow runs end to end and has been checked from a dropped folder to a built, zipped package, for both roles, with the scripted model standing in. On Inkling itself, a designer's folder has run end to end to a built, gated, zipped agent, and the live tests pass: an answer with no thought, a Swift function, and a poster read by its tower. An engineer's project has not yet run end to end on Inkling; that, and tuning its prompts and budgets (the voice of a design system still quotes words the pieces do not carry), come next. Pushing to GitHub straight from the app is planned.

## Support

Questions, problems, or an agent you made with Crafted that you would like us to see: email **[ritesh@rao.nyc](mailto:ritesh@rao.nyc)**. Issues and pull requests are welcome here too.

## Licence

Crafted is under the GNU General Public License v3.0 (`LICENSE`). The agent templates in `Templates/` are under the MIT licence, so the agents you make with Crafted are yours to licence as you choose; the listing form sets it.

> *"What really knocks me out is a book that, when you're all done reading it, you wish the author that wrote it was a terrific friend of yours and you could call him up on the phone whenever you felt like it."* — Holden Caulfield, in J.D. Salinger's *The Catcher in the Rye*
