defmodule JidokaUIStorybook.Icons do
  @moduledoc false
  use Phoenix.Component
  use PhxIcons

  alias Jidoka.UI

  attr :search_open, :boolean, required: true

  def examples(assigns) do
    ~H"""
    <UI.Layout.panel title="PhxIcons" id="icon-examples">
      <UI.Data.facts>
        <:item label="Heroicons">
          <.icon name="heroicons:check" class="icon-preview" aria-hidden="true" /> Check
        </:item>
        <:item label="Lucide">
          <.icon name="lucide:search" class="icon-preview" aria-hidden="true" /> Search
        </:item>
        <:item label="Tabler">
          <.icon name="tabler:git-pull-request" class="icon-preview" aria-hidden="true" />
          Pull request
        </:item>
        <:item label="Phosphor">
          <.icon name="phosphor:bell" class="icon-preview" aria-hidden="true" /> Notifications
        </:item>
      </UI.Data.facts>
      <UI.Layout.toolbar>
        <UI.Navigation.link href="/storybook/templates/declarative_table" variant="secondary">
          <.icon name="tabler:git-pull-request" class="icon-preview" aria-hidden="true" /> View cases
        </UI.Navigation.link>
        <UI.Button.button phx-click="toggle_search" aria-expanded={to_string(@search_open)}>
          <.icon name="lucide:search" class="icon-preview" aria-hidden="true" /> Search cases
        </UI.Button.button>
      </UI.Layout.toolbar>
      <UI.Field.input :if={@search_open} id="icon-case-search" type="search" label="Case title" />
    </UI.Layout.panel>
    """
  end
end
