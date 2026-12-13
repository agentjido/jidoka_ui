defmodule JidokaUIStorybook.BlockExamplesStory do
  use PhoenixStorybook.Story, :page
  import JidokaUIStorybook.PageCatalog

  @groups [
    {"chat", "Chat",
     [
       {"Chat with Attachments and Retry",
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
       {"Approval panel", "Review a decision and its scope.",
        "/blocks/application/approval_panel", []},
       {"Run inspector", "Inspect events and evidence.", "/templates/operations_inspection", []},
       {"Bulk Record Actions", "Filter and select records for a bulk action.",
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
      <:navigation>
        <.link
          :for={
            {title, path} <- [
              {"Application UI", "/application_ui"},
              {"Marketing UI", "/marketing_ui"},
              {"Start here", "/start_here"}
            ]
          }
          patch={story_link("/storybook", path, @theme)}
        >{title}</.link>
        <a href="#more-examples">More examples</a>
      </:navigation>
      <:support>
        <div id="more-examples" class="jidoka-stack">
          <.link patch={story_link("/storybook", "/programmable", @theme)}>Compare basic controls</.link>
          <.link patch={story_link("/storybook", "/programmable_blocks", @theme)}>Compare the full decision workspace</.link>
          <.link patch={story_link("/storybook", "/blocks/recipes", @theme)}>Open source and host event examples</.link>
          <details>
            <summary>All page examples</summary>
            <ul>
              <li
                :for={entry <- JidokaUIStorybook.Catalog.leaves()}
                :if={String.starts_with?(entry.path, "/templates/")}
              >
                <.link patch={story_link("/storybook", entry.path, @theme)}>{entry.name}</.link>
              </li>
            </ul>
          </details>
        </div>
      </:support>
    </.page_catalog>
    """
  end
end
