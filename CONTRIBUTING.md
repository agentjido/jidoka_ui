# Contribute to Jidoka UI

Use Elixir 1.20, Erlang/OTP 29 and Node.js 24 to run the checks below.
The package, Storybook, Northline and the Phoenix starter have separate
Mix projects and lock files.
Node runs the asset tests with its built-in test runner. It needs no npm
packages.

## Check a change

Run these commands from the repository root.

```sh
mix deps.get --check-locked
mix format --check-formatted
mix compile --warnings-as-errors
mix test --warnings-as-errors
node --test test/foundations/assets.test.mjs
mix jidoka_ui.tokens --check
mix jidoka_ui.lint_colors --verbose
mix jidoka_ui.contrast
mix plumbline.ci
```

Use `mix test test/blocks` to run one group. Put a regression test next to
the behavior it protects.

| Directory | Coverage |
| --- | --- |
| [Foundations](test/foundations) | Theme, tokens, catalog and package assets |
| [Components](test/components) | Component markup, inputs, accessibility attributes and events |
| [Blocks](test/blocks) | Composed interfaces, recipes and Flow Builder |
| [Programmable UI](test/programmable) | Definitions, authoring, rendering, runtime, persistence and compatibility |
| [Plumbline](test/plumbline) | Shared children, cycles, missing references and unreachable nodes or regions |
| [Storybook](storybook/test) | Gallery, examples, LiveView events and the Easel integration |
| [Northline](examples/northline/test) | Connected LiveViews, shared assets, navigation, forms and HTTP errors |

Run the gallery checks in a subshell to keep the working directory unchanged.

```sh
(cd storybook && mix deps.get --check-locked && mix format --check-formatted &&
  mix compile --warnings-as-errors && mix jidoka_ui.index --check &&
  mix test --warnings-as-errors)
```

Run the [Northline checks](examples/northline/README.md#check-source-changes)
when you change components used by the application. The Northline CI job
runs independently of the package tests. Finish any builds in `examples/`
before you run Plumbline. It checks that its inputs stay the same during a run.

For a visual change, include the story URL, the steps to reproduce the
problem and the result in light and dark modes. Check keyboard access,
focus and overflow at narrow widths. See the
[keyboard contracts](docs/reference/keyboard-contracts.md).

## Check package quality

Mix installs Plumbline for development and tests on Elixir 1.20.
Run `mix plumbline.ci` to check the package against the
[approved standard](test/plumbline/standard.lock). Then run
`mix plumbline.climb` to see the next steps. This project requires the
Type checked level, at least 91% line coverage and both graph behavior checks.
CI runs Doctor to check documentation and type specifications. It runs
Dialyzer to check for type errors and unused warning filters.

Use `mix plumbline.lock` to preview a change
to the required level. Review any lock change with the tests that support it.

The [behavior requirements](test/plumbline/standard.exs) describe how
definitions and surfaces handle graph references. Run
`mix test test/plumbline/behavior` for a quick check. To see whether
the tests catch changes to the shared graph check, run these commands.

```sh
mix plumbline.challenge definition.topology --module Jidoka.UI.Topology
mix plumbline.challenge surface.topology --module Jidoka.UI.Topology
```

## Edit design tokens

Edit [source.json](priv/tokens/source.json). This file defines the palettes,
colors, spacing, typography, motion and icon masks. The Elixir compiler reads
it when it builds the theme.

Run `mix jidoka_ui.tokens`. Include the generated
[CSS variables](priv/static/jidoka_ui/tokens.css),
[resolved JSON values](priv/static/jidoka_ui/tokens.json) and
[token reference](docs/reference/design-tokens.html) with the source change.
The stylesheet imports the CSS. Tools can read the JSON without a browser.

## Maintain assets

Host applications can use the checked-in [stylesheet](priv/static/jidoka_ui.css)
and [hook registry](priv/static/jidoka_ui/hooks.js) directly. Keep the relative
paths intact. Hosts with a bundler can import both files in their existing build.

- Run [scripts/generate](scripts/generate) only when you change the selected
  Chelekom components or update the generator. It rewrites the generated files.
  It then applies the [chart fixes](scripts/chelekom-charts.patch) and
  restores the [component type specifications](scripts/chelekom_specs.exs).
  Start with a clean checkout and review the diff.
- Chelekom writes temporary copies to `assets/vendor/`. The
  [asset generator](scripts/chelekom_assets.exs) reads the selected hook metadata
  from the pinned dependency, applies the [keyboard patch](scripts/chelekom-hooks.patch)
  and writes the package assets under `priv/static/jidoka_ui/`.
- [scripts/contracts](scripts/contracts) contains a separate browser check for
  the keyboard contracts. The package build does not run it.

## Check a package before release

The [Mix project](mix.exs) lists the files in the Hex archive. Run
`mix hex.build` to produce a local tar file. To check the contents in
a separate Phoenix app, run the following commands from the repository root.

```sh
(
  set -e
  check_dir=$(mktemp -d)
  export JIDOKA_UI_PATH="$check_dir/jidoka_ui"
  mix hex.build --unpack -o "$JIDOKA_UI_PATH"
  node --test test/foundations/assets.test.mjs
  cd examples/phoenix
  export MIX_ENV=prod MIX_BUILD_PATH="$check_dir/build"
  mix deps.get --check-locked
  mix compile --warnings-as-errors
)
```

[CI](.github/workflows/ci.yml) also renders the example without Easel.
Storybook tests the Flow Builder with Easel installed. A Git dependency
checks out the repository. Mix compiles the package from `lib/` and uses
the assets in `priv/`. The Hex archive excludes development apps, scripts,
tests and experiments.

## Use the examples

- The [examples index](examples/README.md) lists the commands for each example.
- [Northline](examples/northline/README.md) connects components across a
  complete LiveView workspace with sample data.
- [Phoenix](examples/phoenix/README.md) is a small LiveView host. It uses
  `Plug.Static` and browser modules.
- [Blocks](examples/blocks) supplies the same definitions and sample data
  to the documentation, tests and Storybook.
- [Lifecycle](examples/lifecycle/README.md) demonstrates authoring, release
  and runtime events. Run `mix run examples/lifecycle/run.exs`.
- [Static prototype](docs/guides/static-prototype.md) uses HTML and CSS
  without a Phoenix server.

## Submit a change

Describe the problem and the public behavior that changed. Include the checks
you ran and any checks that remain open. Add upgrade instructions to the
[changelog](CHANGELOG.md) if an existing host must change. Keep upstream
credits and license files with the code or assets that use them.
