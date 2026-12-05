defmodule JidokaUIStorybook.StoryRedirect do
  @moduledoc false

  def init(destination), do: destination

  def call(conn, destination) do
    path =
      if conn.query_string == "", do: destination, else: destination <> "?" <> conn.query_string

    Phoenix.Controller.redirect(conn, to: path)
  end
end

defmodule JidokaUIStorybook.Router do
  @moduledoc false
  use Phoenix.Router
  import PhoenixStorybook.Router

  alias JidokaUIStorybook.StoryRedirect

  get "/", StoryRedirect, "/storybook"
  get "/favicon.ico", StoryRedirect, "/storybook/assets/favicon/favicon-32x32.png"
  get "/storybook/button", StoryRedirect, "/storybook/components/actions/button"
  get "/storybook/badge", StoryRedirect, "/storybook/components/feedback/badge"

  get "/storybook/components/forms/inference_selector",
      StoryRedirect,
      "/storybook/blocks/application/inference_selector"

  get "/storybook/iframe/components/forms/inference_selector",
      StoryRedirect,
      "/storybook/iframe/blocks/application/inference_selector"

  for story <- ~w(activity appearance cases_workbench declarative_form declarative_table
                  evidence_content forms icons review_console settings_controls states work_queue) do
    get "/storybook/#{story}", StoryRedirect, "/storybook/templates/#{story}"
  end

  storybook_assets()
  live_storybook "/storybook", backend_module: JidokaUIStorybook.Catalog
end
