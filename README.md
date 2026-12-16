# Imperial Localization

[![CI](https://github.com/KylesWilliams/imperial-localization/actions/workflows/tests.yml/badge.svg)](https://github.com/KylesWilliams/imperial-localization/actions)

**v0.3.0 development preview · MIT · Lua 5.1 / GLua**

Independent translation dictionaries, fallback locales, safe placeholder interpolation and missing-key reports.

```lua
local L = dofile("lua/imperial_localization/core.lua")
local catalog = L.new("en")
catalog:register("en", {welcome = "Welcome {name}"})
catalog:register("tr", {welcome = "Hos geldin {name}"})
print(catalog:translate("tr", "welcome", {name="Player"}))
```

In Garry's Mod copy the repository to garrysmod/addons/imperial-localization and use ImperialLocalization.new("en"). Catalog instances are isolated. Register dictionaries in the realm where they are used; no network synchronization is provided. Explicit local JSON loading is available below.

Run tests with `lua5.1 tests/test_core.lua`. CI configured; live GMod verification pending. Comprehensive language-specific plural rules remain future work. See ROADMAP.md. No private server files included.

## Locale negotiation and plurals

Register keys such as items.one and items.other. Call catalog:plural("en-US", "items", 2) to interpolate {count}. Regional and case variants resolve against registered locales, falling back to the base language and configured fallback. English uses one/other, Turkish uses other; other locales use a simple English-style default, not full CLDR rules. Normal translate() also uses locale negotiation. Explicit plural keys are plain strings and remain compatible with existing dictionaries.

## Local JSON catalogs

Place a UTF-8 JSON object such as `{"welcome":"Merhaba {name}"}` in `garrysmod/data/imperial_localization/tr.json` on the realm where it will be used. Call `ImperialLocalization.LoadDataJSON(catalog,"tr","tr")`. Filenames are simple identifiers without an extension; the helper only reads the fixed DATA subdirectory. The pure Lua method `catalog:loadJSON(locale,text,decoder)` accepts an explicit JSON decoder and merges valid string entries atomically. Limits: 256 KiB, 4096 entries per load, 128-byte keys and 4096-byte values. `catalog:export(locale)` returns a copy of the exact registered dictionary. No network or automatic file distribution. Tests mock the decoder; actual engine JSON/file APIs remain unverified.
