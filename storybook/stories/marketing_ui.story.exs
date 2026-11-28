defmodule JidokaUIStorybook.MarketingUIStory do
  use PhoenixStorybook.Story, :page

  import JidokaUIStorybook.PageCatalog

  @groups [
    {"landing-pages", "Landing Pages",
     [
       {"Public Site Shell", "Combine navigation, an announcement, and a footer.",
        "/templates/public_site_shell",
        [
          {"Site header", "/components/marketing/site_header"},
          {"Announcement", "/components/marketing/announcement"},
          {"Site footer", "/components/marketing/site_footer"}
        ]},
       {"Product Story Sections", "Choose a hero, a media gallery, and feature sections.",
        "/templates/product_story",
        [
          {"Hero", "/components/marketing/hero"},
          {"Media frame", "/components/marketing/media_frame"}
        ]},
       {"Release Case Study", "Show the evidence and result of a sample release review.",
        "/templates/marketing_case_study",
        [{"Story grid", "/components/marketing/article_grid"}]},
       {"Product Landing Page",
        "Show a product preview, evidence, pricing, and common questions.",
        "/templates/marketing",
        [
          {"Product hero with preview", "/blocks/marketing/product_hero"},
          {"Pricing", "/components/marketing/pricing"},
          {"Closing section", "/blocks/marketing/closing_section"}
        ]}
     ]},
    {"pricing-and-contact", "Pricing & Contact",
     [
       {"Pricing", "Compare plans, review feature limits, and find the next step.",
        "/templates/marketing_pricing",
        [
          {"Pricing cards", "/components/marketing/pricing"},
          {"Comparison table", "/components/marketing/comparison"},
          {"Closing section", "/blocks/marketing/closing_section"}
        ]},
       {"About & Contact",
        "Explain the product with a short narrative and accept a sample request.",
        "/templates/marketing_about",
        [
          {"Proof band", "/blocks/marketing/proof_band"},
          {"Contact form", "/blocks/marketing/contact"},
          {"FAQ", "/components/marketing/faq"}
        ]},
       {"Email Subscription", "Place the same signup form inline, in a card, or in a dialog.",
        "/templates/marketing_subscription", [{"Email signup", "/components/marketing/signup"}]}
     ]},
    {"community", "Community",
     [
       {"Trust and Community", "Show customer proof, team details, and an event schedule.",
        "/templates/trust_community",
        [
          {"Logo cloud", "/components/marketing/logo_cloud"},
          {"Testimonials", "/components/marketing/testimonial"},
          {"People", "/components/marketing/people"},
          {"Event schedule", "/components/marketing/event_schedule"}
        ]}
     ]},
    {"recovery-and-notices", "Recovery & Notices",
     [
       {"Public Recovery", "Show error pages, service progress, and public notices.",
        "/templates/public_recovery",
        [
          {"Recovery message", "/components/marketing/recovery"},
          {"Announcement", "/components/marketing/announcement"}
        ]}
     ]},
    {"articles-and-release-notes", "Articles & Release Notes",
     [
       {"Publishing", "Compose articles, developer guides, release notes, and discussion.",
        "/templates/publishing",
        [
          {"Article index", "/components/marketing/article_grid"},
          {"Discussion thread", "/components/discussion/thread"}
        ]},
       {"Release Journal", "Combine an article, links to guides, and dated release notes.",
        "/templates/release_journal",
        [
          {"Article header", "/components/marketing/article_header"},
          {"Release notes", "/components/marketing/release_notes"}
        ]}
     ]}
  ]

  def doc, do: "Start with a complete public page and find the parts it uses."

  def render(assigns) do
    assigns = assign(assigns, :groups, @groups)

    ~H"""
    <.page_catalog id="marketing-ui" theme={@theme} groups={@groups} />
    """
  end
end
