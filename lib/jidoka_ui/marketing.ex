defmodule Jidoka.UI.Marketing do
  @moduledoc "Composable sections for server-rendered marketing pages."
  use Phoenix.Component

  alias Jidoka.UI.{Button, Content, Data, Feedback, Field, Navigation}
  alias Jidoka.UI.Chelekom.Accordion

  @doc "Renders the brand, site links, and an optional action. Narrow layouts use a native disclosure."
  attr(:label, :string, default: "Site navigation")
  attr(:menu_label, :string, default: "Menu")
  attr(:variant, :string, values: ~w(standard centered split two-level), default: "standard")
  attr(:skip_to, :string, default: nil)
  attr(:skip_label, :string, default: "Skip to content")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:brand, required: true)
  slot(:actions)
  slot(:menu, doc: "Extra navigation. Receives `desktop` or `mobile` for unique IDs.")
  slot(:secondary, doc: "Optional second row of navigation.")

  slot :item do
    attr(:href, :string, required: true)
    attr(:label, :string, required: true)
    attr(:current, :boolean)
  end

  @spec site_header(map()) :: Phoenix.LiveView.Rendered.t()
  def site_header(assigns) do
    ~H"""
    <header class={["jidoka-site-header", @class]} data-variant={@variant} {@rest}>
      <a :if={@skip_to} href={@skip_to} class="jidoka-site-header__skip">{@skip_label}</a>
      <div class="jidoka-marketing-width jidoka-site-header__layout">
        <div class="jidoka-site-header__brand">{render_slot(@brand)}</div>
        <div :if={@item != [] || @menu != []} class="jidoka-site-header__wide">
          <.site_links :if={@item != []} items={@item} label={@label} />
          {render_slot(@menu, "desktop")}
        </div>
        <details :if={@item != [] || @menu != []} class="jidoka-site-header__menu">
          <summary>{@menu_label}</summary>
          <div class="jidoka-site-header__menu-panel">
            <.site_links :if={@item != []} items={@item} label={@label} />
            {render_slot(@menu, "mobile")}
          </div>
        </details>
        <div :if={@actions != []} class="jidoka-marketing-actions">{render_slot(@actions)}</div>
      </div>
      <div :if={@secondary != []} class="jidoka-site-header__secondary">
        <div class="jidoka-marketing-width">{render_slot(@secondary)}</div>
      </div>
    </header>
    """
  end

  attr(:items, :list, required: true)
  attr(:label, :string, required: true)

  defp site_links(assigns) do
    ~H"""
    <nav aria-label={@label}>
      <ul class="jidoka-site-links">
        <li :for={item <- @items}>
          <Navigation.link href={item.href} current={Map.get(item, :current, false)}>
            {item.label}
          </Navigation.link>
        </li>
      </ul>
    </nav>
    """
  end

  @doc "Renders site identity, groups of footer links, and optional legal content."
  attr(:variant, :string, values: ~w(default simple), default: "default")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:brand, required: true)
  slot(:legal)

  slot :group do
    attr(:label, :string, required: true)
  end

  @spec site_footer(map()) :: Phoenix.LiveView.Rendered.t()
  def site_footer(assigns) do
    ~H"""
    <footer class={["jidoka-site-footer", @class]} data-variant={@variant} {@rest}>
      <div class="jidoka-marketing-width">
        <div class="jidoka-site-footer__layout">
          <div class="jidoka-site-footer__brand">{render_slot(@brand)}</div>
          <div :for={group <- @group} class="jidoka-site-footer__group">
            <h2>{group.label}</h2>
            {if group[:inner_block], do: render_slot(group)}
          </div>
        </div>
        <div :if={@legal != []} class="jidoka-site-footer__legal">{render_slot(@legal)}</div>
      </div>
    </footer>
    """
  end

  @doc "Puts a short announcement above the main site content."
  attr(:variant, :string, values: ~w(info announcement launch cta), default: "info")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)
  slot(:action)

  @spec announcement(map()) :: Phoenix.LiveView.Rendered.t()
  def announcement(assigns) do
    ~H"""
    <aside class={["jidoka-announcement", @class]} data-variant={@variant} {@rest}>
      <div class="jidoka-marketing-width jidoka-announcement__body">
        <div>{render_slot(@inner_block)}</div>
        {render_slot(@action)}
      </div>
    </aside>
    """
  end

  @doc "Sets a section's width and surface. Provide a heading or an accessible name."
  attr(:title, :string, default: nil)
  attr(:description, :string, default: nil)
  attr(:tone, :string, values: ~w(plain muted), default: "plain")
  attr(:width, :string, values: ~w(default narrow), default: "default")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  @spec section(map()) :: Phoenix.LiveView.Rendered.t()
  def section(assigns) do
    ~H"""
    <section class={["jidoka-marketing-section", @class]} data-tone={@tone} {@rest}>
      <div class="jidoka-marketing-width" data-width={@width}>
        <.section_heading title={@title} description={@description} />
        {render_slot(@inner_block)}
      </div>
    </section>
    """
  end

  @doc "Sets readable widths, type, and spacing for rich text."
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  @spec prose(map()) :: Phoenix.LiveView.Rendered.t()
  def prose(assigns) do
    ~H"""
    <div class={["jidoka-marketing-prose", @class]} {@rest}>{render_slot(@inner_block)}</div>
    """
  end

  @doc "Introduces a page with one main heading and optional product media."
  attr(:title, :string, required: true)
  attr(:description, :string, default: nil)
  attr(:variant, :string, values: ~w(split centered cover), default: "split")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:actions)
  slot(:media)

  @spec hero(map()) :: Phoenix.LiveView.Rendered.t()
  def hero(assigns) do
    ~H"""
    <section class={["jidoka-hero", @class]} data-variant={@variant} {@rest}>
      <div class="jidoka-marketing-width jidoka-hero__layout" data-media={@media != []}>
        <div class="jidoka-hero__copy">
          <h1>{@title}</h1>
          <p :if={@description}>{@description}</p>
          <div :if={@actions != []} class="jidoka-marketing-actions">{render_slot(@actions)}</div>
        </div>
        <div :if={@media != []} class="jidoka-marketing-media">{render_slot(@media)}</div>
      </div>
    </section>
    """
  end

  @doc "Shows a public error or maintenance message with a next action and optional illustration."
  attr(:title, :string, required: true)
  attr(:description, :string, required: true)
  attr(:compact, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:actions, required: true)
  slot(:illustration)

  @spec recovery(map()) :: Phoenix.LiveView.Rendered.t()
  def recovery(assigns) do
    ~H"""
    <.hero
      title={@title}
      description={@description}
      class={["jidoka-recovery", @class]}
      data-compact={@compact}
      {@rest}
    >
      <:actions>{render_slot(@actions)}</:actions>
      <:media :if={@illustration != []}>{render_slot(@illustration)}</:media>
    </.hero>
    """
  end

  @doc "Places copy and media next to each other. Reading order stays the same on narrow screens."
  attr(:title, :string, required: true)
  attr(:description, :string, default: nil)
  attr(:media_position, :string, values: ~w(start end), default: "end")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block)
  slot(:media, required: true)

  @spec feature_split(map()) :: Phoenix.LiveView.Rendered.t()
  def feature_split(assigns) do
    ~H"""
    <section class={["jidoka-marketing-section", @class]} {@rest}>
      <div class="jidoka-marketing-width jidoka-feature-split" data-media-position={@media_position}>
        <div class="jidoka-feature-split__copy">
          <.section_heading title={@title} description={@description} />
          {render_slot(@inner_block)}
        </div>
        <div class="jidoka-marketing-media">{render_slot(@media)}</div>
      </div>
    </section>
    """
  end

  @doc "Frames a screenshot, video, or live preview, with an optional caption."
  attr(:caption, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  @spec media_frame(map()) :: Phoenix.LiveView.Rendered.t()
  def media_frame(assigns) do
    ~H"""
    <figure class={["jidoka-media-frame", @class]} {@rest}>
      <div class="jidoka-media-frame__body">{render_slot(@inner_block)}</div>
      <figcaption :if={@caption}>{@caption}</figcaption>
    </figure>
    """
  end

  @doc "Highlights one feature or resource with a static accent treatment."
  attr(:title, :string, required: true)
  attr(:description, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block)
  slot(:actions)

  @spec spotlight_card(map()) :: Phoenix.LiveView.Rendered.t()
  def spotlight_card(assigns) do
    ~H"""
    <article class={["jidoka-marketing-card", "jidoka-spotlight-card", @class]} {@rest}>
      <h3>{@title}</h3>
      <p :if={@description}>{@description}</p>
      {render_slot(@inner_block)}
      <div :if={@actions != []} class="jidoka-marketing-actions">{render_slot(@actions)}</div>
    </article>
    """
  end

  @doc "Lists features with optional symbols, body copy, and links."
  attr(:title, :string, required: true)
  attr(:description, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :item, required: true do
    attr(:title, :string, required: true)
    attr(:description, :string)
    attr(:icon, :string, doc: "Short decorative symbol. The title names the feature.")
  end

  @spec feature_grid(map()) :: Phoenix.LiveView.Rendered.t()
  def feature_grid(assigns) do
    ~H"""
    <.section title={@title} description={@description} class={@class} {@rest}>
      <ul class="jidoka-marketing-grid jidoka-feature-grid">
        <li :for={item <- @item} class="jidoka-marketing-card">
          <span :if={item[:icon]} class="jidoka-feature-grid__icon" aria-hidden="true">{item.icon}</span>
          <h3>{item.title}</h3>
          <p :if={item[:description]}>{item.description}</p>
          {if item[:inner_block], do: render_slot(item)}
        </li>
      </ul>
    </.section>
    """
  end

  @doc "Shows named partners or integrations. A logo image is optional."
  attr(:title, :string, required: true)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :logo, required: true do
    attr(:name, :string, required: true)
    attr(:src, :string)
    attr(:href, :string)
  end

  @spec logo_cloud(map()) :: Phoenix.LiveView.Rendered.t()
  def logo_cloud(assigns) do
    ~H"""
    <.section title={@title} class={["jidoka-logo-cloud", @class]} {@rest}>
      <ul>
        <li :for={logo <- @logo}>
          <Navigation.link :if={logo[:href]} href={logo.href}>
            <img :if={logo[:src]} src={logo.src} alt={logo.name} loading="lazy" />
            <span :if={!logo[:src]}>{logo.name}</span>
          </Navigation.link>
          <img :if={!logo[:href] && logo[:src]} src={logo.src} alt={logo.name} loading="lazy" />
          <span :if={!logo[:href] && !logo[:src]}>{logo.name}</span>
        </li>
      </ul>
    </.section>
    """
  end

  @doc "Uses a description list to pair each measure with its value."
  attr(:title, :string, required: true)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :metric, required: true do
    attr(:label, :string, required: true)
    attr(:value, :string, required: true)
  end

  @spec stats(map()) :: Phoenix.LiveView.Rendered.t()
  def stats(assigns) do
    ~H"""
    <.section title={@title} tone="muted" class={["jidoka-marketing-stats", @class]} {@rest}>
      <dl class="jidoka-marketing-grid">
        <div :for={metric <- @metric}>
          <dt>{metric.label}</dt>
          <dd>{metric.value}</dd>
        </div>
      </dl>
    </.section>
    """
  end

  @doc "Shows a quote and its attribution."
  attr(:name, :string, required: true)
  attr(:role, :string, default: nil)
  attr(:image, :string, default: nil)
  attr(:source, :string, default: nil, doc: "Optional URL for the quote.")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  @spec testimonial(map()) :: Phoenix.LiveView.Rendered.t()
  def testimonial(assigns) do
    ~H"""
    <figure class={["jidoka-marketing-card", "jidoka-testimonial", @class]} {@rest}>
      <blockquote cite={@source}>{render_slot(@inner_block)}</blockquote>
      <figcaption>
        <img :if={@image} src={@image} alt="" width="42" height="42" loading="lazy" />
        <div>
          <Navigation.link :if={@source} href={@source}>{@name}</Navigation.link>
          <strong :if={!@source}>{@name}</strong>
          <span :if={@role}>{@role}</span>
        </div>
      </figcaption>
    </figure>
    """
  end

  @doc "Lists people with a role, an image or initials, and optional details."
  attr(:title, :string, required: true)
  attr(:description, :string, default: nil)
  attr(:variant, :string, values: ~w(grid list), default: "grid")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:actions)

  slot :person, required: true do
    attr(:name, :string, required: true)
    attr(:role, :string, required: true)
    attr(:initials, :string, required: true)
    attr(:image, :string)
  end

  @spec people(map()) :: Phoenix.LiveView.Rendered.t()
  def people(assigns) do
    ~H"""
    <.section title={@title} description={@description} class={@class} {@rest}>
      <ul
        role="list"
        aria-label={@title}
        class={["jidoka-marketing-people", @variant == "grid" && "jidoka-marketing-grid"]}
        data-variant={@variant}
      >
        <li :for={person <- @person} class="jidoka-marketing-card">
          <div class="jidoka-marketing-person">
            <img :if={person[:image]} src={person.image} alt="" width="48" height="48" loading="lazy" />
            <Data.avatar :if={!person[:image]} initials={person.initials} />
            <div>
              <h3>{person.name}</h3><p>{person.role}</p>
            </div>
          </div>
          {if person[:inner_block], do: render_slot(person)}
        </li>
      </ul>
      <div :if={@actions != []} class="jidoka-marketing-actions">{render_slot(@actions)}</div>
    </.section>
    """
  end

  @doc "Shows scheduled sessions in the order supplied. Each time includes its zone."
  attr(:id, :string, required: true)
  attr(:title, :string, required: true)
  attr(:description, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :session, required: true do
    attr(:title, :string, required: true)
    attr(:starts_at, DateTime, required: true)
    attr(:track, :string)
    attr(:speaker, :string)
  end

  @spec event_schedule(map()) :: Phoenix.LiveView.Rendered.t()
  def event_schedule(assigns) do
    ~H"""
    <.section id={@id} title={@title} description={@description} class={@class} {@rest}>
      <ol role="list" aria-label={@title} class="jidoka-marketing-schedule">
        <li :for={{session, index} <- Enum.with_index(@session)} class="jidoka-marketing-card">
          <Content.local_time id={"#{@id}-time-#{index}"} value={session.starts_at} show_zone />
          <div>
            <h3>{session.title}</h3>
            <p :if={session[:track] || session[:speaker]}>
              {Enum.reject([session[:track], session[:speaker]], &is_nil/1) |> Enum.join(" · ")}
            </p>
            {if session[:inner_block], do: render_slot(session)}
          </div>
        </li>
      </ol>
    </.section>
    """
  end

  @doc "Lays out pricing plans. Use the slot content for plan details and actions."
  attr(:title, :string, required: true)
  attr(:description, :string, default: nil)
  attr(:layout, :string, values: ~w(grid horizontal), default: "grid")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:controls)

  slot :plan, required: true do
    attr(:name, :string, required: true)
    attr(:price, :string, required: true)
    attr(:interval, :string)
    attr(:highlight, :boolean)
  end

  @spec pricing(map()) :: Phoenix.LiveView.Rendered.t()
  def pricing(assigns) do
    ~H"""
    <.section title={@title} description={@description} class={@class} {@rest}>
      <div :if={@controls != []} class="jidoka-marketing-actions">{render_slot(@controls)}</div>
      <div class="jidoka-marketing-grid jidoka-pricing" data-layout={@layout}>
        <article :for={plan <- @plan} class="jidoka-marketing-card" data-highlight={plan[:highlight]}>
          <h3>{plan.name}</h3>
          <p class="jidoka-pricing__price">
            {plan.price}<span :if={plan[:interval]}>{plan.interval}</span>
          </p>
          <div :if={plan[:inner_block]} class="jidoka-pricing__details">{render_slot(plan)}</div>
        </article>
      </div>
    </.section>
    """
  end

  @doc "Compares options in an accessible table. Pass one cell per column in each row."
  attr(:caption, :string, required: true)
  attr(:row_heading, :string, default: "Feature")
  attr(:columns, :list, required: true)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :row, required: true do
    attr(:label, :string, required: true)
    attr(:values, :list, required: true)
  end

  @spec comparison(map()) :: Phoenix.LiveView.Rendered.t()
  def comparison(assigns) do
    ~H"""
    <div class={["jidoka-comparison", @class]} {@rest}>
      <table>
        <caption>{@caption}</caption>
        <thead>
          <tr>
            <th scope="col">{@row_heading}</th>
            <th :for={column <- @columns} scope="col">{column}</th>
          </tr>
        </thead>
        <tbody>
          <tr :for={row <- @row}>
            <th scope="row">{row.label}</th>
            <td :for={value <- row.values}>{value}</td>
          </tr>
        </tbody>
      </table>
    </div>
    """
  end

  @doc "Renders answers as native disclosures, an accordion, or a grid. Supply a unique `accordion_id` for accordion mode."
  attr(:title, :string, required: true)
  attr(:description, :string, default: nil)
  attr(:variant, :string, values: ~w(disclosure accordion columns), default: "disclosure")
  attr(:accordion_id, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :question, required: true do
    attr(:title, :string, required: true)
    attr(:open, :boolean)
  end

  @spec faq(map()) :: Phoenix.LiveView.Rendered.t()
  def faq(assigns) do
    ~H"""
    <.section
      title={@title}
      description={@description}
      width={if(@variant == "columns", do: "default", else: "narrow")}
      class={@class}
      {@rest}
    >
      <div :if={@variant == "disclosure"} class="jidoka-marketing-faq">
        <Navigation.disclosure
          :for={question <- @question}
          variant="section"
          open={Map.get(question, :open, false)}
        >
          <:summary>{question.title}</:summary>
          {if question[:inner_block], do: render_slot(question)}
        </Navigation.disclosure>
      </div>
      <Accordion.accordion
        :if={@variant == "accordion"}
        id={@accordion_id || raise(ArgumentError, "accordion FAQ requires an accordion_id")}
        class="jidoka-marketing-faq"
        item_class="jidoka-marketing-card"
        trigger_class="jidoka-button jidoka-button--ghost"
      >
        <:item
          :for={question <- @question}
          title={question.title}
          open={Map.get(question, :open, false)}
        >
          {if question[:inner_block], do: render_slot(question)}
        </:item>
      </Accordion.accordion>
      <div :if={@variant == "columns"} class="jidoka-marketing-grid">
        <article :for={question <- @question} class="jidoka-marketing-card">
          <h3>{question.title}</h3>
          {if question[:inner_block], do: render_slot(question)}
        </article>
      </div>
    </.section>
    """
  end

  @doc "Highlights a single next step. Pass links, buttons, or a short form."
  attr(:title, :string, required: true)
  attr(:description, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:actions, required: true)

  @spec call_to_action(map()) :: Phoenix.LiveView.Rendered.t()
  def call_to_action(assigns) do
    ~H"""
    <section class={["jidoka-marketing-section", @class]} {@rest}>
      <div class="jidoka-marketing-width">
        <div class="jidoka-marketing-cta">
          <.section_heading title={@title} description={@description} />
          <div class="jidoka-marketing-actions">{render_slot(@actions)}</div>
        </div>
      </div>
    </section>
    """
  end

  @doc "Links to articles, guides, or release notes. The host supplies URLs and editorial content."
  attr(:title, :string, required: true)
  attr(:description, :string, default: nil)
  attr(:layout, :string, values: ~w(grid list horizontal), default: "grid")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :article, required: true do
    attr(:title, :string, required: true)
    attr(:href, :string, required: true)
    attr(:description, :string)
    attr(:published_on, Date)
    attr(:author, :string)
    attr(:image, :string)
    attr(:image_alt, :string)
  end

  @spec article_grid(map()) :: Phoenix.LiveView.Rendered.t()
  def article_grid(assigns) do
    ~H"""
    <.section title={@title} description={@description} class={@class} {@rest}>
      <div class="jidoka-marketing-grid jidoka-articles" data-layout={@layout}>
        <article :for={article <- @article} class="jidoka-marketing-card jidoka-article-card">
          <img
            :if={article[:image]}
            src={article.image}
            alt={article[:image_alt] || ""}
            loading="lazy"
          />
          <div>
            <h3><Navigation.link href={article.href}>{article.title}</Navigation.link></h3>
            <.article_identity author={article[:author]} published_on={article[:published_on]} />
            <p :if={article[:description]}>{article.description}</p>
          </div>
        </article>
      </div>
    </.section>
    """
  end

  @doc "Introduces an article with a title, summary, author, and publication date."
  attr(:title, :string, required: true)
  attr(:description, :string, default: nil)
  attr(:author, :string, default: nil)
  attr(:published_on, Date, default: nil)
  attr(:date_label, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:navigation)

  @spec article_header(map()) :: Phoenix.LiveView.Rendered.t()
  def article_header(assigns) do
    ~H"""
    <header class={["jidoka-article-header", @class]} {@rest}>
      <div :if={@navigation != []} class="jidoka-article-header__nav">
        {render_slot(@navigation)}
      </div>
      <h1>{@title}</h1>
      <p :if={@description} class="jidoka-article-header__summary">{@description}</p>
      <.article_identity author={@author} published_on={@published_on} date_label={@date_label} />
    </header>
    """
  end

  attr(:author, :string, default: nil)
  attr(:published_on, Date, default: nil)
  attr(:date_label, :string, default: nil)

  defp article_identity(assigns) do
    ~H"""
    <div :if={@author || @published_on} class="jidoka-article-meta">
      <span :if={@author}>{@author}</span>
      <time :if={@published_on} datetime={Date.to_iso8601(@published_on)}>
        {@date_label || Date.to_iso8601(@published_on)}
      </time>
    </div>
    """
  end

  @doc "Links to the previous article, the next article, or both."
  attr(:label, :string, default: "Related articles")
  attr(:previous_label, :string, default: "Previous article")
  attr(:next_label, :string, default: "Next article")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :previous do
    attr(:title, :string, required: true)
    attr(:href, :string, required: true)
  end

  slot :next do
    attr(:title, :string, required: true)
    attr(:href, :string, required: true)
  end

  @spec article_navigation(map()) :: Phoenix.LiveView.Rendered.t()
  def article_navigation(assigns) do
    ~H"""
    <nav
      :if={@previous != [] || @next != []}
      class={["jidoka-article-navigation", @class]}
      aria-label={@label}
      {@rest}
    >
      <Navigation.link :for={article <- @previous} href={article.href} rel="prev">
        <span>{@previous_label}</span>
        <strong>{article.title}</strong>
      </Navigation.link>
      <Navigation.link :for={article <- @next} href={article.href} rel="next">
        <span>{@next_label}</span>
        <strong>{article.title}</strong>
      </Navigation.link>
    </nav>
    """
  end

  @doc "Displays release entries in the supplied order. Entry content can include lists and links."
  attr(:title, :string, required: true)
  attr(:description, :string, default: nil)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :release, required: true do
    attr(:title, :string, required: true)
    attr(:id, :string)
    attr(:version, :string)
    attr(:published_on, Date)
    attr(:date_label, :string)
  end

  @spec release_notes(map()) :: Phoenix.LiveView.Rendered.t()
  def release_notes(assigns) do
    ~H"""
    <.section title={@title} description={@description} width="narrow" class={@class} {@rest}>
      <ol class="jidoka-release-notes" role="list">
        <li :for={release <- @release} id={release[:id]}>
          <div :if={release[:version] || release[:published_on]} class="jidoka-article-meta">
            <span :if={release[:version]}>{release.version}</span>
            <time :if={release[:published_on]} datetime={Date.to_iso8601(release.published_on)}>
              {release[:date_label] || Date.to_iso8601(release.published_on)}
            </time>
          </div>
          <h3>{release.title}</h3>
          <.prose :if={release[:inner_block]}>{render_slot(release)}</.prose>
        </li>
      </ol>
    </.section>
    """
  end

  @doc "Renders an email signup. The host supplies a POST action or a LiveView submit event."
  attr(:id, :string, required: true)
  attr(:title, :string, required: true)
  attr(:description, :string, default: nil)
  attr(:form, Phoenix.HTML.Form, required: true)
  attr(:email_field, :atom, default: :email)
  attr(:email_label, :string, default: "Email address")
  attr(:submit_label, :string, default: "Subscribe")
  attr(:action, :string, default: nil)

  attr(:on_submit, :string,
    default: nil,
    doc: "Submits the embedded form with the configured email field."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:after_form)

  @spec signup(map()) :: Phoenix.LiveView.Rendered.t()
  def signup(%{action: nil, on_submit: nil}) do
    raise ArgumentError, "signup requires a POST action or a LiveView submit event"
  end

  def signup(assigns) do
    ~H"""
    <.call_to_action title={@title} description={@description} class={@class} {@rest}>
      <:actions>
        <.signup_form
          id={@id}
          for={@form}
          email_field={@email_field}
          email_label={@email_label}
          submit_label={@submit_label}
          action={@action}
          on_submit={@on_submit}
        >
          <:after_form :if={@after_form != []}>{render_slot(@after_form)}</:after_form>
        </.signup_form>
      </:actions>
    </.call_to_action>
    """
  end

  @doc "Puts the signup form in a host section, such as a hero or a footer."
  attr(:id, :string, required: true)
  attr(:for, Phoenix.HTML.Form, required: true)
  attr(:email_field, :atom, default: :email)
  attr(:email_label, :string, default: "Email address")
  attr(:submit_label, :string, default: "Subscribe")
  attr(:action, :string, default: nil)

  attr(:on_submit, :string,
    default: nil,
    doc: "Submits the configured email field under the supplied form name."
  )

  attr(:disabled, :boolean, default: false)
  attr(:busy, :boolean, default: false)
  attr(:class, :any, default: nil)
  attr(:rest, :global, include: ~w(novalidate))
  slot(:after_form)

  @spec signup_form(map()) :: Phoenix.LiveView.Rendered.t()
  def signup_form(%{action: nil, on_submit: nil}) do
    raise ArgumentError, "signup_form requires a POST action or a LiveView submit event"
  end

  def signup_form(assigns) do
    ~H"""
    <.form
      for={@for}
      id={@id}
      action={@action || "#"}
      method="post"
      phx-submit={@on_submit}
      class={["jidoka-marketing-signup", @class]}
      aria-busy={@busy && "true"}
      {@rest}
    >
      <Field.input
        field={@for[@email_field]}
        type="email"
        label={@email_label}
        autocomplete="email"
        disabled={@disabled || @busy}
        required
      />
      <Button.button type="submit" disabled={@disabled || @busy}>{@submit_label}</Button.button>
      <div :if={@after_form != []} class="jidoka-marketing-signup__footer">
        {render_slot(@after_form)}
      </div>
    </.form>
    """
  end

  @doc """
  Collects a name, email address, and message. Supply a POST action or LiveView
  submit event and a Phoenix form with the fields `name`, `email`, and `message`.
  The host validates and delivers the message. Set `success_message` after the
  host accepts it. Return field errors on the form.
  """
  attr(:id, :string, required: true)
  attr(:title, :string, default: "Contact us")
  attr(:description, :string, default: nil)
  attr(:form, Phoenix.HTML.Form, required: true)
  attr(:action, :string, default: nil)

  attr(:on_submit, :string,
    default: nil,
    doc: "Submits the contact fields under the supplied form name."
  )

  attr(:target, :any, default: nil)
  attr(:success_message, :string, default: nil)
  attr(:error_message, :string, default: nil)
  attr(:submit_label, :string, default: "Send message")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec contact_panel(map()) :: Phoenix.LiveView.Rendered.t()
  def contact_panel(%{action: nil, on_submit: nil}) do
    raise ArgumentError, "contact_panel requires a POST action or a LiveView submit event"
  end

  def contact_panel(assigns) do
    ~H"""
    <.section title={@title} description={@description} width="narrow" class={@class} {@rest}>
      <Feedback.alert :if={@success_message} id={@id <> "-result"} tone="success" urgency="polite">
        {@success_message}
      </Feedback.alert>
      <.form
        :if={!@success_message}
        for={@form}
        id={@id}
        action={@action || "#"}
        method="post"
        phx-submit={@on_submit}
        phx-target={@target}
        class="jidoka-marketing-card jidoka-contact-form"
      >
        <Feedback.alert :if={@error_message} id={@id <> "-error"} tone="danger" urgency="polite">
          {@error_message}
        </Feedback.alert>
        <Field.input
          id={@id <> "-name"}
          field={@form[:name]}
          label="Name"
          autocomplete="name"
          required
        />
        <Field.input
          id={@id <> "-email"}
          field={@form[:email]}
          type="email"
          label="Email address"
          autocomplete="email"
          required
        />
        <Field.input
          id={@id <> "-message"}
          field={@form[:message]}
          type="textarea"
          label="Message"
          rows="5"
          required
        />
        <div>
          <Button.button type="submit" phx-disable-with="Sending…">{@submit_label}</Button.button>
        </div>
      </.form>
    </.section>
    """
  end

  attr(:title, :string, default: nil)
  attr(:description, :string, default: nil)

  defp section_heading(assigns) do
    ~H"""
    <div :if={@title || @description} class="jidoka-marketing-heading">
      <h2 :if={@title}>{@title}</h2>
      <p :if={@description}>{@description}</p>
    </div>
    """
  end
end
