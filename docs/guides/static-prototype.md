---
title: Prototype an app idea with Jidoka UI
status: current
last-reviewed: 2026-12-21
---

# Prototype an app idea with Jidoka UI

Open the [static example](../../examples/static/index.html) directly in a
browser. The page uses the stylesheet in the checkout and local JavaScript.
Select **Queue sample run** to change the sample status to **Queued**.

## Start a spike

Run these commands from the Jido workspace root. Use a new folder name for each
idea. This example starts a Hancho run queue with a button that changes the
sample run status.

```sh
spike_dir=spikes/hancho-ui
ui_static=jidoka_ui/priv/static
mkdir "$spike_dir" &&
  mkdir "$spike_dir/ui" &&
  cp -R "$ui_static/jidoka_ui.css" "$ui_static/jidoka_ui" "$spike_dir/ui/" &&
  sed 's|../../priv/static/jidoka_ui.css|ui/jidoka_ui.css|' \
    jidoka_ui/examples/static/index.html > "$spike_dir/index.html"
```

Open the new `index.html` in your browser. Keep the `ui/jidoka_ui/` folder
next to `ui/jidoka_ui.css`. The main stylesheet
uses relative imports to load the files in that folder. To share the spike,
send the whole folder.

## Change the screen

1. Replace the sample content with the information a user needs for one task.
2. Add an HTML control for the main action. Use JavaScript to change the sample
   data and update what the user sees.
3. Keep the `jidoka-ui` wrapper. Change `data-jidoka-theme` to `light`, `dark`,
   or `system` to check the screen in different modes.
4. For more layout ideas, use the [Storybook templates](../../README.md#view-the-gallery).
   Inspect the rendered HTML for a panel, table, or badge. Use its classes and
   data attributes in the spike. Use native HTML or local JavaScript when the
   story relies on LiveView events or hooks.

The spike uses the same stylesheet as the Phoenix components. The component
functions, HEEx templates, and LiveView hooks run in a Phoenix host.

## Choose when to use Phoenix

Use a Storybook story when you want to try a component on its own. Copy the
[Phoenix example](../../examples/phoenix/README.md) when you want to
try the Jidoka UI HEEx components and hooks in your own app, or test server
behavior such as running a job or streaming its progress through LiveView.

[Static starter HTML](../../examples/static/index.html) ·
[Jidoka UI stylesheet](../../priv/static/jidoka_ui.css)
