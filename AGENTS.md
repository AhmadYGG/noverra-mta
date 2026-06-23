# Mochi Roleplay — Agent Guide

## What this is

MTA:SA (Multi Theft Auto: San Andreas) roleplay gamemode resource. Pure Lua + JS/CSS (CEF panels). Not a monorepo. No build system, package manager, tests, or linters.

Script naming: `s-*.lua` = server-side, `c-*.lua` = client-side (MTA convention, enforced by `meta.xml` `type` attribute).

## Entrypoints

- `meta.xml` — MTA resource manifest, defines every script/browser/file and load order
- `main.lua` — server entrypoint: `db.init()` → `ModuleManager.init()` → register/load/start all business modules → timers
- `core/s-database.lua` — auto-runs `db.migrate()` on connect (creates all tables)

## Directory layout

| Directory | Purpose |
|-----------|---------|
| `core/` | Engine: utils, logger, config, database, event bus, module manager |
| `shared/` | Cross-context constants + functions (included for both server and client in meta.xml) |
| `business/` | Feature modules (auth, characters, economy, inventory, vehicles, housing, jobs, emergency, admin, phone, clothing, gacha, shops, bans, voice, status) |
| `interface/` | MTA event handlers, command handlers, exports, bridge (Lua↔CEF), CEF panels, HUD |

## Module system (`core/s-module.lua`)

Business modules are registered in `main.lua` with explicit dependencies. Lifeycle: `register()` → `load()` (calls `onLoad`) → `start()` (calls `onStart`). Dependencies are resolved recursively. All modules have names matching their `business/` subdirectory.

## Database

- **MySQL** primary (`host=127.0.0.1;dbname=mochimta`, user `root`, no password) — **auto-falls back to SQLite** if MySQL unavailable
- Schema defined inline in `core/s-database.lua:db.migrate()` — both `sql_schema.sql` and `mochimta.sql` exist but the code uses the inline version
- Authored SQL dump in `sql_schema.sql` is canonical for reference; migrate is the executable truth
- SQLite `.db` file lives at `db/mochimta.db`
- DB helper: `db.query()` (returns rows), `db.exec()` (returns bool), `db.insert()`, `db.update()`, `db.row()`, `db.scalar()`, `db.exists()`

## Event bus (`core/s-eventbus.lua`)

`EventBus` wraps MTA events. All event names defined in `EventBus.EVENTS` (`s-eventbus.lua:60-123`). Use `EventBus.on()` / `EventBus.emit()` with priority-based ordering.

## CEF Bridge (`interface/c-bridge.lua` + `interface/bridge.js`)

Bidirectional Lua ↔ JS communication. `Bridge.inject(browser, actionMap)` injects a JS bridge that routes `window.bridge.emit(action, ...)` to server/client events or native JS functions. `Bridge.call()` invokes JS functions with type marshalling.

## Commands (`interface/commands/s-commands.lua`)

Registered via `Commands.register(name, handler, minAdminLevel)`. Admin commands use admin level thresholds (1 = Trial, 5+ Senior, 8 = Developer, see `constants.lua:42`).

## Exports (`interface/exports.lua`)

All functions registered as globals (e.g., `getPlayerMoney(player)`) for MTA's export system. Also callable directly as `Export.*`.

## Config (`core/s-config.lua`)

Hardcoded Lua table. Accessed via `getConfig("key.subkey")`, mutated via `setConfig("key.subkey", value)`. No external config file.

## Auth

Password hashing: `md5(password .. "mochi_salt_2024")` in `shared/functions.lua:66`.

## Client-specific

- `c-core.lua` — client initialization, notification rendering (DX)
- `c-bridge.lua` — all CEF browser management
- `interface/c-disable_defaults.lua` — disables MTA defaults
- Each CEF panel lives in `interface/<name>/` with `.html`, `.js`, `.css`

## Commands when working here

No test/lint/build commands exist. To verify changes: restart the resource in MTA server or inspect via MTA debug console (`debugscript 3`). Logs written to `logs/mochi.log`.
