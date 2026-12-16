# Imperial Localization

[![CI](https://github.com/KylesWilliams/imperial-localization/actions/workflows/tests.yml/badge.svg)](https://github.com/KylesWilliams/imperial-localization/actions)

**v0.1.0 development preview · MIT · Lua 5.1 / GLua**

Independent translation dictionaries, fallback locales, safe placeholder interpolation and missing-key reports.

```lua
local L = dofile("lua/imperial_localization/core.lua")
local catalog = L.new("en")
catalog:register("en", {welcome = "Welcome {name}"})
catalog:register("tr", {welcome = "Hos geldin {name}"})
print(catalog:translate("tr", "welcome", {name="Player"}))
```

In Garry's Mod copy the repository to garrysmod/addons/imperial-localization and use ImperialLocalization.new("en"). Catalog instances are isolated. Register dictionaries in the realm where they are used; no network synchronization or file loading is provided.

Run tests with `lua5.1 tests/test_core.lua`. CI configured; live GMod verification pending. Plurals, locale negotiation and external translation files are future work. See ROADMAP.md. No private server files included.
