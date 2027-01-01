# Changelog

## Unreleased

- Add `palette="slate-graphite"` to `Theme.scope`. Light mode keeps Slate colors. Dark mode adds a charcoal header, separate panel surfaces and blue actions. Rename any saved custom palette with the ID `slate-graphite` before upgrading. All existing presets keep their colors.

- `Theme.scope` now accepts `typography="compact"` to use the control size for body text. Default typography and all density settings keep their existing behavior. Compare both sizes in Storybook under Design System, Appearance and the theme matrix.

### Upgrade notes

- `Jidoka.UI.project/3` returns an `:invalid_options` error for an option
  other than `:status`, `:metadata` or `:catalog`. It validates a map
  definition against its Catalog, so pass `catalog:` for a custom Catalog.
- `Jidoka.UI.validate/2` takes the Catalog first, like
  `SurfaceCatalog.validate_surface/2`. The Surface-first order still works
  and is deprecated.
- `Jidoka.UI.Agent.Projector.instantiate/5` replaces the deprecated
  `project/5`. It wraps a Projector error that is not an exception in a
  `Jidoka.UI.Error` with code `:projector_failed`.
- Plumbline 1.0.0-rc.1 replaces 0.7.0. Run `mix plumbline` to check the package.

### Changes

- `use Jidoka.UI, catalog: MyApp.Catalog` now compiles when the Catalog module
  is in the same Mix project. The DSL used to fail with "Catalog module does
  not export catalog/0" if Mix had not compiled the Catalog yet.
- `mix jidoka_ui.tokens --root DIR` reads and writes the token files under
  `DIR` instead of the current directory. The task now rejects unknown flags.

## [0.7.0](https://github.com/agentjido/jidoka_ui/tree/v0.7.0) (2026-12-21)

### Upgrade notes

- The programmable API now uses `Jidoka.UI`. The combined package requires
  Jido `3.0.0-beta.3`. Check the host's dependency constraints before you
  replace `Jido.UI`. See the [migration guide](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/guides/programmable-ui.md).
- Mineral is the default palette. Select `palette="standard"` to keep the
  previous blue palette.
- The Phoenix example moved from `ui_spike/` to `examples/phoenix/`.
- Northline is now in `examples/northline/`. Open the static page at
  `examples/static/index.html`. Run the lifecycle example with
  `mix run examples/lifecycle/run.exs`.

### Changes

- Added scoped themes, reusable blocks, recipes and a Storybook library.
- Added an optional Flow Builder with Easel. Hosts that use it must add
  `{:easel, "~> 0.3.4"}` and load the matching package CSS and hooks.
- Applied shared scrollbar colors and widths to themed content.
- Added package metadata, license notices and a Phoenix installation check.
- Added Northline integration tests and CI. Plumbline now requires the
  Type checked level, at least 91% line coverage and both graph behavior checks.
- Added type specifications for the component and authoring APIs.
- Fixed progress gauges so the reported value stays within the displayed range.
- Invalid snapshot routes and malformed definition or surface attributes now
  return validation errors.

## [0.6.0](https://github.com/agentjido/jidoka_ui/tree/v0.6.0)

This tag predates the combined package.
