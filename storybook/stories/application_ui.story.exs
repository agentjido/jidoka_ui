defmodule JidokaUIStorybook.ApplicationUIStory do
  use PhoenixStorybook.Story, :page

  import JidokaUIStorybook.PageCatalog

  @groups [
    {"browse-and-inspect", "Browse & Inspect",
     [
       {"Browse and Inspect", "Filter records and open evidence in a split layout or drawer.",
        "/templates/browse_and_inspect",
        [
          {"Source Browser", "/blocks/application/source_browser"},
          {"Filter bar", "/components/collections/filter_bar"}
        ]},
       {"Cases Workbench", "Sort, select, and act on a page of case records.",
        "/templates/cases_workbench",
        [
          {"Record workbench", "/blocks/application/record_workbench"},
          {"Evidence panel", "/components/review/evidence_panel"}
        ]},
       {"Tool Directory", "Browse and inspect tools, then compare a shortlist.",
        "/templates/tool_directory",
        [
          {"Tool card", "/components/directory/tool_card"},
          {"Filter bar", "/components/collections/filter_bar"}
        ]},
       {"Work Queue", "Review queued work and select records for a shared action.",
        "/templates/work_queue",
        [
          {"Record list", "/components/collections/record_list"},
          {"Selection summary", "/components/collections/selection_summary"}
        ]}
     ]},
    {"review-and-approve", "Review & Approve",
     [
       {"Agent Run Review", "Review an agent action and confirm the revision you inspected.",
        "/templates/agent_run_review",
        [
          {"Approval Panel", "/blocks/application/approval_panel"},
          {"Permission scope", "/components/review/permission_scope"}
        ]},
       {"Review Console", "Inspect evidence and preview an approval from the review queue.",
        "/templates/review_console",
        [
          {"Approval Panel", "/blocks/application/approval_panel"},
          {"Evidence panel", "/components/review/evidence_panel"}
        ]}
     ]},
    {"chat-and-operations", "Chat & Operations",
     [
       {"Advanced Chat", "Keep a draft, select context, and manage queued messages.",
        "/templates/advanced_chat",
        [
          {"Chat Context and Recovery", "/blocks/application/chat_context"},
          {"Source Browser", "/blocks/application/source_browser"},
          {"Composer", "/components/chat/composer"}
        ]},
       {"Operations Room", "Follow agent activity with evidence, approvals, and threads.",
        "/templates/operations_room",
        [
          {"Chat Context and Recovery", "/blocks/application/chat_context"},
          {"Transcript", "/components/chat/transcript"},
          {"Evidence panel", "/components/review/evidence_panel"}
        ]},
       {"Operations Inspection", "Follow a run log and check the file evidence for one revision.",
        "/templates/operations_inspection",
        [
          {"Local time", "/components/content/local_time"},
          {"Evidence panel", "/components/review/evidence_panel"}
        ]}
     ]},
    {"settings-and-access", "Settings & Access",
     [
       {"Workspace Shell",
        "Switch workspace and route in a layout with a sidebar, tabs, or two rails.",
        "/templates/workspace_shell",
        [
          {"Sidebar", "/components/navigation/sidebar"},
          {"Command palette", "/components/actions/command_palette"}
        ]},
       {"Inference Settings", "Discover, test, save, and clear a source using sample data.",
        "/templates/inference",
        [{"Inference Selector", "/blocks/application/inference_selector"}]},
       {"Billing and service history",
        "Review an account, download a sample receipt, and request support.",
        "/templates/billing_history", [{"Billing summary", "/components/billing/summary"}]},
       {"Authentication", "Try sign-in, registration, recovery, and verification forms.",
        "/templates/authentication", [{"Sign-in panel", "/blocks/shared/sign_in_panel"}]}
     ]}
  ]

  @support [
    {"Operations records", "/templates/collection_tools"},
    {"Record editor", "/templates/record_editor"},
    {"Record details and removal", "/templates/record_details"},
    {"Feedback and diagnostics", "/templates/async_feedback"},
    {"Onboarding and workspace access", "/templates/workspace_access"},
    {"Upload and ingest sources", "/templates/source_ingestion"},
    {"Agent operations and metrics", "/templates/agent_operations"},
    {"Form validation", "/templates/forms"},
    {"Workspace form", "/templates/form_fields"},
    {"Structured settings", "/templates/structured_inputs"},
    {"Searchable inputs", "/templates/searchable_inputs"},
    {"Review scheduling", "/templates/scheduling"},
    {"Settings controls", "/templates/settings_controls"},
    {"Feedback and navigation", "/templates/states"},
    {"Appearance", "/templates/appearance"},
    {"Icon usage", "/templates/icons"},
    {"Gervaz table", "/templates/declarative_table"},
    {"Gervaz form", "/templates/declarative_form"}
  ]

  def doc, do: "Start with a complete screen for a tool that uses Jido."

  def render(assigns) do
    assigns = assign(assigns, groups: @groups, support_links: @support)

    ~H"""
    <.page_catalog id="application-ui" theme={@theme} groups={@groups}>
      <:support>
        <ul class="jidoka-page-catalog__parts">
          <li :for={{label, path} <- @support_links}>
            <.link patch={story_link("/storybook", path, @theme)}>{label}</.link>
          </li>
        </ul>
      </:support>
    </.page_catalog>
    """
  end
end
