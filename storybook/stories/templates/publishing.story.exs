defmodule JidokaUIStorybook.PublishingStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.{Button, Content, Discussion, Feedback, Field, Layout, Marketing, Navigation}
  alias Jidoka.UI.Chelekom.{Collapsible, ScrollArea, Separator}
  alias JidokaUIStorybook.Demo.ReleaseMedia

  def doc, do: "Publish original articles, a guide, release notes, and a host-owned discussion."
  def extra_sources, do: ["../../lib/demo/release_media.ex"]

  @views [
    {"Article", "article"},
    {"Featured article", "featured"},
    {"Article and side rail", "sidebar"},
    {"Technical guide", "guide"},
    {"Article index", "index"},
    {"Release notes", "notes"}
  ]
  @related [{"Cards", "grid"}, {"List", "list"}, {"Image and text", "horizontal"}]
  @comments [
    %{
      id: "sam",
      author: "Sam Lee",
      body: "Is the revision visible in the confirmation?",
      at: ~U[2026-11-27 16:00:00Z],
      replies: [
        %{
          id: "devon",
          author: "Devon Soto",
          body: "Yes. The dialog keeps the revision we opened, even if another one arrives.",
          at: ~U[2026-11-27 16:10:00Z]
        }
      ]
    },
    %{
      id: "taylor",
      author: "Taylor Park",
      body: "The source link helped me check the changed line.",
      at: ~U[2026-11-27 16:20:00Z]
    }
  ]
  @articles [
    %{
      title: "Review the exact revision",
      author: "Sam Lee",
      published: ~D[2026-11-27],
      category: "Review",
      image: "/preview/release-review-dialog.png",
      href: "/storybook/templates/release_journal#journal-main",
      description: "Keep the action and the evidence together."
    },
    %{
      title: "Trace evidence to a source",
      author: "Devon Soto",
      published: ~D[2026-11-25],
      category: "Operations",
      image: "/preview/release-review-before.png",
      href: "/storybook/templates/browse_and_inspect",
      description: "Find the test, event, and stored record for a run."
    },
    %{
      title: "Record an approval",
      author: "Taylor Park",
      published: ~D[2026-11-24],
      category: "Review",
      image: "/preview/release-review-after.png",
      href: "/storybook/templates/agent_run_review",
      description: "Check the scope and record the review result."
    }
  ]

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     assign(socket,
       view: "sidebar",
       related: "grid",
       category: "All",
       comments: @comments,
       votes: MapSet.new(),
       discussion: "open",
       parent: nil,
       draft: "",
       result: nil,
       sequence: 0
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("publishing-layout", %{"view" => view}, socket)
      when view in ~w(article featured sidebar guide index notes),
      do: {:noreply, assign(socket, :view, view)}

  def handle_event("publishing-related", %{"layout" => layout}, socket)
      when layout in ~w(grid list horizontal),
      do: {:noreply, assign(socket, :related, layout)}

  def handle_event("publishing-category", %{"category" => category}, socket)
      when category in ~w(All Review Operations),
      do: {:noreply, assign(socket, :category, category)}

  def handle_event("discussion-mode", %{"mode" => mode}, socket)
      when mode in ~w(open solid readonly moderation failure),
      do: {:noreply, assign(socket, discussion: mode, result: nil)}

  def handle_event("discussion-vote", %{"id" => id}, %{assigns: %{discussion: mode}} = socket)
      when mode != "readonly" do
    {:noreply,
     update(socket, :votes, fn votes ->
       if MapSet.member?(votes, id), do: MapSet.delete(votes, id), else: MapSet.put(votes, id)
     end)}
  end

  def handle_event(
        "discussion-parent",
        %{"id" => id, "author" => author},
        %{assigns: %{discussion: mode}} = socket
      )
      when mode != "readonly",
      do: {:noreply, assign(socket, :parent, {id, author})}

  def handle_event("discussion-cancel", _, socket), do: {:noreply, assign(socket, :parent, nil)}

  def handle_event("discussion-draft", %{"body" => text}, socket),
    do: {:noreply, assign(socket, :draft, text)}

  def handle_event(
        "discussion-reply",
        %{"body" => text},
        %{assigns: %{discussion: mode}} = socket
      )
      when mode != "readonly" do
    body = String.trim(text)

    socket =
      cond do
        body == "" ->
          assign(socket, draft: text, result: {"danger", "Enter a reply."})

        mode == "failure" ->
          assign(socket,
            draft: text,
            result: {"danger", "Could not post the reply. Your text is still here."}
          )

        mode == "moderation" ->
          assign(socket,
            draft: "",
            result: {"info", "Your reply is waiting for moderation."},
            parent: nil
          )

        true ->
          post_reply(socket, body)
      end

    {:noreply, socket}
  end

  def handle_event(_, _, socket), do: {:noreply, socket}

  defp post_reply(socket, body) do
    sequence = socket.assigns.sequence + 1
    reply = %{id: "reader-#{sequence}", author: "You", body: body}

    comments =
      case socket.assigns.parent do
        nil -> socket.assigns.comments ++ [reply]
        {id, _} -> add_reply(socket.assigns.comments, id, reply)
      end

    assign(socket,
      comments: comments,
      sequence: sequence,
      draft: "",
      result: {"success", "Reply posted."},
      parent: nil
    )
  end

  defp add_reply(comments, id, reply) do
    Enum.map(comments, fn
      %{id: ^id} = comment -> Map.update(comment, :replies, [reply], &(&1 ++ [reply]))
      comment -> Map.update(comment, :replies, [], &add_reply(&1, id, reply))
    end)
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    articles =
      if assigns.category == "All",
        do: @articles,
        else: Enum.filter(@articles, &(&1.category == assigns.category))

    assigns =
      assign(assigns,
        views: @views,
        layouts: @related,
        articles: articles,
        recent: @articles,
        featured: hd(@articles)
      )

    ~H"""
    <div id="publishing-example" class="marketing-preview">
      <Marketing.site_header skip_to="#publishing-main">
        <:brand>
          <Navigation.link href="/storybook/templates/marketing">Release Desk</Navigation.link>
        </:brand>
        <:item href="/storybook/templates/release_journal" label="Release journal" />
        <:item href="#publishing-related" label="Related reading" />
      </Marketing.site_header>
      <main id="publishing-main" tabindex="-1">
        <Marketing.section title="Publishing examples">
          <div class="jidoka-marketing-actions">
            <form phx-change="publishing-layout">
              <Field.input
                id="publishing-view"
                name="view"
                label="Page layout"
                type="select"
                value={@view}
                options={@views}
              />
            </form>
            <form phx-change="publishing-related">
              <Field.input
                id="publishing-related-view"
                name="layout"
                label="Related layout"
                type="select"
                value={@related}
                options={@layouts}
              />
            </form>
          </div>
        </Marketing.section>
        <Marketing.section
          :if={@view in ~w(article featured sidebar guide)}
          id="publishing-article"
          width={if(@view in ~w(sidebar guide), do: "default", else: "narrow")}
          aria-label="Revision guide"
        >
          <Marketing.article_header
            title={@featured.title}
            description="Capture the revision, source, and expected action in one review."
            author={@featured.author}
            published_on={@featured.published}
          />
          <Marketing.media_frame
            :if={@view == "featured"}
            caption="Release Desk shows the action and its exact revision."
          >
            <ReleaseMedia.screenshot stage="dialog" alt="Approval dialog with the reviewed revision" />
          </Marketing.media_frame>
          <Layout.split :if={@view in ~w(sidebar guide)} rail_label="Article contents and links">
            <.reading guide={@view == "guide"} />
            <:rail>
              <Layout.panel title="On this page" surface="well">
                <Navigation.section_nav id="publisher-toc" label="Article contents">
                  <:item label="Prepare the evidence" section="article-prepare" />
                  <:item label="Check the revision" section="article-check" />
                  <:item label="Record the result" section="article-record" />
                </Navigation.section_nav>
              </Layout.panel>
              <Marketing.article_navigation label="More reading">
                <:next title="Release Journal" href="/storybook/templates/release_journal" />
              </Marketing.article_navigation>
            </:rail>
          </Layout.split>
          <.reading :if={@view in ~w(article featured)} guide={false} />
        </Marketing.section>
        <div :if={@view == "index"}>
          <Marketing.hero
            title="Release Desk articles"
            description="Guides, checks, and notes for operator reviews."
          />
          <Marketing.feature_split title="Featured article" description={@featured.description}>
            <:media><ReleaseMedia.screenshot alt="Release Desk evidence workspace" /></:media>
            <Navigation.link href={@featured.href} variant="primary">{@featured.title}</Navigation.link>
          </Marketing.feature_split>
          <Marketing.section title="Categories" tone="muted">
            <form phx-change="publishing-category" class="jidoka-marketing-actions">
              <Field.input
                id="publishing-category"
                name="category"
                label="Article category"
                type="select"
                value={@category}
                options={~w(All Review Operations)}
              />
            </form>
          </Marketing.section>
          <Marketing.article_grid title="Articles by category">
            <:article
              :for={item <- @articles}
              title={item.title}
              href={item.href}
              author={item.author}
              description={item.description}
              published_on={item.published}
              image={item.image}
            />
          </Marketing.article_grid>
          <Marketing.article_grid title="Recent articles" layout="list">
            <:article
              :for={item <- @recent}
              title={item.title}
              href={item.href}
              author={item.author}
              published_on={item.published}
            />
          </Marketing.article_grid>
        </div>
        <div :if={@view == "notes"}>
          <Marketing.hero
            title="Release Desk release notes"
            description="Changes for the people who review a release."
          />
          <Marketing.release_notes title="Recent releases">
            <:release title="Link a run to its evidence" version="0.4.0" published_on={~D[2026-11-27]}>
              Open a source from the run or the review queue.
            </:release>
            <:release title="Confirm the exact revision" version="0.3.0" published_on={~D[2026-11-19]}>
              The host must check the revision before it records the decision.
            </:release>
          </Marketing.release_notes>
        </div>
        <Marketing.article_grid id="publishing-related" title="Related reading" layout={@related}>
          <:article
            :for={item <- Enum.drop(@recent, 1)}
            title={item.title}
            href={item.href}
            author={item.author}
            published_on={item.published}
            description={item.description}
            image={if(@related == "horizontal", do: item.image)}
          />
        </Marketing.article_grid>
        <Marketing.section title="Discussion settings" width="narrow">
          <form phx-change="discussion-mode">
            <Field.input
              id="publishing-discussion-mode"
              name="mode"
              label="Discussion mode"
              type="select"
              value={@discussion}
              options={[
                {"Open", "open"},
                {"Solid surface", "solid"},
                {"Read only", "readonly"},
                {"Moderation", "moderation"},
                {"Reply failure", "failure"}
              ]}
            />
          </form>
          <Discussion.thread
            id="publishing-discussion"
            title="Comments"
            comments={@comments}
            surface={if(@discussion == "solid", do: "well", else: "plain")}
          >
            <:actions :let={comment} :if={@discussion != "readonly"}>
              <Button.button
                variant="quiet"
                phx-click="discussion-vote"
                phx-value-id={comment.id}
                aria-label={"Vote for #{comment.author}'s comment"}
                aria-pressed={to_string(MapSet.member?(@votes, comment.id))}
              >
                Helpful ({if MapSet.member?(@votes, comment.id), do: 1, else: 0})
              </Button.button>
              <Button.button
                variant="quiet"
                phx-click="discussion-parent"
                phx-value-id={comment.id}
                phx-value-author={comment.author}
                aria-label={"Reply to #{comment.author}"}
              >Reply</Button.button>
            </:actions>
            <:reply>
              <p :if={@discussion == "readonly"}>This discussion is read only.</p>
              <form
                :if={@discussion != "readonly"}
                id="publishing-reply"
                phx-change="discussion-draft"
                phx-submit="discussion-reply"
                class="jidoka-stack"
              >
                <p :if={@parent}>
                  Replying to {elem(@parent, 1)}.
                  <Button.button variant="quiet" phx-click="discussion-cancel">Clear reply target</Button.button>
                </p>
                <Field.input
                  id="discussion-reply"
                  name="body"
                  label="Write a reply"
                  type="textarea"
                  rows="3"
                  value={@draft}
                  required
                />
                <div><Button.button type="submit">Post reply</Button.button></div>
              </form>
              <Feedback.alert
                :if={@result}
                id="discussion-reply-result"
                tone={elem(@result, 0)}
                urgency="polite"
              >
                {elem(@result, 1)}
              </Feedback.alert>
            </:reply>
          </Discussion.thread>
        </Marketing.section>
      </main>
    </div>
    """
  end

  defp reading(assigns) do
    ~H"""
    <Marketing.prose>
      <h2 id="article-prepare">Prepare the evidence</h2>
      <p>Open the run and find the source for each check. Record what the host will change.</p>
      <ul>
        <li>Identify the shared release record.</li><li>
          Link the source revision and the test output.
        </li><li>Describe the reviewer permission.</li>
      </ul>
      <blockquote>
        Keep the record and the decision together so the next reviewer can verify both.
      </blockquote>
      <Separator.separator />
      <h2 id="article-check">Check the revision</h2>
      <p>Ask the host for the latest revision before it applies the approved change.</p>
      <Content.code_block
        :if={@guide}
        aria-label="Revision match example"
        text={~s(reviewed.revision == current.revision)}
      />
      <Collapsible.collapsible :if={@guide} id="publishing-extra" trigger_class="jidoka-button">
        <:trigger>Show optional check output</:trigger>
        <ScrollArea.scroll_area id="publishing-check-scroll" style="height: 8rem">
          <ol aria-label="Sample check output">
            <li :for={number <- 1..12}>Source check {number} is linked to the run.</li>
          </ol>
        </ScrollArea.scroll_area>
      </Collapsible.collapsible>
      <Navigation.disclosure :if={!@guide} variant="section">
        <:summary>Show review notes</:summary>
        <p>Review notes include the revision and its two approved evidence links.</p>
      </Navigation.disclosure>
      <h2 id="article-record">Record the result</h2>
      <p>Record the decision and the host response. Keep each verified source available.</p>
      <Marketing.media_frame caption="A release review with the recorded decision.">
        <ReleaseMedia.screenshot stage="after" alt="Released checklist and recorded approval" />
      </Marketing.media_frame>
    </Marketing.prose>
    """
  end
end
