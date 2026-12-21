defmodule Jidoka.UI.MarketingTest do
  use ExUnit.Case, async: true
  use Phoenix.Component
  import Phoenix.LiveViewTest, only: [render_component: 2, rendered_to_string: 1]
  alias Jidoka.UI.Marketing

  test "a recovery page keeps the primary action and announcement link accessible" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Marketing.announcement>
        Service interruption
        <:action><a href="/status">Check status</a></:action>
      </Marketing.announcement>
      <Marketing.recovery title="Service unavailable" description="Try again soon" compact>
        <:actions><a href="/">Home</a></:actions>
        <:illustration><img src="/offline.svg" alt="" /></:illustration>
      </Marketing.recovery>
      """)

    assert html =~ ~s(href="/status")
    assert html =~ "<h1>Service unavailable</h1>"
    assert html =~ ~s(href="/")
    assert html =~ ~s(src="/offline.svg")
    assert html =~ "data-compact"
  end

  test "changing media placement preserves the reading order and quote attribution" do
    for side <- ~w(start end) do
      assigns = %{side: side}

      html =
        rendered_to_string(~H"""
        <Marketing.feature_split title="Features" media_position={@side}>
          <Marketing.spotlight_card title="Sharing" description="Invite people">
            Work in a team
            <:actions><a href="/share">Share</a></:actions>
          </Marketing.spotlight_card>
          <:media>
            <Marketing.testimonial name="Alex" source="/interview" role="Developer" image="/alex.jpg">
              A useful feature
            </Marketing.testimonial>
          </:media>
        </Marketing.feature_split>
        """)

      assert html =~ ~s(data-media-position="#{side}")

      assert html =~
               ~r/Work in a team.*href="\/share".*<blockquote cite="\/interview">.*A useful feature/s

      assert html =~ ~s(href="/interview")
      assert html =~ "Developer"
      assert html =~ ~s(alt="")
    end
  end

  test "all FAQ layouts keep the question and answer" do
    for variant <- ~w(disclosure columns accordion) do
      assigns = %{variant: variant}

      html =
        rendered_to_string(~H"""
        <Marketing.faq title="Help" variant={@variant} accordion_id="help">
          <:question title="Where?" open>On this page</:question>
        </Marketing.faq>
        """)

      assert html =~ "Where?"
      assert html =~ "On this page"
      assert html =~ ~s(id="help") == (variant == "accordion")
    end
  end

  test "the skip link, mobile navigation and desktop navigation share one destination" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Marketing.site_header skip_to="#main">
        <:brand>Jidoka</:brand>
        <:item label="Docs" href="/docs" current />
        <:menu :let={view}><button id={"search-" <> view}>Search</button></:menu>
      </Marketing.site_header>
      <main id="main">
        <Marketing.hero title="Guide">
          <:actions><a href="#install">Get started</a></:actions>
          <:media>
            <Marketing.media_frame caption="Preview">Example</Marketing.media_frame>
          </:media>
        </Marketing.hero>
      </main>
      <Marketing.site_footer>
        <:brand>Jidoka</:brand>
        <:group label="Community"><a href="/help">Support</a></:group>
        <:legal>Apache 2.0</:legal>
      </Marketing.site_footer>
      """)

    assert html =~ ~s(href="#main")
    assert html =~ ~s(id="search-desktop")
    assert html =~ ~s(id="search-mobile")
    assert length(Regex.scan(~r/href="\/docs"/, html)) == 2
    assert length(Regex.scan(~r/aria-current="page"/, html)) == 2
    assert html =~ "<h1>Guide</h1>"
    assert html =~ "<figcaption"
    assert html =~ "Support"
    assert html =~ "Apache 2.0"
  end

  test "article links and publication dates preserve their machine-readable values" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Marketing.article_header title="Install" author="Alex" published_on={~D[2026-07-01]} />
      <Marketing.prose>
        <p>Run the package checks.</p>
      </Marketing.prose>
      <Marketing.article_navigation>
        <:previous title="Start" href="/start" />
        <:next title="Configure" href="/config" />
      </Marketing.article_navigation>
      <Marketing.article_grid title="Related">
        <:article title="Testing" href="/test" image="/test.png" image_alt="Test result" />
      </Marketing.article_grid>
      <Marketing.release_notes title="Changes">
        <:release title="New version" id="first" version="1.0" published_on={~D[2026-07-02]}>
          Added checks.
        </:release>
      </Marketing.release_notes>
      """)

    assert html =~ ~s(datetime="2026-07-01")
    assert html =~ ~s(datetime="2026-07-02")
    assert html =~ ~s(rel="prev")
    assert html =~ ~s(rel="next")
    assert html =~ ~s(alt="Test result")
    assert html =~ "Added checks."
    refute render_component(&Marketing.article_navigation/1, []) =~ "<nav"
  end

  test "a schedule keeps each speaker and local time with the correct session" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Marketing.people title="Speakers">
        <:person name="Alex" role="Developer" initials="A" />
        <:person name="Lee" role="Designer" initials="L" image="/lee.png" />
      </Marketing.people>
      <Marketing.event_schedule id="talks" title="Agenda">
        <:session title="Design" starts_at={~U[2026-07-01 10:00:00Z]} track="UI" speaker="Lee" />
        <:session title="Testing" starts_at={~U[2026-07-01 11:00:00Z]} track="Code" speaker="Alex" />
      </Marketing.event_schedule>
      """)

    assert html =~ ~s(id="talks-time-0")
    assert html =~ ~s(id="talks-time-1")
    assert html =~ "UI · Lee"
    assert html =~ "Code · Alex"
    assert html =~ ~s(src="/lee.png")
  end

  test "metrics and plan comparisons retain their semantic labels" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Marketing.stats title="Usage">
        <:metric label="Projects" value="24" />
      </Marketing.stats>
      <Marketing.comparison caption="Plan limits" columns={["Basic", "Team"]}>
        <:row label="Members" values={["1", "8"]} />
      </Marketing.comparison>
      <Marketing.logo_cloud title="Customers">
        <:logo name="ACME" src="/acme.svg" href="/acme" />
        <:logo name="River" />
      </Marketing.logo_cloud>
      """)

    assert html =~ "<dt>Projects</dt>"
    assert html =~ "<dd>24</dd>"
    assert html =~ "<caption>Plan limits</caption>"
    assert html =~ ~s(<th scope="row">Members</th>)
    assert html =~ ~s(<th scope="col">Team</th>)
    assert html =~ ~s(alt="ACME")
    assert html =~ "River"
  end

  test "public forms require a host destination" do
    form = to_form(%{}, as: :contact)

    for {component, attrs} <- [
          {&Marketing.signup/1, [id: "signup", title: "News", form: form]},
          {&Marketing.signup_form/1, [id: "signup", for: form]},
          {&Marketing.contact_panel/1, [id: "contact", form: form]}
        ] do
      assert_raise ArgumentError, ~r/requires a POST action or a LiveView submit event/, fn ->
        render_component(component, attrs)
      end
    end
  end

  test "signup can post to a host route or pause a LiveView submission" do
    form = to_form(%{}, as: :news)

    post =
      render_component(&Marketing.signup/1,
        id: "subscribe",
        title: "News",
        form: form,
        action: "/subscribe"
      )

    assert post =~ ~s(action="/subscribe")
    assert post =~ ~s(method="post")
    assert post =~ ~s(name="news[email]")

    busy =
      render_component(&Marketing.signup_form/1,
        id: "news",
        for: form,
        on_submit: "subscribe",
        busy: true
      )

    assert busy =~ ~s(aria-busy="true")
    assert busy =~ ~s(phx-submit="subscribe")
    assert busy =~ ~r/<input[^>]*type="email"[^>]*disabled/
    assert busy =~ ~r/<button[^>]*type="submit"[^>]*disabled/
  end

  test "an error keeps the contact form editable and success removes the form" do
    opts = [
      id: "contact",
      form: to_form(%{"name" => "Alex"}, as: :contact),
      on_submit: "send",
      target: "#support"
    ]

    error = render_component(&Marketing.contact_panel/1, [error_message: "Try again"] ++ opts)
    assert error =~ "Try again"
    assert error =~ ~s(phx-target="#support")
    assert error =~ ~s(value="Alex")
    assert error =~ ~s(name="contact[message]")

    success = render_component(&Marketing.contact_panel/1, [success_message: "Sent"] ++ opts)
    assert success =~ "Sent"
    refute success =~ "<form"
  end
end
