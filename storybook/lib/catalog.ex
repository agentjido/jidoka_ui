defmodule JidokaUIStorybook.Catalog do
  @moduledoc false
  use PhoenixStorybook,
    otp_app: :jidoka_ui_storybook,
    title: "Jidoka UI",
    content_path: Path.expand("../stories", __DIR__),
    sandbox_class: "jidoka-ui",
    color_mode: true,
    color_mode_sandbox_dark_class: "jidoka-storybook-dark",
    color_mode_sandbox_light_class: "jidoka-storybook-light",
    themes_strategies: [root_class: "jidoka-palette", data_attribute: "jidoka-palette"],
    theme_path: "/preview/storybook-theme.css",
    css_path: "/preview/preview.css",
    js_path: "/preview/hooks.js",
    js_script_type: "module",
    themes:
      Enum.map(Jidoka.UI.Theme.palettes(), fn name ->
        {String.to_atom(name), [name: name |> String.replace("-", " ") |> String.capitalize()]}
      end),
    compilation_mode: :eager

  defoverridable leaves: 0

  @impl PhoenixStorybook.BackendBehaviour
  def leaves do
    Enum.sort_by(super(), &(&1.path != "/block_library"))
  end
end
