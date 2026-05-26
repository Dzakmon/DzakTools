# Addon Template

A runnable WoW retail addon skeleton with three pre-wired modules:

1. **Debug** — toggleable trace prints
2. **Anchor** — a LibEditMode-managed on-screen anchor for your addon's UI
3. **Settings** — a Blizzard Settings canvas panel with a master enable checkbox and two configurable lists (one set, one tagged array)

Plus a stub **Main** that ties it all together with default-seeding, public helpers, a slash command, and an event-handler skeleton.

This template is **not a runnable addon by itself** — the placeholder identifiers (`MyAddon`, `MyAddonDB`, `/myaddon`, etc.) are meant to be renamed before use. `## DefaultState: Disabled` in the TOC is a safety net so an unedited copy in your AddOns folder won't load. The containing folder is named `DzakTools` and the TOC `DzakTools.toc` purely so WoW can find it for in-game browsing — all other identifiers are still placeholders awaiting your rename.

---

## Why this template exists

It distills the patterns evolved during the **DzakSMeldHelper** addon (`C:\Repos\WoW\DzakSMeldHelper`) so new addons can start with:

- A working SavedVariables layout
- An edit-mode anchor that the user can drag and that persists position
- A native Blizzard options panel that doesn't fight WoW's UI
- A debug toggle that costs nothing when disabled

The historical originals (an earlier, simpler DzakTools addon with `BallsAnchor\Core.lua`, `EditModePanel.lua`, `Options.lua`, etc.) used to live alongside this template but were removed when the folder was converted into a pure template/concept dump. Recover them from git history if needed.

---

## File layout

```
DzakTools/                ← folder name is DzakTools so WoW can load it; rename to YourAddonName on adoption
  DzakTools.toc           ← rename to YourAddonName.toc and edit metadata
  Debug.lua               ← Debug:isEnabled(), Debug:print(label, ...)
  Anchor.lua              ← ns.anchorFrame (LibEditMode-managed)
  Main.lua                ← defaults, DB seeding, ns.* helpers, events, slash
  Settings.lua            ← Blizzard Settings panel + ns.OpenSettings()
  Libs/
    LibStub/              ← LibStub.lua
    LibEditMode/          ← embed.xml + widgets/
  README.md               ← this file
```

Load order (declared in the TOC, **matters**):

```
Libs\LibStub\LibStub.lua
Libs\LibEditMode\embed.xml
Debug.lua        ← must precede Anchor (Anchor uses ns.Debug)
Anchor.lua       ← creates ns.anchorFrame
Main.lua         ← seeds DB, exposes ns.* helpers
Settings.lua     ← uses ns.* helpers, exposes ns.OpenSettings()
```

---

## Adopting the template

### 1. Copy the folder

```
Copy this entire DzakTools\ folder into:
  Interface\AddOns\YourAddonName\
(or copy it next to your other addon source if you build elsewhere)
```

Rename `DzakTools.toc` → `YourAddonName.toc`.

### 2. Search-and-replace placeholders

Run these substitutions across all `.toc` and `.lua` files (use your editor's "Replace in Files" — case-sensitive):

| From | To | Where it appears |
|------|----|------------------|
| `MyAddon` | `YourAddonName` (e.g. `DzakSMeldHelper`) | Everywhere — addon name, frame names, print prefixes |
| `MyAddonDB` | `YourAddonDB` (e.g. `DzakSMeldHelperDB`) | SavedVariables global |
| `myaddon` | short slash form (e.g. `dsmh`) | `/myaddon` and `/myaddondebug` slash paths |
| `MYADDON` | uppercase slash form (e.g. `DSMH`) | `SLASH_MYADDON1` / `SlashCmdList["MYADDON"]` constants |
| `[MA:%s]` | `[XX:%s]` (e.g. `[DSMH:%s]`) | Debug print prefix in `Debug.lua` |

Also update `DzakTools.toc` (after renaming it):
- `## Title:` to your display name
- `## Notes:` to your real description
- `## SavedVariables:` to match your new `MyAddonDB` replacement
- `## DefaultState:` change `Disabled` → `Enabled` once you're ready to ship

### 3. Replace the placeholder data

In `Main.lua`:

- `ns.DEFAULT_PRIMARY_LIST` is a **set** keyed by numeric id (`{ [id] = true, ... }`). Fill with your real defaults or empty it.
- `ns.DEFAULT_SECONDARY_LIST` is an **array of tagged ids** (`{ { key = "...", id = N }, ... }`). Fill or empty.

If your addon doesn't need two lists, delete the unused one from `Main.lua` and the matching section from `Settings.lua`.

### 4. Wire up your actual logic

The template's event hook is just a placeholder (`PLAYER_ENTERING_WORLD` with a debug print). Replace the body of the `OnEvent` script with whatever events your addon needs.

The `ns.SetEnabled(value)` helper has a `TODO` comment — when your addon is disabled, you typically want to hide its UI and clear runtime state there.

### 5. Match the anchor size

`Anchor.lua` defaults to 64×64. Change it to match whatever you display on top of the anchor. Your displayed element should be parented to (or anchored to) `ns.anchorFrame` so it follows.

---

## Module reference

### Debug.lua

```lua
ns.Debug:isEnabled()        -- true iff MyAddonDB.debug == true
ns.Debug:print(label, ...)  -- no-op when disabled; safely stringifies args
```

Slash: `/myaddondebug [on|off]` (toggle if no arg).

The safe-stringify helper handles `nil`, numbers, strings, booleans, tables, and protected metatables without throwing.

### Anchor.lua

Creates `ns.anchorFrame`, a `Frame` registered with LibEditMode. The frame is invisible (no texture) but draggable in Edit Mode. Its position is persisted to `MyAddonDB.anchor.{point, x, y, enabled}`.

To put something on top of the anchor:

```lua
local icon = ns.anchorFrame:CreateTexture(nil, "ARTWORK")
icon:SetAllPoints(ns.anchorFrame)
icon:SetTexture(...)
```

Or for a Frame:

```lua
local f = CreateFrame("Frame", "MyDisplayFrame", ns.anchorFrame)
f:SetAllPoints(ns.anchorFrame)
```

If you want per-frame Edit Mode controls (sliders, checkboxes), call `lem:AddFrameSettings(anchor, { ... })`. The old `BallsAnchor\Core.lua` that used to sit in this folder had a worked example; recover it from git history if you need it.

### Main.lua

Holds:

- `ns.DEFAULT_*` tables — your defaults, copied into SavedVariables once on first run.
- `SeedDefaultsIfNeeded()` — runs at file load; gated by the `MyAddonDB.seeded` flag so addon updates won't clobber user edits.
- Public helpers used by `Settings.lua`:
  - `ns.IsEnabled()` / `ns.SetEnabled(v)`
  - `ns.AddPrimary(id)` / `ns.RemovePrimary(id)` / `ns.ResetPrimaryDefaults()`
  - `ns.AddSecondary(key, id)` / `ns.RemoveSecondary(key, id)` / `ns.ResetSecondaryDefaults()`
- An event-handler skeleton.
- The `/myaddon` slash command (bare command opens settings; `/myaddon status` prints a state summary).

### Settings.lua

A `Settings.RegisterCanvasLayoutCategory` panel with three regions stacked vertically:

1. **Master enable** — a single checkbox bound to `ns.IsEnabled` / `ns.SetEnabled`.
2. **Primary List** — numeric ID input, Add button, Reset Defaults button, scrollable list of rows. Each row shows an icon, the ID, and a name (looked up via `C_Spell.GetSpellInfo`), with a red X to remove.
3. **Secondary List** — same shape, plus a free-text "Key" input. Each row shows `[key] id name`.

The row name/icon lookup assumes IDs are spell IDs. For non-spell IDs, swap the `FormatLine` helper:

```lua
-- For item IDs:
local function FormatLine(id, prefix)
    local item = Item:CreateFromItemID(id)
    -- ... use item:GetItemName() / item:GetItemIcon()
end
```

`ns.OpenSettings()` opens the panel programmatically. Bare `/myaddon` calls it.

---

## Data layout

After first load, `MyAddonDB` looks like:

```lua
MyAddonDB = {
    enabled = true,
    debug = false,
    seeded = true,
    anchor = { point = "CENTER", x = 0, y = 0, enabled = true },
    primaryList = { [111111] = true, [222222] = true },
    secondaryList = {
        { key = "ExampleKey", id = 333333 },
    },
}
```

The `seeded` flag is set once and never cleared. If you later add new entries to your `DEFAULT_*` tables, **existing users won't pick them up** — they'll see only what they had plus what they've added. That's intentional (avoids clobbering user choices). Provide a Reset Defaults button so users can opt in.

If you change the schema in a way that requires a migration, bump a separate version field and migrate in `SeedDefaultsIfNeeded()` before the `seeded` check.

---

## Conventions worth keeping

- **`ns.Debug:print` is always safe to call**, even before `MyAddonDB` exists. The `isEnabled()` short-circuit handles `nil` DB.
- **Defaults stay in code**, not in SavedVariables. SavedVariables is the user's working copy; code is the source of truth for "what defaults look like."
- **Public helpers go on `ns`**, not as new globals. The slash commands and Blizzard Settings categories are the only globals exposed.
- **No `_G.MyAddon = ns`**. If you need to expose an external API, name the public functions explicitly (`function MyAddon_Foo(...) end`) — see `C:\Repos\WoW\DandersFrames\API.lua` for a worked example of that pattern.

---

## See also

- `C:\Repos\WoW\DzakSMeldHelper\` — the addon this template was extracted from. Reading its source side-by-side is the fastest way to understand how the pieces fit together in a real addon.
- `C:\Repos\WoW\DandersFrames\API.lua` — example of a clean public-API surface for cross-addon integration.
