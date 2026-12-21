# Phoenix LiveView example

Use this starter to try an app idea with Jidoka UI. It has one LiveView page,
one sample action, and automatic browser reload during development. It uses
plain CSS, browser JavaScript modules, and in-memory state.

## Run the starter

Use Elixir 1.20 with a compatible Erlang/OTP release. From the Jido workspace
root, run the following commands.

```sh
cd jidoka_ui/examples/phoenix
mix deps.get
mix phx.server
```

Open [the prototype](http://localhost:4014/). Click **Mark complete** to check
that the button changes the sample item's status. Use
`PORT=4016 mix phx.server` to run on a different port.

## Copy it for a new idea

Run these commands from the workspace root. Change `my-idea-ui` to a new
folder name.

```sh
spike_dir=spikes/my-idea-ui
mkdir "$spike_dir" &&
  rsync -a --exclude=_build --exclude=deps --exclude=erl_crash.dump \
    jidoka_ui/examples/phoenix/ "$spike_dir/" &&
  (cd "$spike_dir" && export JIDOKA_UI_PATH=../../jidoka_ui &&
    mix deps.get && mix phx.server)
```

The example uses the package two directories above it. In a copy, set
`JIDOKA_UI_PATH` to the package directory for each Mix command. To make
the change permanent, edit the dependency in [mix.exs](mix.exs).
Copies can keep the `UISpike` module names. Use a different port for each
running copy.

## Build the first screen

1. In [prototype_live.ex](lib/ui_spike/prototype_live.ex), edit `render/1` to
   show one task. Keep `UI.Theme.scope` around the screen.
2. Put sample data in `mount/3`. Give the main action a `phx-click` event and
   update its state in `handle_event/3`. Reload the page to reset the state.
3. Use the gallery in `jidoka_ui/storybook/` to find components and HEEx examples.
   Add a route in [router.ex](lib/ui_spike/router.ex) when the flow needs another
   page.
4. Put screen-specific CSS in [app.css](priv/static/app.css). To add a browser
   hook, register it with the Jidoka UI hooks in [app.js](priv/static/app.js).
   Keep both files under `priv/static/` so that Phoenix can serve them directly.

Restart the server after a dependency or endpoint configuration change. For a
design that only needs HTML and browser JavaScript, see
`jidoka_ui/docs/guides/static-prototype.md` in the workspace.
