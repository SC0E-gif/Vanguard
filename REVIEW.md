# Vanguard — Prototype Review

*Project: Godot 4.6 (Mobile renderer), GDScript, portrait 832×1248*
*Review date: 2026-05-03*
*Scope: read-only review of all `scripts/`, `scenes/`, and `resources/` content. No edits made.*

---

## 1. What the game is, today

Vanguard is a tap-to-cast tower defense with a gacha collection meta. A run looks like this:

`MainMenu → Roster (placeholder) / Summon (gacha) / Play → HeroSelect (pick 3 owned heroes) → Battle (defend a danger line)`

In Battle, enemies spawn at the top of a portrait viewport and "step" their way down the field with randomized lateral wobble. Three Hero buttons sit at the bottom; tapping a ready hero arms an `AttackPreview` that follows the cursor and shows the hero's hit shape. Tapping above the danger line confirms the strike, instantiates an `AttackInstance` that runs a single physics shape query against enemies in the area, applies damage, and registers kills. Lives are lost when an enemy crosses the danger line. Three back-to-back waves drain the wave list and a "WAVES COMPLETE" message prints to the console.

That core loop is functional end-to-end. You can summon heroes, build a roster, take them into combat, and win/lose. The skeleton is real.

---

## 2. Architecture and node structure

### 2.1 What's strong

**Three-autoload backbone.** `SignalBus`, `LevelManager`, and `PlayerManager` are the right three globals for a project at this stage. `SignalBus` is a clean event-bus pattern — `attack_confirmed`, `hero_activated`, `kill_registered`, `life_lost`, `game_over`, `all_waves_complete` — and most of the cross-scene wiring goes through it instead of direct node lookups. That is the single best architectural decision in the project and it should hold up well as you add features.

**Resource-driven content.** Heroes, enemies, waves, levels, and attack shapes are all `Resource` subclasses (`HeroData`, `EnemyData`, `WaveData`, `LevelData`, `ShapeRect`) loaded from `.tres` files. This means new content is data, not code: adding a level is editing a `.tres`, not writing GDScript. `HeroRegistry` collects all heroes into a single `.tres` so the gacha pool is a single source of truth. This is the foundation that will let the game scale.

**Clean folder layout.** `scripts/`, `scenes/UI/`, `scenes/enemies/`, `resources/heroes/`, `resources/enemies/`, `resources/levels/`, `resources/shapes/`. Easy to navigate.

**Scene composition is mostly sensible.** `Battle` owns a `Battlefield` (gameplay node, drawing the danger line, parenting enemies, spawner, and attack preview) and a `UILayer` (a `CanvasLayer` for HUD). Separating gameplay from HUD onto a separate canvas layer is correct.

**Signals live on data flow boundaries.** `HeroButton → SignalBus.hero_activated → AttackPreview.arm` and `AttackPreview → SignalBus.attack_confirmed → battle.gd → AttackInstance.setup` is exactly the kind of decoupling you want. `HeroButton` doesn't know what an `AttackPreview` is, and `AttackPreview` doesn't know what a `Battle` is.

### 2.2 What's fragile

**Hardcoded node paths in `battle.gd`.** The `_ready()` call grabs nodes via `$Battlefield/AttackPreview`, `$UILayer/UI/CenterContainer/HeroRow/HeroButton`, etc. Three buttons are also hand-bound by name (`HeroButton`, `HeroButton2`, `HeroButton3`). This will break the moment you reorganize the scene or want a 4th hero slot. A loop over `HeroRow.get_children()` and an exported array of `HeroButton` nodes (or a `@onready` group lookup) would make this configuration instead of code.

**Dead `hero_data` exports in `battle.tscn`.** `hero_button.gd` has `@export var hero_data: HeroData` commented out, but `battle.tscn` still assigns `hero_data = ExtResource("9_okw7b")` (and 10, 11) on each button. Those lines are no-ops — the real assignment happens in `battle.gd._ready()` via `btn_1.setup(PlayerManager.selected_heroes[0])`. The dead state is misleading on inspection and will quietly diverge from intent.

**`enemy.tscn` ships an `AnimatedSprite2D` that is hidden.** The node exists with proper goblin atlas frames and an autoplay animation, but `visible = false` and the script paints a `ColorRect` instead. Sprites are imported but unused. Either the colored rect is the prototype look (then remove the AnimatedSprite2D, or invert the visibility) or the sprites are the intended look (then `_ready()` should set the animation based on `data` and hide the rect). Right now both worldviews coexist.

**Level/UI dimensions are coupled.** `LevelData.danger_line` is a float on the resource (980 in `level_01.tres`), while the `Battle.tscn` UI puts the hero row at `offset_top = 980.0`. Those are the same number expressed in two unrelated places. If you tune one, you have to remember to tune the other. Driving the UI offset from `LevelManager.current_level.danger_line` at `_ready()` would remove the duplication.

**`PlayerData.collection` has two definitions.** The class default initializes only three heroes (`MERRIWEATHER`, `ZANDER`, `VALE`), but `PlayerManager.initialize_new_player_data()` re-initializes the dictionary against every value in the `HEROES` enum. The class default is essentially dead code, kept alive only because it isn't doing harm. `migrate_collection()` exists precisely because of this kind of drift — a good defensive pattern, but worth knowing it's there.

**The `AnimatedSprite2D` autoplay/animation assignment is contradictory.** `animation = &"armored_goblin"` and `autoplay = "unarmored_goblin"`. Mostly cosmetic since the node is hidden, but it's the kind of detail that will surprise you when you turn the sprites on.

**`HEROES` enum lives in `PlayerManager`.** It's referenced cross-cut (`HeroData.hero_id: PlayerManager.HEROES`, `PlayerData.collection`, `HeroRegistry`). `hero_registry.gd`'s comment block says: *"To add a new hero: add to enum, restart Godot, create resource…"*. That ergonomic friction will get worse as the cast grows. A `class_name HeroIDs` global enum (or just letting `hero_id` be a `StringName`) would let you add heroes without bouncing the editor.

---

## 3. Code-level observations

### 3.1 Bugs and likely-bugs

**`hero_select.gd` line 35: `card.set_pressed_no_signal(true)`.** When a 4th selection is attempted with three already chosen, this *re-presses* the new card instead of canceling it. The intent is clearly "bounce them off — they can't add a fourth," but `true` keeps the toggle pressed; it should be `false`. Right now the card visually shows pressed even though it isn't tracked in `selected_heroes`. Sound only, no logic break, but it is a false UI signal.

**`main_menu.gd` lines 8–9: essence cheat in production code.**
```gdscript
PlayerManager.player_data.essence = 100000
PlayerManager.save_player_data()
```
Every visit to the main menu hard-resets essence to 100k and writes it to disk. That's a debug shortcut for testing summons; it overwrites whatever the player legitimately spent, so the gacha economy currently doesn't exist. Worth gating behind a flag or removing.

**`enemy.gd`'s "fallback movement" branch is dead.** During the non-stepping interval, the script sets `velocity = Vector2(wobble_offset * 0.2, 0)` and calls `move_and_slide()`. But `wobble_offset` is declared and never assigned anywhere — it stays at `0.0`. So `move_and_slide()` is being called every physics frame with zero velocity. Either remove the branch entirely (the tween does the real work) or feed it a real value (e.g., a sine of `time_alive` against `data.lateral_wobble`).

**`time_alive` and `kills_per_hero` are tracked but never used.** Both are computed correctly. Neither appears in any UI or logic path. Either wire them up (per-hero MVP medal at end of run, run-time-based scoring) or delete them.

**Signal payload mismatches.** `SignalBus.life_lost` is declared `signal life_lost()` (no args) but emitted with `lives_remaining` from `LevelManager.lose_life()`. Same with `kill_registered` (no args declared, emitted with `total_kills`) and `attack_cancelled` (no args declared, emitted with `current_hero_data`). Godot tolerates this — extra args are dropped — but it makes the signal's contract unreadable. Declare the args you actually emit.

**`AttackInstance` ignores `polygon_points` for damage.** `attack_preview.gd` draws either a polygon (Zander) or rects (everyone else), but `attack_instance.gd` only iterates `hero_data.collision_rects`. Zander's *visual* attack is a plus-sign polygon, but his *hitbox* is the union of two rects — which happens to approximate the polygon, but the divergence will bite as soon as you make a hero whose visual differs from its rects. Either compute the hitbox from the polygon or commit to "polygon is purely cosmetic, rects are truth" in `HeroData`'s comment block.

**`battle.gd._on_all_waves_complete` doesn't end the game.** It prints and that's all. There's no win UI, no scene change, no return to the main menu, no reward. The player is left holding a quiet battlefield.

**`enemy_spawner.gd` advances waves on either count or duration, whichever fires first.** `wave_01.tres` has `enemy_count = 45, spawn_interval = 0.7`, no `duration` set (defaults to `30.0`). At 0.7s/spawn × 45 = 31.5 seconds — slightly longer than the 30s duration default. So wave 1 ends on duration *one enemy short* of its specified count. Probably not what you intended — the count should be the cap, with duration as a safety net. Worth being explicit about which one is supposed to win.

**`migrate_collection()` doesn't save.** It mutates `player_data.collection` to add missing keys but never calls `save_player_data()`. The added keys persist only because the next `pull()` saves. If a player launches the game post-migration, hits "Roster," and quits, the migration is lost.

**`save_player_data()` writes to `user://player_data.tres`.** Resource saves of nested `Resource` arrays in `user://` are fine for single-machine save data but won't survive a `class_name` rename or a script restructure. Worth being aware that this isn't a stable format for forward compatibility.

### 3.2 Style & maintainability

**`hero_button.gd._process` modulates the button every single frame even when ready.** The `if not is_ready` block does the work; once ready, `modulate = Color.WHITE` is set in the cooldown-end branch. That's fine, but `text = str(snapped(cooldown_remaining, 0.1))` produces a string like `"4.7"` which jitters between 4.6 and 4.7 visibly. `ceil()` reads better for cooldown UI.

**`pull_ten()` is hand-unrolled.** Ten manual calls to `pull()`. A simple `for i in range(10): result.append(pull())` is more honest. Also, `pull()` already saves; `pull_ten()` saves again at the end — a redundant write.

**`pull()` returns `null` on insufficient essence.** Callers don't check. `pull_ten()` will silently fill its array with `null` and the result screen will crash on `null.name`. Worth a guard, or returning an explicit failure state.

**Lots of `print()` debugging lying around.** `enemy_spawner.gd`, `attack_instance.gd`, `battle.gd._on_game_over`, `hero_select.gd`, `main_menu.gd`. Migrate to `print_debug()` (gated by debug builds) or just remove.

**Many `_process` callers that could be event-driven.** `hero_select.gd._process` polls every frame to check whether 3 cards are selected so the Play button can be enabled. Toggle it inside `_on_card_toggled` instead — that's the only place `selected_heroes` changes.

**`@onready var hero_registry: HeroRegistry` is declared but the actual load happens in `_ready()` via `ResourceLoader.load(...)`.** Just `@onready var hero_registry = preload("res://resources/hero_registry.tres")` would be one line and let you drop the manual load.

---

## 4. Where the functionality is

Roughly graded:

- **Combat core:** ~80% built. Tap-to-cast, shape preview, physics query, damage, kill registration, life loss, danger line — all present. Missing: end-of-run UI, restart, win/lose flow, polygon-as-hitbox unification.
- **Wave system:** ~70%. Three waves load in sequence, enemy types come from data, lane spawning works. Missing: telegraph for wave transitions, boss waves, real `duration` discipline.
- **Enemy AI:** ~50%. Step-and-sway with per-enemy speed jitter is charming. Missing: variety beyond armored/basic, no aggro/dodge/block behavior, the dead `move_and_slide` branch, no death animation.
- **Hero system:** ~75%. Data-driven shapes and cooldowns work. Missing: hero abilities beyond "rectangle of damage" (no DoT, slow, knockback, AoE pulse, splash, chain, summon). No hero levels/upgrades from duplicates.
- **Gacha & meta:** ~70%. Pity timers, rarity pools, single + 10-pull, persistence, dupe tracking — all in place. Missing: animation/reveal sequence, hero details on hover, dupe-to-essence conversion, the essence cheat in `main_menu.gd` overrides actual economy.
- **Hero selection:** ~80%. Card-toggle picking with rarity-colored borders. Missing: party constraint UI ("pick 3"), preview of hero abilities, the off-by-one toggle bug.
- **Roster screen:** ~5%. Empty `_ready()` with a back button. Just stubbed.
- **Main menu:** ~60%. Three buttons that route correctly. The essence cheat is in here. No settings, no audio, no credits.
- **HUD/feedback:** ~40%. Lives + Kills labels update. Missing: cooldown ring on hero icon (text only), kills per hero, score, combo, hit feedback (flash exists for damage but no juice on kill).
- **Audio / VFX / Animation:** ~0%. No music, no SFX, no particles, no screen shake, no death animation, no spawn telegraph, no UI sounds.

---

## 5. Mechanical next steps (the most valuable ~10 things to do next)

In rough priority order — first ones unblock everything else:

1. **Win/lose UI + restart loop.** The most impactful single change. A modal that shows "Cleared!" or "Defeated" with kills, lives remaining, time, and a Retry / Menu button. Currently `_on_game_over` just freezes the tree. Without this, no one playtests past one run.

2. **Connect `polygon_points` to the actual hitbox** (or commit to "rects only, polygon is decoration" and update Zander). Right now visual ≠ hit, which silently invalidates clever shape design.

3. **Remove the essence cheat in `main_menu.gd`** and let the gacha economy actually exist. Otherwise pulls don't matter.

4. **Hero ability variety beyond shape.** Statuses (slow, freeze, burn DoT), area-only-on-hit-enemy, knockback, lifesteal-of-time-pressure (delay danger line for 3s), pull-to-center. Three shapes × three effects produces nine archetypes from minimal new code. This is where the game becomes more than a one-screen prototype.

5. **Dupe-to-essence (or shards-to-upgrade).** Right now duplicates are tracked but inert. Either auto-convert to essence (gacha loop closes) or use them to level up the hero (cooldown ↓, shape size ↑, damage ↑). The collection number then has meaning.

6. **Per-hero kill display & "MVP" at end of run.** `kills_per_hero` is already tracked. Showing it gives the player a reason to choose differently next run.

7. **More enemy variety from data alone.** Splitter (spawns two on death), Shielded (damage cap per hit), Flier (ignores some shapes), Fast (sprints final third). Cheapest content to add and dramatically expands the puzzle. New `EnemyData` fields, new behaviors keyed by them.

8. **Wave telegraph.** "Wave 2 incoming…" 2-second pause + label. Currently waves transition with no signal to the player. Trivially small change with real readability impact.

9. **Cooldown ring on the hero button** (instead of/in addition to the seconds text). Use `_draw()` with `draw_arc` driven by `cooldown_remaining / current_hero_data.cooldown`. Mobile players read shapes faster than digits.

10. **Bosses every N waves.** A single oversized enemy with `hp = 30`, slower step interval, bigger hitbox. Tests how shape choice feels under pressure and makes runs have a shape, not just a duration.

Quieter but worth it: data-drive the UI offsets from `LevelData`, replace the `$Foo/Bar` paths in `battle.gd` with exported references, kill the dead AnimatedSprite2D or wire it up, save inside `migrate_collection`, declare signal payloads.

---

## 6. The game itself — appeal and how to grow it

### 6.1 What's already appealing

**Tap-to-place shapes feels good in theory.** The mechanic — pick a hero, see their distinct shape ghost on the field, place it where it kills the most enemies — is a real puzzle each second. Column hero is for vertical lanes. Sweep is for horizontal lines. Cross is for clusters. Square is for everything-in-front-of-me. That's a tight design vocabulary; you don't see it copied elsewhere on mobile, and it reads instantly.

**Portrait-mode tap-to-cast.** Holding the phone in one hand, tapping with the thumb. The 832×1248 viewport, the bottom hero row, the danger line about 80% down the screen — that geometry is a one-thumb game. That's a deliberate, mobile-native choice and it's worth defending.

**Gacha + roster + run-prep loop.** Even at this prototype level, "Summon → unlock → take into a run" closes a meta loop. Players who like collection games will already feel the pull. The pity timers (rare at 10, legendary at 50) are genre-correct.

**The shape language is teachable in ~3 seconds.** Compared to a typical mobile RPG's 40-stat tooltip, "this hero hits in a plus" is a win.

### 6.2 What it lacks, in roughly the order players will notice

- **No audio.** Single biggest perceived-quality gap on mobile. Even three decent SFX (cast, hit, kill) and one looping bed change everything.
- **No visual juice.** No screen shake on kill, no hit flash beyond the red `ColorRect`, no particles on attack confirm, no cooldown ring on the buttons. The mechanic is good; the response to the mechanic isn't there yet.
- **No hero personality.** Names exist, portraits exist, but there are no hero descriptions, voice lines, taglines, or even a sentence of lore. "Why am I collecting these?" needs an answer beyond "they have shapes."
- **No progression beyond unlock.** Once you've pulled a hero, they're done. No hero levels, no talents, no ascensions, no equipment.
- **No metagame for free-to-play retention.** No daily login, no quest list, no event banner, no gear, no resource regen on a timer. (For a prototype this is fine; flagging it as the next-shaped hole after polish.)
- **One level.** `level_01.tres` is the entire content roster. Three waves. No level select, no map, no boss-rush mode, no endless mode.
- **No story scaffolding.** Why are you defending? Who is the Vanguard? Even one paragraph of pretext on the title screen anchors a player.

### 6.3 Strategic moves to grow appeal

If your goal is *prototype quality first* (showing it to people, getting feedback, getting funding/playtesters):
the highest-leverage additions are **audio**, **VFX juice**, **win/lose UI**, **one boss fight**, and **a second level with visibly different enemies**. Those five together turn a tech demo into something a stranger can play for ten minutes and remember.

If your goal is *mechanical depth*:
**ability effects**, **enemy variety**, and **hero leveling via dupes** are the three levers that compound. Each one multiplies the others. Six heroes × three effect types × six enemy types × four hero levels = a real game's worth of decisions, all from data files.

If your goal is *retention*:
**daily essence regen**, **rotating banners**, **a roster screen with stats**, **achievements** (already-tracked `kills_per_hero` becomes "1,000 kills with Zander"), and a **clear endgame**. Mobile gachas live or die on the calendar.

The strong creative bet here is the shape language. Lean into it. Heroes whose shapes interact (overlap two hero shapes for a combo bonus), enemies that resist certain shapes ("only takes damage from horizontal shapes"), boss telegraphs that demand specific shapes — these all use the mechanic the game already has, and none of the competitors on the App Store do this.

---

## 7. Summary

Vanguard is a real prototype, not a slice. The architecture is principled: autoloads, signal bus, resource-driven content, clean folder layout. The combat loop is functional; the gacha loop is functional; the hero-selection loop is functional. What's missing is mostly the surface that turns a working prototype into something that *feels* like a game — audio, visual juice, win/lose flow, hero personality — plus a handful of bugs and dead code branches in the existing systems.

The mechanical bet (place-a-shape tap defense + gacha) is differentiated and reads instantly on mobile. The data model is set up to let you expand content without touching code, which is exactly the position you want to be in for a one-developer project.

The single most valuable work, in priority order: end-of-run UI, the essence cheat removal, hero ability effects (not just shapes), polygon-as-hitbox, and audio. Do those five and Vanguard stops being a prototype.
