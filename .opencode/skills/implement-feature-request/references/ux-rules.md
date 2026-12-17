# UX rules for UI changes

Every user-visible change ships with proof it looks right and feels right.

## Screenshots and clips

- Same viewport for every shot (1280×800 is a good default), same fixture
  data, same light/dark mode — capture both if the UI supports both.
- **Before**: build from `main`. **After**: build from the branch
  (`make run`). Label them in the PR description.
- Images live in the pull request description only. Attach them there;
  never commit them to the branch, so history stays small and the diff
  stays what a reviewer reads.
- Anything that moves gets a short clip or GIF in addition to stills.
  Be generous about what counts as animation — an unneeded GIF costs
  nothing; guessing at a transition costs a review round.

### Capturing

Prefer the project's own toolchain: a project with `javascript.mk` already
downloads Playwright and browsers into the toolchain cache
(`make tools`, or as a side effect of `make test-browser`). Then:

```bash
node <skill-dir>/scripts/screenshot.mjs http://localhost:PORT/ after.png
```

Point `NODE_PATH` at the toolchain's `node_modules` if `require('playwright')`
doesn't resolve, e.g. `build/toolchain/linux-x86_64/playwright-*/node/node_modules`.

### Making a GIF from a clip

Record ~2–4 s of the interaction at normal speed, then:

```bash
ffmpeg -i clip.webm -vf "fps=15,scale=800:-1:flags=lanczos" anim.gif
```

## Playful icon hover animations

An icon should react to the pointer with a bit of personality that matches
what the icon means:

| Icon            | Hover motion                                   |
| --------------- | ---------------------------------------------- |
| trash / delete  | quick wiggle (tilt left-right)                 |
| download        | small bounce downward, arrow "dips"            |
| refresh         | one 360° spin                                  |
| settings / gear | slow partial turn (~30°)                       |
| search          | slight scale up, like leaning in               |
| star / favorite | squash-and-stretch pop                         |

Rules of the road:

- One motion per hover; it plays once, not on a loop.
- 150–300 ms. Springy back-out easing sells the playfulness:
  `cubic-bezier(0.34, 1.56, 0.64, 1)`.
- Animate `transform` on the inner `svg`/glyph, not the button box, so
  neighbors don't shift.
- Always provide a reduced-motion path.

```css
.icon-button svg {
  transition: transform 200ms cubic-bezier(0.34, 1.56, 0.64, 1);
}
.icon-button:hover svg {
  transform: scale(1.15) rotate(-6deg);
}

@keyframes wiggle {
  0%, 100% { transform: rotate(0deg); }
  25%      { transform: rotate(-8deg); }
  75%      { transform: rotate(8deg); }
}
.icon-button:hover .trash svg {
  animation: wiggle 300ms ease-in-out;
}

@media (prefers-reduced-motion: reduce) {
  .icon-button svg { transition: none; animation: none; }
  .icon-button:hover svg { transform: none; }
}
```

Match the codebase's existing idiom first — if the project animates with
JS/Web Animations or a helper in its own CSS, follow that instead.

## Transitions on objects

Every state change of an interactive object should animate so the user can
follow what happened:

| Change                        | Suggested          | Easing             |
| ----------------------------- | ------------------ | ------------------ |
| hover / focus                 | 120–150 ms         | ease-out           |
| press (`:active`)             | 80–100 ms          | ease-out           |
| element enters                | 150–250 ms         | ease-out           |
| element exits                 | 100–150 ms         | ease-in            |
| expand / collapse             | 200–300 ms         | ease-in-out        |
| selection / color / border    | 120 ms             | ease               |

- Animate `transform` and `opacity` — they run on the compositor and never
  trigger layout. Reserve `width`/`height` for short layout moves that truly
  need it.
- Entering elements may also travel slightly (`translateY(4px)` → `0`) —
  motion signals "this came from somewhere".
- If a list reorders or items are added/removed, animate in and out; a list
  that blinks silently confuses the user. Undo affordances especially need
  to slide in.
- `prefers-reduced-motion: reduce`: swap motion for an instant or
  opacity-only change; never remove the state feedback itself.

```css
.panel {
  transition: opacity 200ms ease, transform 200ms ease-out;
}
.panel[hidden] {           /* exit: faster, accelerating away */
  transition: opacity 120ms ease-in, transform 120ms ease-in;
}
```
