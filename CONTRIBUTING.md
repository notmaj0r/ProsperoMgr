# Contributing to Prospero Manager

Thanks for helping out. These rules are **mandatory** for every contribution, whether it is written by a person, by an AI/LLM agent, or by a person using one. A pull request that breaks them will be sent back or closed.

## The short version

1. **Test on a real PS5 before you open a pull request.** No exceptions for code.
2. **Understand the code before you change it.** No guessing.
3. **Make the smallest change that solves the problem.** One topic per pull request.
4. **No AI slop.** You must be able to explain every line you submit.
5. **Comments are rare and short.** Two lines at most.
6. **Update `CHANGELOG.md`** and sign your entry with your GitHub handle.
7. **Never claim something works if you did not verify it.**

---

## 1. Before you start

- For a new feature or a large change, **open an issue first** so we can agree on it before you spend time.
- Read the code you are about to change, its callers and the data it passes around.
- If a request can be read two ways, ask. Do not pick one silently.
- If there is a simpler way than the one requested, say so.

## 2. Setup and build

You need a Linux machine, Node.js 22.12 or newer, and a jailbroken PS5.

```sh
# Needs the latest PS5 Payload SDK with libmicrohttpd, mbedTLS and libcurl installed.
export PS5_PAYLOAD_SDK=/opt/ps5-payload-sdk
./build.sh --clean                            # -> build/ProsperoMgr.elf
```

Send the ELF to your PS5 with your ELF loader.

For quick interface work, `npm run dev` in `source/frontend` serves the UI and forwards `/api` to a running console. Set `PROSPEROMGR_BACKEND=http://<ps5-ip>:7070`. This does not replace testing the built ELF.

| Folder | What is in it |
|---|---|
| `source/backend/` | C++20 backend that runs on the console |
| `source/frontend/` | React, Vite and Tailwind interface |
| `source/helpers/` | Helper processes, such as the PKG installer |
| `source/payloads/` | ELFs bundled into ProsperoMgr |
| `source/tools/` | Build, embed and deploy scripts |

## 3. Testing on the PS5

**Do not open a pull request with untested code.** A successful build proves that it compiles, not that it works. A browser on your computer is not the PS5 browser.

Before you submit:

- [ ] `./build.sh --clean` finishes with **no compiler warnings** and the locale check passes.
- [ ] You sent that exact ELF to a PS5 and used the feature you changed.
- [ ] You tried the failure cases: cancel, retry, missing file, full or unplugged drive, no network.
- [ ] You checked the features next to yours that share the same code.
- [ ] For interface changes: checked on the **PS5 browser**, a phone-width screen (320 px) and a desktop.

Write the **firmware version** and what you tested in the pull request. If you could not test something, say which part and why.

No PS5? Open an issue with your idea or analysis instead of a pull request. Changes to documentation alone do not need a console.

## 4. Scope

- Touch only what the task needs. Do not reformat, rename or reorganize unrelated code.
- No features nobody asked for, no "just in case" options, no abstractions used once.
- No new dependency unless it is clearly needed. Explain why in the pull request.
- Do not change HTTP routes, JSON or INI formats, or file paths on the console without a reason and a way for existing users to keep their data.
- Found another bug along the way? Open a separate issue.

## 5. Code style

Match the file you are editing. When in doubt, copy the style of its neighbours, not your own habit.

**C++ (backend)**
- C++20, 4-space indent, code inside `namespace prospero`.
- `PascalCase` for functions and types, `snake_case` for variables, `kName` for constants, a trailing `_` for private members.
- Check the result of system calls and handle real errors where they happen.
- Watch worker thread stacks: the build warns about frames over 16 KB. Fix the frame, do not silence the warning.

**JavaScript / React (frontend)**
- 2-space indent, single quotes, no semicolons.
- Function components, one per `PascalCase.jsx` file. Shared logic goes in `src/lib/`.
- Reuse what exists (`Dialog`, `ActionMenu`, `Button`, `EmptyState` and the rest) before adding a new component.
- The build targets the PS5's older WebKit (`safari13.1`). Do not assume a new browser feature works there.

## 6. Comments

A comment exists to explain **why**, not to repeat **what** the code does.

- Add one only for a platform quirk, a workaround, a non-obvious assumption or a risky step.
- One line is best. **Two lines at most.**
- Plain and calm, like a note to the next developer. No stories, jokes, hype or all caps.
- No history ("previously we did…"), no test reports ("verified on 11.40"), no names of other projects.
- No `TODO` without a concrete reason.

```cpp
// Good: says why.
// Backup first, a half-written database breaks the console's gallery.

// Bad: repeats the code.
// Open the file and read it.

// Bad: a story.
// After a lot of debugging we found that sometimes the console might...
```

If removing the comment loses nothing, remove it.

## 7. No AI slop

AI tools are welcome. Unreviewed output is not. You are responsible for every line, whoever typed it.

These get a pull request rejected:

- Invented PS5 functions, constants, offsets or `sce*` symbols.
- Code you cannot explain when a reviewer asks.
- Fallbacks for situations that cannot happen, and `try` blocks that swallow errors.
- Arbitrary sleeps and retries used to hide a bug.
- Fake progress, fake status or fake success.
- Wrapper functions, helpers and "managers" that add nothing.
- Comments on every line, or long essays above functions.
- Large rewrites or reformatting mixed into a fix.
- Unrelated files, debug code, notes or agent plans left in the diff.
- Weakening a check or a test so that something passes.
- Pull request descriptions full of filler or claims that were never checked.

## 8. PS5 safety

Mistakes here can destroy someone's saves or leave a console in a bad state.

- **Know your target.** Do not mix up PS4 and PS5, firmware versions or SDKs. also, Orbis is PS4 and Prospero is PS5.
- **Verify before using** a symbol, struct layout or authid, against the SDK or code that already works.
- **Look at the real data first.** Before writing code that deletes, moves or edits files on the console, list a real example on a device. One item is often several files.
- **Back up** databases, saves, account and registry data before changing them.
- **Refuse destructive actions** while the game involved is running.
- **Stream large files** instead of loading them into memory. Do not use `sendfile()` on PFS or exFAT.
- **Keep the existing path checks.** They stop archives and requests from escaping their folder.

## 9. Interface

Make Prospero look more like itself, not like a different app.

- Never use `alert()`, `confirm()` or `prompt()`. Use the app's dialogs.
- One obvious primary action per screen. Dangerous actions are separated and say exactly what will be affected and whether it can be undone.
- Every screen needs its loading, empty and error states. Use skeletons or progress, not "Loading…". Errors should offer a way forward.
- Never overwrite silently. Offer replace, skip, keep both or cancel.
- Menus and dialogs must stay inside the screen. Touch and controller targets need to be large (about 44 px).
- Essential actions cannot depend on hover. Keep visible keyboard focus on desktop, and never show state by colour alone.
- Animation should explain a change. Respect `prefers-reduced-motion`, and do not replay entrance animations when data is polled.
- Do not use `transition-all`. Name the properties.

## 10. The PS5 browser

The PS5's WebKit is old and slow: no JIT, no OpenGL. Something that is smooth on your computer can stutter or lock up on the console. **Prospero treats it as its own target**, and every interface change must respect that.

### Telling it apart

All of it starts in `source/frontend/src/lib/effects.js` and `main.jsx`. Do not write your own user agent checks.

| Use | For |
|---|---|
| `isPS5()` | Behaviour in JavaScript: less work, smaller pages, another default |
| `html.pmgr-ps5` | CSS that only the console needs |
| `.pmgr-low-power` | Reduced effects: the default on PS5, but anyone can switch it |
| `html.pmgr-no-flex-gap` | Spacing where flex `gap` is missing |

Put a console limit behind `isPS5()` or `.pmgr-ps5`, and a decorative cost behind `.pmgr-low-power`. Keep the desktop and phone experience unchanged.

### Keep it light

- Render long lists in pages, smaller on PS5 (see `ROW_PAGE`, `PAGE` and `TILE_PAGE`).
- Debounce filtering and search with `useDebouncedValue`.
- Poll with `usePolling`, which already polls three times less often on PS5.
- Do not prefetch, preload or autoplay on PS5.
- Avoid blur, shadows, filters and looping or large animations. Every new animation or blur needs an off switch for `.pmgr-ps5` or `.pmgr-low-power`.
- No heavy libraries.

### What the console does not have

- Do not use top-level `await`. Keep the build target in `vite.config.js` as it is: newer syntax is a parse error on older firmware.
- `color-mix()`, `dvh`, `aspect-ratio` and flex `gap` need a fallback. Follow the ones already in `index.css` and `scripts/postcss-flex-gap-fallback.mjs`.
- There is no emoji font (use `EmojiText`) and no `:focus-visible`.
- You steer a cursor with the controller. Do not rely on keyboard shortcuts or arrow keys.
- There are no PC files to pick in the console's browser, so offer console storage first.

## 11. Translations

- Every user-facing string goes through i18n. No hardcoded text.
- Add each new key to **all 17 files** in `source/frontend/src/locales/`. `en-US.json` is the reference.
- Use the plural support in the i18n layer, never build plurals by hand.
- Paths, IDs, URLs, versions and logs stay left-to-right in Arabic and Persian.
- Run `npm --prefix source/frontend run check:i18n`.

## 12. CHANGELOG.md

Every change a user can notice gets an entry, under the **current version at the top**, in `### Added`, `### Changed` or `### Fixed`. End it with your GitHub handle.

```markdown
### Added
- **Media:** albums can be sorted by size. by @example

### Fixed
- **Saves:** restoring a backup no longer fails when the drive is full. by @example
```

- Start with the page or feature in bold, then say what changed **for the user**, in plain English.
- No internal function names, no test results, no stories.
- Do not edit older versions inside `<details>`.
- **Do not bump the version.** The maintainer does that at release time.

## 13. Pull requests

- Branch from `main`. Keep it small and about one thing.
- Commit messages say what changed: `Fix save restore on a full drive`.
- Commit the regenerated `assets.cpp`, `bundled_payloads.cpp` or `bundled_tile_pkg.cpp` when their inputs change.
- Never commit `build/`, `dist/`, `node_modules/`, logs, test binaries, tokens, passwords or personal data (account IDs, IP addresses, save files).
- Add screenshots for interface changes.

The description is pre-filled from the [pull request template](.github/pull_request_template.md). Fill in every section, above all **Tested**. A pull request with an empty Tested section will not be reviewed.

## 14. Extra rules for AI/LLM agents

If you are an agent working in this repository, everything above applies to you, plus:

1. Follow these rules without being asked or reminded.
2. Read the relevant files before editing. Do not work from a filename or memory.
3. Keep facts from the repository separate from your assumptions.
4. **Never claim hardware testing.** Only the person with the console can do that. Say "not tested on a PS5".
5. Report each check as **passed**, **failed** or **not run**, with the reason.
6. Stop when the task is done. Do not polish or refactor what you were not asked to.
7. Do not commit, push, open pull requests or run anything on a console unless the user asked for it.

## Reporting bugs

Open a [GitHub issue](https://github.com/notmaj0r/ProsperoMgr/issues/new/choose) and pick a template. Bug reports **require your firmware version and logs**: copy them from the **Logs** page, or take `/data/ProsperoMgr/prosperomgr.log` from the console. Remove personal data from logs first. You can also ask on [Discord](https://discord.gg/E4g6fEqp46).
