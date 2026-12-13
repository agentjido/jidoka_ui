defmodule JidokaUIStorybook.BlockExamplesStory do
  use PhoenixStorybook.Story, :page
  import JidokaUIStorybook.PageCatalog

  @groups [
    {"chat", "Chat",
     [
       {"Small room",
        "Compare two drafts. Attach a sample file, fail a post, retry and stop a reply.",
        "/blocks/chat/small_room",
        [
          {"Header", "/components/chat/room_header"},
          {"Live transcript", "/components/chat/transcript"},
          {"Reply composer", "/components/chat/composer"},
          {"File tray", "/components/chat/draft_items"},
          {"Reply progress", "/components/chat/activity_status"}
        ]},
       {"Choice card", "Answer one question in three views. Try a conflict or a failed request.",
        "/blocks/chat/choice_card",
        [
          {"Message row", "/components/chat/message"},
          {"Request card", "/components/chat/request_card"}
        ]},
       {"Conversations", "Filter rooms, search messages and inspect thread replies.",
        "/blocks/chat/conversations",
        [
          {"Thread link", "/components/chat/thread_link"},
          {"Thread view", "/components/chat/panel"},
          {"Activity", "/components/chat/disclosure"}
        ]},
       {"Advanced chat", "Add context, suggestions and rich replies to a draft.",
        "/templates/advanced_chat",
        [
          {"Rich reply", "/components/chat/rich_content"},
          {"Composer tools", "/blocks/application/chat_context"},
          {"Queue", "/components/chat/queue"}
        ]},
       {"Agent work panel",
        "Inspect an operation beside chat. The host supplies evidence and permission checks.",
        "/templates/operations_room",
        [
          {"Activity and evidence", "/components/chat/steps"},
          {"Review", "/templates/agent_run_review"}
        ]}
     ]},
    {"settings", "Settings",
     [
       {"Inference Selector",
        "Scan, test and save a source. Compare two pickers with sample data.",
        "/templates/inference", [{"Selector states", "/blocks/application/inference_selector"}]},
       {"Appearance editor",
        "Choose a preset or edit a copy. Check chat and picker colors together.",
        "/blocks/application/appearance_editor",
        [{"Presets", "/templates/appearance"}, {"Reference strip", "/foundations/theme_matrix"}]}
     ]},
    {"work", "Review and manage work",
     [
       {"Approval review", "Review a decision and its scope.",
        "/blocks/application/approval_panel", []},
       {"Run inspector", "Inspect events and evidence.", "/templates/operations_inspection", []},
       {"Record workbench", "Filter records and inspect a selection.",
        "/blocks/application/record_workbench", []},
       {"Record editor", "Group fields, validation errors and actions.",
        "/blocks/application/record_editor", []},
       {"Source browser", "Select context for a task.", "/blocks/application/source_browser", []},
       {"Import progress", "Follow an import and review failures.",
        "/blocks/application/ingestion_run", []},
       {"Work queue", "Inspect assignments and pending actions.", "/templates/work_queue", []}
     ]}
  ]
  def doc,
    do:
      "Choose a block by task. The examples use local data. Hosts supply access, services and storage."

  def groups, do: @groups

  def render(assigns) do
    assigns = assign(assigns, groups: @groups)

    ~H"""
    <.page_catalog id="block-library" theme={@theme} groups={@groups}>
      <:support>
        <.link patch={story_link("/storybook", "/blocks/recipes", @theme)}>Open source and host event examples</.link>
      </:support>
    </.page_catalog>
    """
  end
end
