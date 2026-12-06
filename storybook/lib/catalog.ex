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
    themes: [
      standard: [name: "Standard"],
      ocean: [name: "Ocean"],
      forest: [name: "Forest"],
      amethyst: [name: "Amethyst"],
      ember: [name: "Ember"],
      rosewood: [name: "Rosewood"],
      plum: [name: "Plum"],
      "high-contrast": [name: "High contrast"],
      colorblind: [name: "Colorblind"]
    ],
    compilation_mode: :eager

  defoverridable leaves: 0

  @impl PhoenixStorybook.BackendBehaviour
  def leaves do
    Enum.sort_by(super(), &(&1.path != "/component_review"))
  end
end
