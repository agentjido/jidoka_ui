# Jidoka UI usage rules

Rules for agents and developers that use `:jidoka_ui` in a Phoenix host.
See the [README](README.md) for installation and the
[programmable UI guide](docs/guides/programmable-ui.md) for authoring.

## Install the assets

- Import `priv/static/jidoka_ui.css` from the host stylesheet, or serve it
  and the adjacent `jidoka_ui/` directory with `Plug.Static`.
- Register the hooks from `priv/static/jidoka_ui/hooks.js` in the host
  LiveSocket. Interactive controls do not work without them.
- Keep the Elixir code, CSS and JavaScript at the same revision.

## Render components

- Alias `Jidoka.UI` as `UI` and call component families in HEEx, such as
  `UI.Button.button` and `UI.Badge.badge`.
- Wrap the area that uses the components in `UI.Theme.scope`. Set the color
  mode, palette and density there. Do not set colors on single components.
- Use the theme tokens for color. Do not add raw color values to the package
  CSS outside the token and palette blocks. `mix jidoka_ui.lint_colors` counts them.
- The host LiveView owns state such as sort order, selection and list order.
  Pass it to the component and handle its events in the host.
- Keep a component ID stable during normal edits. Change the ID only when a
  server reset must replace a hook with new settings.

## Build a programmable UI

- Create a definition with `Jidoka.UI.define/2`. It returns `{:ok, definition}`
  or `{:error, exception}`. Use `define!/2` only when an error is a bug.
- Validate every definition and surface against a trusted
  `Jidoka.UI.SurfaceCatalog`. Do not render components or actions that the
  catalog does not approve.
- Project a definition with runtime data with `Jidoka.UI.project/3`. Use
  `Jidoka.UI.bind/1` for a value that comes from runtime data.
- Make a region with `Jidoka.UI.instantiate/2` only after the owning Agent
  commits its state. A `Jidoka.UI.Surface` composes regions. Renderers
  receive only a complete surface.
- Send a user interaction to its owning Agent with `Jidoka.UI.route/3`.

## Use optional features

- Flow Builder needs the optional `:easel` dependency. Other blocks work
  without it.
