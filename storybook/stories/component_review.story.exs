defmodule JidokaUIStorybook.ComponentReviewStory do
  use PhoenixStorybook.Story, :page

  alias Jidoka.UI
  alias Jidoka.UIWeb.Components.Icon
  alias JidokaUIStorybook.Catalog
  alias PhoenixStorybook.{Entries, FolderEntry}
  alias PhoenixStorybook.NavigationHelpers

  def doc, do: "Review visual foundations and one live preview of each component."

  @types ~w(Page Overlay Section Body Control Label Meta)
  @surfaces ["Canvas", "Work plane", "Well", "Floating"]
  @object_colors ~w(Agent Artifact Thread Evidence)
  @spacing ~w(0.25 0.5 0.75 1 1.5)

  def render(assigns) do
    %{entries: families} = Catalog.find_entry_by_path("/components")

    sections =
      for %FolderEntry{name: name, path: path} = family <- families do
        {"review-#{Path.basename(path)}", name, Entries.leaves([family])}
      end

    assigns =
      assign(assigns,
        sections: sections,
        types: @types,
        surfaces: @surfaces,
        object_colors: @object_colors,
        spacing: @spacing
      )

    ~H"""
    <div
      id="component-review"
      class={["jidoka-ui", "jidoka-component-review"]}
      data-jidoka-palette={@theme}
      phx-hook="ComponentReview"
    >
      <div class="jidoka-review-settings">
        <label for="review-density">Preview density</label>
        <select id="review-density" class="jidoka-input" data-preview-density>
          <option value="default">Default</option>
          <option value="compact">Compact</option>
        </select>
        <label for="review-typography">Preview typography</label>
        <select id="review-typography" class="jidoka-input" data-preview-typography>
          <option value="default">Default</option>
          <option value="compact">Compact</option>
        </select>
        <p>Use the Storybook toolbar to change color mode and palette.</p>
      </div>
      <nav class="jidoka-component-review__jump" aria-label="Design System sections">
        <.link
          id="export-registry"
          patch={NavigationHelpers.path_to_story("/storybook", "/component_library", theme: @theme)}
        >Component library</.link>
        <a href="#review-foundations">Foundations</a>
        <.link
          :for={
            {label, path} <- [
              {"Themes", "/foundations/theme_matrix"},
              {"Edit a theme", "/blocks/application/appearance_editor"},
              {"Appearance", "/templates/appearance"}
            ]
          }
          patch={NavigationHelpers.path_to_story("/storybook", path, theme: @theme)}
        >{label}</.link>
        <details>
          <summary>All foundations</summary>
          <ul>
            <li
              :for={entry <- Catalog.leaves()}
              :if={String.starts_with?(entry.path, "/foundations/")}
            >
              <.link patch={NavigationHelpers.path_to_story("/storybook", entry.path, theme: @theme)}>{entry.name}</.link>
            </li>
          </ul>
        </details>
        <a :for={{id, name, _stories} <- @sections} href={"##{id}"}>{name}</a>
      </nav>

      <section class="jidoka-component-review__family" aria-labelledby="review-foundations">
        <h2 id="review-foundations">Foundations</h2>
        <div class="jidoka-component-review__grid jidoka-review-foundations">
          <UI.Layout.panel title="Typography">
            <ul class="jidoka-review-list">
              <li
                :for={name <- @types}
                style={"font-size: var(--jidoka-type-#{String.downcase(name)})"}
              >
                {if name == "Body", do: "Body · The team reviewed 12 changes.", else: name}
              </li>
              <li><code>git status</code></li>
            </ul>
          </UI.Layout.panel>
          <UI.Layout.panel title="Spacing">
            <dl class="jidoka-review-spacing">
              <div :for={step <- @spacing}>
                <dt>{step} rem</dt>
                <dd style={"--review-space: #{step}rem"}></dd>
              </div>
            </dl>
          </UI.Layout.panel>
          <UI.Layout.panel title="Surfaces">
            <ul class="jidoka-review-swatches">
              <li
                :for={name <- @surfaces}
                style={"--review-swatch: var(--jidoka-#{String.downcase(name) |> String.replace(" ", "-")})"}
              >
                {name}
              </li>
            </ul>
          </UI.Layout.panel>
          <UI.Layout.panel title="Object and status colors">
            <ul class="jidoka-review-list">
              <li :for={name <- @object_colors}>
                <span
                  class="jidoka-review-object"
                  style={"--review-object: var(--jidoka-object-#{String.downcase(name)})"}
                  aria-hidden="true"
                ></span>
                {name}
              </li>
              <li><UI.Feedback.status_indicator state="ready" label="Ready" /></li>
              <li><UI.Feedback.status_indicator state="warning" label="Needs review" /></li>
              <li><UI.Feedback.status_indicator state="failed" label="Failed" /></li>
            </ul>
          </UI.Layout.panel>
          <UI.Layout.panel title="Icons and keyboard focus">
            <ul class="jidoka-review-list">
              <li><Icon.icon name="hero-magnifying-glass" class="icon-preview" /> Search</li>
              <li><Icon.icon name="hero-arrow-path" class="icon-preview" /> Refresh</li>
              <li><Icon.icon name="hero-document-text" class="icon-preview" /> Document</li>
            </ul>
            <UI.Layout.toolbar class="jidoka-review-focus">
              <UI.Button.button>Focus this button</UI.Button.button>
              <a href="#review-in-context">View layout</a>
            </UI.Layout.toolbar>
          </UI.Layout.panel>
        </div>
        <div id="review-in-context" class="jidoka-review-context">
          <UI.Layout.split rail_label="Evidence">
            <UI.Layout.panel title="Review release">
              <p>One check needs a decision before the release can continue.</p>
              <UI.Button.button>Review check</UI.Button.button>
            </UI.Layout.panel>
            <:rail>
              <UI.Review.evidence_panel title="Evidence">
                <UI.Feedback.status_indicator state="warning" label="One check needs review" />
              </UI.Review.evidence_panel>
            </:rail>
          </UI.Layout.split>
        </div>
      </section>

      <section
        :for={{id, name, stories} <- @sections}
        class="jidoka-component-review__family"
        aria-labelledby={id}
      >
        <h2 id={id}>{name}</h2>
        <div class="jidoka-component-review__grid">
          <article :for={story <- stories} class="jidoka-component-review__card">
            <h3>
              <.link patch={NavigationHelpers.path_to_story("/storybook", story.path, theme: @theme)}>
                {story.name}
              </.link>
            </h3>
            <iframe
              title={"#{name} · #{story.name} preview"}
              data-preview-src={preview_path(story.path, @theme)}
            ></iframe>
          </article>
        </div>
      </section>
    </div>
    """
  end

  defp preview_path(path, theme) do
    {:ok, story} = Catalog.load_story(String.trim_leading(path, "/"))

    variation_id =
      if story.storybook_type() in [:component, :live_component] do
        case Function.capture(story, :variations, 0).() do
          [%{id: id} | _] -> id
          [] -> nil
        end
      end

    NavigationHelpers.path_to_story("/storybook/iframe", path,
      component_review: "preview",
      theme: theme,
      variation_id: variation_id
    )
  end
end
