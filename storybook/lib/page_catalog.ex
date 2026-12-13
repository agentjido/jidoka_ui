defmodule JidokaUIStorybook.PageCatalog do
  @moduledoc false
  use Phoenix.Component

  alias Jidoka.UI
  alias PhoenixStorybook.NavigationHelpers

  attr :id, :string, required: true
  attr :theme, :any, required: true
  attr :groups, :list, required: true
  slot :support
  slot :navigation

  def page_catalog(assigns) do
    ~H"""
    <div
      id={@id}
      class={["jidoka-ui", "jidoka-component-review", "jidoka-page-catalog"]}
      data-jidoka-palette={@theme}
      phx-hook="ComponentReview"
    >
      <nav class="jidoka-component-review__jump" aria-label="Page groups">
        {render_slot(@navigation)}
        <a :for={{group_id, name, _pages} <- @groups} href={"##{group_id}"}>{name}</a>
      </nav>

      <section
        :for={{group_id, name, pages} <- @groups}
        class="jidoka-component-review__family"
        aria-labelledby={group_id}
      >
        <h2 id={group_id}>{name}</h2>
        <div class="jidoka-component-review__grid">
          <article :for={{title, description, path, parts} <- pages} class="jidoka-page-catalog__card">
            <div class="jidoka-page-catalog__preview">
              <iframe
                title={"#{title} preview"}
                tabindex="-1"
                aria-hidden="true"
                data-preview-src={story_link("/storybook/iframe", path, @theme)}
                inert
              ></iframe>
            </div>
            <div class="jidoka-page-catalog__details">
              <h3><.link patch={story_link("/storybook", path, @theme)}>{title}</.link></h3>
              <p>{description}</p>
              <ul class="jidoka-page-catalog__parts" aria-label={"Parts used in #{title}"}>
                <li :for={{label, part_path} <- parts}>
                  <UI.Navigation.link patch={story_link("/storybook", part_path, @theme)}>
                    {label}
                  </UI.Navigation.link>
                </li>
              </ul>
            </div>
          </article>
        </div>
      </section>

      <section :if={@support != []} class="jidoka-component-review__family">
        <h2>Supporting examples</h2>
        {render_slot(@support)}
      </section>
    </div>
    """
  end

  def story_link(root, path, theme),
    do: NavigationHelpers.path_to_story(root, path, theme: theme)
end
