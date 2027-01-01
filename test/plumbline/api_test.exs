# Public API contracts for Jidoka UI outside the generated Chelekom components.
defmodule Jidoka.UI.PublicAPITest do
  use Plumbline.APICase, async: true

  public_api Jidoka.UI do
    @function define!: 1
    @function define: 1
    @function project!: 2
    @function project: 2
    @function route: 2
    @spec bind(String.t()) :: map()
    @spec define!(Jidoka.UI.Definition.t() | keyword() | map(), keyword()) ::
            Jidoka.UI.Definition.t()
    @spec define(Jidoka.UI.Definition.t() | keyword() | map(), keyword()) ::
            {:error, Exception.t()} | {:ok, Jidoka.UI.Definition.t()}
    @spec instantiate!(Jidoka.UI.Projection.t() | map(), keyword()) :: Jidoka.UI.Region.t()
    @spec instantiate(Jidoka.UI.Projection.t() | map(), keyword()) ::
            {:error, Exception.t()} | {:ok, Jidoka.UI.Region.t()}
    @spec project!(Jidoka.UI.Definition.t() | map(), map(), keyword()) :: Jidoka.UI.Projection.t()
    @spec project(Jidoka.UI.Definition.t() | map(), map(), keyword()) ::
            {:error, Exception.t()} | {:ok, Jidoka.UI.Projection.t()}
    @spec route(Jidoka.UI.Interaction.t(), Jidoka.UI.Surface.t(), keyword()) ::
            {:error, Exception.t()} | {:ok, Jido.Agent.Address.t(), Jido.Signal.t()}
    @spec validate(
            Jidoka.UI.Surface.t() | Jidoka.UI.SurfaceCatalog.t() | module(),
            Jidoka.UI.Surface.t() | Jidoka.UI.SurfaceCatalog.t() | module()
          ) :: {:error, Exception.t()} | {:ok, Jidoka.UI.Surface.t()}
  end

  public_api Jidoka.UI.Activity do
    @spec agent_identity(map()) :: Phoenix.LiveView.Rendered.t()
    @spec agent_status_row(map()) :: Phoenix.LiveView.Rendered.t()
    @spec audit_event(map()) :: Phoenix.LiveView.Rendered.t()
    @spec log_viewer(map()) :: Phoenix.LiveView.Rendered.t()
    @spec run_summary(map()) :: Phoenix.LiveView.Rendered.t()
    @spec stage_progress(map()) :: Phoenix.LiveView.Rendered.t()
    @spec timeline(map()) :: Phoenix.LiveView.Rendered.t()
    @spec timeline_break(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Agent do
    @spec capability_sheet(map()) :: Phoenix.LiveView.Rendered.t()
    @spec card(map()) :: Phoenix.LiveView.Rendered.t()
    @spec config_editor(map()) :: Phoenix.LiveView.Rendered.t()
    @spec presence(map()) :: Phoenix.LiveView.Rendered.t()
    @spec roster(map()) :: Phoenix.LiveView.Rendered.t()
    @spec states() :: %{required(String.t()) => String.t()}
  end

  public_api Jidoka.UI.Agent.Projector do
    @callback project(Jido.Agent.instance(), map()) ::
                {:error, term()} | {:ok, Jidoka.UI.Projection.t()}
    @function instantiate: 4
    @spec instantiate(
            module(),
            Jido.Agent.instance(),
            Jido.Agent.Address.t(),
            non_neg_integer(),
            keyword()
          ) :: {:error, Exception.t()} | {:ok, Jidoka.UI.Region.t()}
    @function project: 4
    @spec project(
            module(),
            Jido.Agent.instance(),
            Jido.Agent.Address.t(),
            non_neg_integer(),
            keyword()
          ) :: {:error, term()} | {:ok, Jidoka.UI.Region.t()}
  end

  public_api Jidoka.UI.Auth do
    @spec action_form(map()) :: Phoenix.LiveView.Rendered.t()
    @spec code_form(map()) :: Phoenix.LiveView.Rendered.t()
    @spec confirmation_form(map()) :: Phoenix.LiveView.Rendered.t()
    @spec password_form(map()) :: Phoenix.LiveView.Rendered.t()
    @spec providers(map()) :: Phoenix.LiveView.Rendered.t()
    @spec request_form(map()) :: Phoenix.LiveView.Rendered.t()
    @spec screen(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Authoring do
    @function new!: 1
    @spec decode(t(), map()) :: {:error, term()} | {:ok, Jidoka.UI.Definition.t()}
    @spec freeze(t(), map(), keyword()) ::
            {:error, term()}
            | {:ok, %{release: Jidoka.UI.Release.t(), state: map(), audit: map()}}
    @spec from_json(t(), binary()) :: {:error, term()} | {:ok, Jidoka.UI.Definition.t()}
    @spec new!(Jidoka.UI.SurfaceCatalog.t() | module(), keyword()) :: t()
    @spec validate(t(), map()) :: {:error, term()} | {:ok, Jidoka.UI.Definition.t()}
    @struct catalog: :required,
            compiled: :required,
            components: :optional,
            events: :required,
            schema: :required
    @type t() :: %Jidoka.UI.Authoring{
            catalog: Jidoka.UI.SurfaceCatalog.t(),
            compiled: JSV.Root.t(),
            components: [String.t()],
            events: %{required({String.t(), String.t()}) => String.t()},
            schema: map()
          }
  end

  public_api Jidoka.UI.Authoring.Codec do
  end

  public_api Jidoka.UI.Badge do
    @spec badge(map()) :: Phoenix.LiveView.Rendered.t()
    @spec counter(map()) :: Phoenix.LiveView.Rendered.t()
    @spec label(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Billing do
    @spec summary(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Binding do
    @spec bound?(term()) :: boolean()
    @spec resolve(term(), map()) :: {:error, Jidoka.UI.Error.t()} | {:ok, term()}
  end

  public_api Jidoka.UI.BlockSet do
    @spec selector_interaction(Jidoka.UI.Surface.t(), map()) ::
            {:error, Jidoka.UI.Error.t()} | {:ok, Jidoka.UI.Interaction.t()}
    @spec sources(map()) :: [map()]
  end

  public_api Jidoka.UI.Blocks do
    @function policy!: 1
    @spec catalog() :: Jidoka.UI.SurfaceCatalog.t()
    @spec events() :: %{required({String.t(), String.t()}) => {String.t(), [String.t()]}}
    @spec path(String.t()) :: String.t()
    @spec policy!([String.t()], [{String.t(), String.t()}]) :: Jidoka.UI.Authoring.t()
  end

  public_api Jidoka.UI.Builder do
    @function activate_signal: 0
    @function catalog_context!: 1
    @function catalog_context: 1
    @function freeze_signal: 0
    @function start_signal: 1
    @spec activate_signal(String.t() | nil) :: {:error, term()} | {:ok, Jido.Signal.t()}
    @spec audit_document(map()) :: {:error, Jidoka.UI.Error.t()} | {:ok, map()}
    @spec authoring_packet!(map(), Jidoka.UI.SurfaceCatalog.t() | module()) :: map()
    @spec authoring_packet(map(), Jidoka.UI.SurfaceCatalog.t() | module()) ::
            {:error, Jidoka.UI.Error.t()} | {:ok, map()}
    @spec catalog_context!(Jidoka.UI.SurfaceCatalog.t() | module(), keyword()) :: map()
    @spec catalog_context(Jidoka.UI.SurfaceCatalog.t() | module(), keyword()) ::
            {:error, Jidoka.UI.Error.t()} | {:ok, map()}
    @spec freeze_candidate(map(), keyword()) ::
            {:error, term()}
            | {:ok, %{release: Jidoka.UI.Release.t(), state: map(), audit: map()}}
    @spec freeze_signal(map()) :: {:error, term()} | {:ok, Jido.Signal.t()}
    @spec output_schema(Jidoka.UI.SurfaceCatalog.t() | module()) ::
            {:error, Jidoka.UI.Error.t()} | {:ok, map()}
    @spec output_schema(Jidoka.UI.SurfaceCatalog.t() | module(), keyword()) ::
            {:error, Jidoka.UI.Error.t()} | {:ok, map()}
    @spec propose_signal(map()) :: {:error, term()} | {:ok, Jido.Signal.t()}
  end

  public_api Jidoka.UI.Builder.Agent do
    @function activate_signal!: 0
    @function activate_signal!: 1
    @function activate_signal: 0
    @function activate_signal: 1
    @function freeze_signal!: 0
    @function freeze_signal!: 1
    @function freeze_signal: 0
    @function freeze_signal: 1
    @function instantiate!: 0
    @function instantiate: 0
    @function propose_signal!: 0
    @function propose_signal!: 1
    @function propose_signal: 0
    @function propose_signal: 1
    @function start_signal!: 0
    @function start_signal!: 1
    @function start_signal: 0
    @function start_signal: 1
    @spec activate_signal!(map(), keyword() | map()) :: Jido.Signal.t() | no_return()
    @spec activate_signal(map(), keyword() | map()) :: {:error, term()} | {:ok, Jido.Signal.t()}
    @spec cmd(Jido.Agent.instance(), Jido.Signal.t()) :: Jido.Agent.command_result()
    @spec cmd(Jido.Agent.instance(), Jido.Signal.t(), keyword()) :: Jido.Agent.command_result()
    @spec definition() :: Jido.Agent.definition()
    @spec freeze_signal!(map(), keyword() | map()) :: Jido.Signal.t() | no_return()
    @spec freeze_signal(map(), keyword() | map()) :: {:error, term()} | {:ok, Jido.Signal.t()}
    @spec instantiate!(keyword() | map()) :: Jido.Agent.instance() | no_return()
    @spec instantiate(keyword() | map()) :: {:error, term()} | {:ok, Jido.Agent.instance()}
    @spec propose_signal!(map(), keyword() | map()) :: Jido.Signal.t() | no_return()
    @spec propose_signal(map(), keyword() | map()) :: {:error, term()} | {:ok, Jido.Signal.t()}
    @spec route_executable!(Jido.Agent.Route.route_ref()) :: module() | no_return()
    @spec schema() :: Jido.Joi.schema()
    @spec start_signal!(map(), keyword() | map()) :: Jido.Signal.t() | no_return()
    @spec start_signal(map(), keyword() | map()) :: {:error, term()} | {:ok, Jido.Signal.t()}
    @spec vsn() :: pos_integer()
  end

  public_api Jidoka.UI.Builder.FreezeFlow do
    @spec authoring_contract() :: map()
    @spec compiled() :: Runic.Workflow.t()
    @spec description() :: String.t() | nil
    @spec flow() :: Jido.Flow.t()
    @spec name() :: String.t()
    @spec output_schema() :: Jido.Action.schema()
    @spec run(map(), map()) :: Jido.Exec.exec_result()
    @spec schema() :: Jido.Action.schema()
    @spec step_action(String.t() | atom()) :: module()
    @spec validate_output(Jido.Action.Output.t() | map()) ::
            {:error, Jido.Error.ValidationError.t()} | {:ok, Jido.Action.Output.t() | map()}
    @spec validate_params(term()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jidoka.UI.Builder.ProposeFlow do
    @spec authoring_contract() :: map()
    @spec compiled() :: Runic.Workflow.t()
    @spec description() :: String.t() | nil
    @spec flow() :: Jido.Flow.t()
    @spec name() :: String.t()
    @spec output_schema() :: Jido.Action.schema()
    @spec run(map(), map()) :: Jido.Exec.exec_result()
    @spec schema() :: Jido.Action.schema()
    @spec step_action(String.t() | atom()) :: module()
    @spec validate_output(Jido.Action.Output.t() | map()) ::
            {:error, Jido.Error.ValidationError.t()} | {:ok, Jido.Action.Output.t() | map()}
    @spec validate_params(term()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jidoka.UI.Builder.State do
    @spec schema() :: Jido.Joi.schema()
    @spec statuses() :: [String.t()]
  end

  public_api Jidoka.UI.Button do
    @spec button(map()) :: Phoenix.LiveView.Rendered.t()
    @spec group(map()) :: Phoenix.LiveView.Rendered.t()
    @spec icon_button(map()) :: Phoenix.LiveView.Rendered.t()
    @spec split(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Catalog do
    @spec modules() :: [module()]
    @spec status(module()) :: {String.t(), String.t()}
    @spec status(module(), atom()) :: {String.t(), String.t()}
    @spec successor(module()) :: module() | nil
  end

  public_api Jidoka.UI.Chart do
    @spec bar_chart(map()) :: Phoenix.LiveView.Rendered.t()
    @spec distribution_chart(map()) :: Phoenix.LiveView.Rendered.t()
    @spec line_chart(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Chat do
    @spec action_menu(map()) :: Phoenix.LiveView.Rendered.t()
    @spec activity_status(map()) :: Phoenix.LiveView.Rendered.t()
    @spec choice_card(map()) :: Phoenix.LiveView.Rendered.t()
    @spec code_sample(map()) :: Phoenix.LiveView.Rendered.t()
    @spec composer(map()) :: Phoenix.LiveView.Rendered.t()
    @spec context_scope(map()) :: Phoenix.LiveView.Rendered.t()
    @spec disclosure(map()) :: Phoenix.LiveView.Rendered.t()
    @spec divider(map()) :: Phoenix.LiveView.Rendered.t()
    @spec draft_items(map()) :: Phoenix.LiveView.Rendered.t()
    @spec message(map()) :: Phoenix.LiveView.Rendered.t()
    @spec panel(map()) :: Phoenix.LiveView.Rendered.t()
    @spec participants(map()) :: Phoenix.LiveView.Rendered.t()
    @spec preview_card(map()) :: Phoenix.LiveView.Rendered.t()
    @spec queue(map()) :: Phoenix.LiveView.Rendered.t()
    @spec reactions(map()) :: Phoenix.LiveView.Rendered.t()
    @spec receipt(map()) :: Phoenix.LiveView.Rendered.t()
    @spec recovery(map()) :: Phoenix.LiveView.Rendered.t()
    @spec reply_context(map()) :: Phoenix.LiveView.Rendered.t()
    @spec request_card(map()) :: Phoenix.LiveView.Rendered.t()
    @spec rich_content(map()) :: Phoenix.LiveView.Rendered.t()
    @spec room(map()) :: Phoenix.LiveView.Rendered.t()
    @spec room_header(map()) :: Phoenix.LiveView.Rendered.t()
    @spec steps(map()) :: Phoenix.LiveView.Rendered.t()
    @spec thread_link(map()) :: Phoenix.LiveView.Rendered.t()
    @spec transcript(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Child do
    @spec new!(String.t() | keyword() | map() | t()) :: t()
    @spec new(String.t() | keyword() | map() | t()) :: {:error, Jidoka.UI.Error.t()} | {:ok, t()}
    @spec region(String.t()) :: t()
    @spec schema() :: Zoi.schema()
    @spec validate(term()) :: {:error, Jidoka.UI.Error.t()} | {:ok, t()}
    @struct id: :required, kind: :required
    @type t() :: %Jidoka.UI.Child{id: binary(), kind: :node | :region}
  end

  public_api Jidoka.UI.Collection do
    @spec bulk_action_bar(map()) :: Phoenix.LiveView.Rendered.t()
    @spec filter_bar(map()) :: Phoenix.LiveView.Rendered.t()
    @spec record_page(map()) :: Phoenix.LiveView.Rendered.t()
    @spec record_workbench(map()) :: Phoenix.LiveView.Rendered.t()
    @spec reorder_list(map()) :: Phoenix.LiveView.Rendered.t()
    @spec saved_view_picker(map()) :: Phoenix.LiveView.Rendered.t()
    @spec selection_summary(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Command do
    @spec palette(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.ComponentSet do
  end

  public_api Jidoka.UI.Content do
    @spec ai_label(map()) :: Phoenix.LiveView.Rendered.t()
    @spec attachments(map()) :: Phoenix.LiveView.Rendered.t()
    @spec citation(map()) :: Phoenix.LiveView.Rendered.t()
    @spec code_block(map()) :: Phoenix.LiveView.Rendered.t()
    @spec code_view(map()) :: Phoenix.LiveView.Rendered.t()
    @spec composer(map()) :: Phoenix.LiveView.Rendered.t()
    @spec copy_button(map()) :: Phoenix.LiveView.Rendered.t()
    @spec file_input(map()) :: Phoenix.LiveView.Rendered.t()
    @spec kbd(map()) :: Phoenix.LiveView.Rendered.t()
    @spec local_time(map()) :: Phoenix.LiveView.Rendered.t()
    @spec message(map()) :: Phoenix.LiveView.Rendered.t()
    @spec provenance(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Controls do
    @spec combobox(map()) :: Phoenix.LiveView.Rendered.t()
    @spec segmented_control(map()) :: Phoenix.LiveView.Rendered.t()
    @spec switch(map()) :: Phoenix.LiveView.Rendered.t()
    @spec validation_summary(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Data do
    @spec avatar(map()) :: Phoenix.LiveView.Rendered.t()
    @spec avatar_group(map()) :: Phoenix.LiveView.Rendered.t()
    @spec facts(map()) :: Phoenix.LiveView.Rendered.t()
    @spec metric(map()) :: Phoenix.LiveView.Rendered.t()
    @spec metric_group(map()) :: Phoenix.LiveView.Rendered.t()
    @spec record_identity(map()) :: Phoenix.LiveView.Rendered.t()
    @spec record_list(map()) :: Phoenix.LiveView.Rendered.t()
    @spec record_row(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.DatePicker do
    @spec date_picker(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Definition do
    @spec new!(keyword() | map() | t()) :: t()
    @spec new(keyword() | map() | t()) :: {:error, Exception.t()} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @spec validate(term()) :: {:error, Exception.t()} | {:ok, t()}
    @struct catalog: :required,
            description: :optional,
            intents: :optional,
            metadata: :optional,
            name: :required,
            nodes: :optional,
            root: :required,
            vsn: :optional
    @type t() :: %Jidoka.UI.Definition{
            catalog: binary(),
            description: binary() | nil | nil,
            intents: %{
              optional(binary()) => %Jidoka.UI.Intent{
                capability: term(),
                id: term(),
                input: term()
              }
            },
            metadata: map(),
            name: binary(),
            nodes: %{
              optional(binary()) => %Jidoka.UI.Node{
                children: term(),
                component: term(),
                events: term(),
                id: term(),
                props: term()
              }
            },
            root: binary(),
            vsn: integer()
          }
  end

  public_api Jidoka.UI.Directory do
    @spec tool_card(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Discussion do
    @spec thread(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Error do
    @struct __exception__: :optional,
            code: :optional,
            details: :optional,
            message: :optional,
            path: :optional
    @type t() :: %Jidoka.UI.Error{
            __exception__: term(),
            code: atom(),
            details: map(),
            message: String.t(),
            path: [term()]
          }
  end

  public_api Jidoka.UI.Evidence do
    @spec artifact_versions(map()) :: Phoenix.LiveView.Rendered.t()
    @spec context_chips(map()) :: Phoenix.LiveView.Rendered.t()
    @spec context_meter(map()) :: Phoenix.LiveView.Rendered.t()
    @spec fact(map()) :: Phoenix.LiveView.Rendered.t()
    @spec freshness(map()) :: Phoenix.LiveView.Rendered.t()
    @spec memory_inspector(map()) :: Phoenix.LiveView.Rendered.t()
    @spec source_panel(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Feedback do
    @spec alert(map()) :: Phoenix.LiveView.Rendered.t()
    @spec diagnostic_card(map()) :: Phoenix.LiveView.Rendered.t()
    @spec empty_state(map()) :: Phoenix.LiveView.Rendered.t()
    @spec inline_loading(map()) :: Phoenix.LiveView.Rendered.t()
    @spec load_more(map()) :: Phoenix.LiveView.Rendered.t()
    @spec progress(map()) :: Phoenix.LiveView.Rendered.t()
    @spec skeleton(map()) :: Phoenix.LiveView.Rendered.t()
    @spec status_indicator(map()) :: Phoenix.LiveView.Rendered.t()
    @spec toast_region(map()) :: Phoenix.LiveView.Rendered.t()
    @spec workspace_state(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Field do
    @spec clear_button(map()) :: Phoenix.LiveView.Rendered.t()
    @spec date_range(map()) :: Phoenix.LiveView.Rendered.t()
    @spec group(map()) :: Phoenix.LiveView.Rendered.t()
    @spec input(map()) :: Phoenix.LiveView.Rendered.t()
    @spec input_group(map()) :: Phoenix.LiveView.Rendered.t()
    @spec locale_select(map()) :: Phoenix.LiveView.Rendered.t()
    @spec password_input(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Files do
    @spec file_tree(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.FlowBuilder do
    @spec board(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.FlowBuilder.Graph do
    @spec card_size() :: {pos_integer(), pos_integer()}
    @spec change(t(), map()) :: {:error, String.t()} | {:ok, t()}
    @spec kinds() :: [String.t()]
    @spec new!(String.t(), [step()]) :: t()
    @spec node(t(), String.t() | nil) :: nil | step()
    @spec padding() :: non_neg_integer()
    @spec result?(step()) :: boolean()
    @spec size(t()) :: {pos_integer(), pos_integer()}
    @spec takes_data?(step()) :: boolean()
    @struct id: :optional,
            layout: :optional,
            nodes: :optional,
            pending: :optional,
            revision: :optional,
            selected: :optional
    @type step() :: %{
            :id => String.t(),
            :label => String.t(),
            :kind => String.t(),
            optional(:data) => String.t() | nil,
            optional(:needs) => [String.t()],
            optional(:x) => non_neg_integer(),
            optional(:y) => non_neg_integer()
          }
    @type t() :: %Jidoka.UI.FlowBuilder.Graph{
            id: String.t(),
            layout: %{required(String.t()) => %{x: non_neg_integer(), y: non_neg_integer()}},
            nodes: [step()],
            pending: String.t() | nil,
            revision: non_neg_integer(),
            selected: String.t() | nil
          }
  end

  public_api Jidoka.UI.Icon do
    @spec actions() :: [String.t()]
    @spec icon(map()) :: Phoenix.LiveView.Rendered.t()
    @spec kinds() :: [String.t()]
  end

  public_api Jidoka.UI.Inference do
    @spec form_params([map()], map() | nil) :: %{optional(String.t()) => String.t() | nil}
    @spec selection([map()], map()) ::
            {:error, :model_id | :reasoning_effort | :source_id} | {:ok, selection()}
    @spec selector(map()) :: Phoenix.LiveView.Rendered.t()
    @type selection() :: %{
            source_id: String.t(),
            model_id: String.t() | nil,
            reasoning_effort: String.t() | nil
          }
  end

  public_api Jidoka.UI.Intent do
    @spec new!(keyword() | map() | t()) :: t()
    @spec new(keyword() | map() | t()) :: {:error, Jidoka.UI.Error.t()} | {:ok, t()}
    @spec validate(term()) :: {:error, Jidoka.UI.Error.t()} | {:ok, t()}
    @struct capability: :required, id: :required, input: :optional
    @type t() :: %Jidoka.UI.Intent{capability: binary(), id: binary(), input: map()}
  end

  public_api Jidoka.UI.Interaction do
    @function route: 2
    @spec from_params(map()) :: {:error, Jidoka.UI.Error.t()} | {:ok, t()}
    @spec new!(keyword() | map() | t()) :: t()
    @spec new(keyword() | map() | t()) :: {:error, Jidoka.UI.Error.t()} | {:ok, t()}
    @spec route(t(), Jidoka.UI.Surface.t(), keyword()) ::
            {:error, Exception.t()} | {:ok, Jido.Agent.Address.t(), Jido.Signal.t()}
    @spec schema() :: Zoi.schema()
    @spec validate(term()) :: {:error, Jidoka.UI.Error.t()} | {:ok, t()}
    @struct action_id: :required,
            region_id: :required,
            region_revision: :required,
            surface_id: :required,
            values: :optional
    @type t() :: %Jidoka.UI.Interaction{
            action_id: binary(),
            region_id: binary(),
            region_revision: integer(),
            surface_id: binary(),
            values: map()
          }
  end

  public_api Jidoka.UI.Layout do
    @spec container(map()) :: Phoenix.LiveView.Rendered.t()
    @spec page_header(map()) :: Phoenix.LiveView.Rendered.t()
    @spec panel(map()) :: Phoenix.LiveView.Rendered.t()
    @spec shell(map()) :: Phoenix.LiveView.Rendered.t()
    @spec split(map()) :: Phoenix.LiveView.Rendered.t()
    @spec toolbar(map()) :: Phoenix.LiveView.Rendered.t()
    @spec workspace(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.LiveView do
    @spec surface(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.LiveView.ComponentSet do
    @callback catalog() :: Jidoka.UI.SurfaceCatalog.t()
    @callback render(assigns()) :: Phoenix.LiveView.Rendered.t()
    @type assigns() :: %{
            node: Jidoka.UI.Node.t(),
            children: [Phoenix.LiveView.Rendered.t()],
            events: map(),
            surface: Jidoka.UI.Surface.t(),
            region: Jidoka.UI.Region.t(),
            theme: Jidoka.UI.LiveView.Theme.selection(),
            target: term(),
            dom_id: String.t()
          }
  end

  public_api Jidoka.UI.LiveView.Components.Basic do
  end

  public_api Jidoka.UI.LiveView.Theme do
    @callback attributes(element(), context(), keyword()) :: attributes()
    @spec attributes(selection(), element(), context()) :: attributes()
    @spec merge(selection(), element(), context(), attributes()) :: attributes()
    @spec merge(selection(), element(), context(), attributes(), overrides()) :: attributes()
    @type attributes() :: %{optional(String.t() | atom()) => term()}
    @type context() :: map()
    @type element() :: :region | :surface | String.t()
    @type overrides() :: map()
    @type selection() :: module() | {module(), keyword()}
  end

  public_api Jidoka.UI.LiveView.Theme.Bare do
  end

  public_api Jidoka.UI.LiveView.Theme.DaisyUI do
  end

  public_api Jidoka.UI.Marketing do
    @spec announcement(map()) :: Phoenix.LiveView.Rendered.t()
    @spec article_grid(map()) :: Phoenix.LiveView.Rendered.t()
    @spec article_header(map()) :: Phoenix.LiveView.Rendered.t()
    @spec article_navigation(map()) :: Phoenix.LiveView.Rendered.t()
    @spec call_to_action(map()) :: Phoenix.LiveView.Rendered.t()
    @spec comparison(map()) :: Phoenix.LiveView.Rendered.t()
    @spec contact_panel(map()) :: Phoenix.LiveView.Rendered.t()
    @spec event_schedule(map()) :: Phoenix.LiveView.Rendered.t()
    @spec faq(map()) :: Phoenix.LiveView.Rendered.t()
    @spec feature_grid(map()) :: Phoenix.LiveView.Rendered.t()
    @spec feature_split(map()) :: Phoenix.LiveView.Rendered.t()
    @spec hero(map()) :: Phoenix.LiveView.Rendered.t()
    @spec logo_cloud(map()) :: Phoenix.LiveView.Rendered.t()
    @spec media_frame(map()) :: Phoenix.LiveView.Rendered.t()
    @spec people(map()) :: Phoenix.LiveView.Rendered.t()
    @spec pricing(map()) :: Phoenix.LiveView.Rendered.t()
    @spec prose(map()) :: Phoenix.LiveView.Rendered.t()
    @spec recovery(map()) :: Phoenix.LiveView.Rendered.t()
    @spec release_notes(map()) :: Phoenix.LiveView.Rendered.t()
    @spec section(map()) :: Phoenix.LiveView.Rendered.t()
    @spec signup(map()) :: Phoenix.LiveView.Rendered.t()
    @spec signup_form(map()) :: Phoenix.LiveView.Rendered.t()
    @spec site_footer(map()) :: Phoenix.LiveView.Rendered.t()
    @spec site_header(map()) :: Phoenix.LiveView.Rendered.t()
    @spec spotlight_card(map()) :: Phoenix.LiveView.Rendered.t()
    @spec stats(map()) :: Phoenix.LiveView.Rendered.t()
    @spec testimonial(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Navigation do
    @spec disclosure(map()) :: Phoenix.LiveView.Rendered.t()
    @spec link(map()) :: Phoenix.LiveView.Rendered.t()
    @spec nav(map()) :: Phoenix.LiveView.Rendered.t()
    @spec pagination(map()) :: Phoenix.LiveView.Rendered.t()
    @spec popover(map()) :: Phoenix.LiveView.Rendered.t()
    @spec section_nav(map()) :: Phoenix.LiveView.Rendered.t()
    @spec sidebar(map()) :: Phoenix.LiveView.Rendered.t()
    @spec tabs(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Node do
    @spec new!(keyword() | map() | t()) :: t()
    @spec new(keyword() | map() | t()) :: {:error, Jidoka.UI.Error.t()} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @spec validate(term()) :: {:error, Jidoka.UI.Error.t()} | {:ok, t()}
    @struct children: :optional,
            component: :required,
            events: :optional,
            id: :required,
            props: :optional
    @type t() :: %Jidoka.UI.Node{
            children: [%Jidoka.UI.Child{id: term(), kind: term()}],
            component: binary(),
            events: %{optional(binary()) => binary()},
            id: binary(),
            props: map()
          }
  end

  public_api Jidoka.UI.Operations do
    @spec budget_meter(map()) :: Phoenix.LiveView.Rendered.t()
    @spec eval_results(map()) :: Phoenix.LiveView.Rendered.t()
    @spec health_tree(map()) :: Phoenix.LiveView.Rendered.t()
    @spec model_fallback(map()) :: Phoenix.LiveView.Rendered.t()
    @spec schedule_list(map()) :: Phoenix.LiveView.Rendered.t()
    @spec usage_summary(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Overlay do
    @spec confirm_dialog(map()) :: Phoenix.LiveView.Rendered.t()
    @spec confirmed?(map(), String.t()) :: boolean()
    @spec dialog(map()) :: Phoenix.LiveView.Rendered.t()
    @spec sheet(map()) :: Phoenix.LiveView.Rendered.t()
    @spec shortcut_help(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Oversight do
    @spec approval_inbox(map()) :: Phoenix.LiveView.Rendered.t()
    @spec approval_request(map()) :: Phoenix.LiveView.Rendered.t()
    @spec draft_review(map()) :: Phoenix.LiveView.Rendered.t()
    @spec feedback(map()) :: Phoenix.LiveView.Rendered.t()
    @spec input_request(map()) :: Phoenix.LiveView.Rendered.t()
    @spec steer(map()) :: Phoenix.LiveView.Rendered.t()
    @spec undo_notice(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Persistence do
    @function put_snapshot: 2
    @spec activate(adapter(), String.t(), String.t(), pos_integer()) ::
            {:error, term()} | {:ok, application_view()}
    @spec ensure_application(adapter(), String.t(), map()) ::
            {:error, term()} | {:ok, application_view()}
    @spec fetch_application(adapter(), String.t()) :: {:error, term()} | {:ok, application_view()}
    @spec fetch_snapshot(adapter(), String.t()) :: {:error, term()} | {:ok, snapshot_view()}
    @spec preview(adapter(), application_view(), String.t(), String.t(), opener()) ::
            {:error, term()} | {:ok, map()}
    @spec put_snapshot(adapter(), map(), keyword()) :: {:error, term()} | {:ok, snapshot_view()}
    @spec resolve(adapter(), String.t() | application_view(), String.t(), map(), opener()) ::
            {:error, term()} | {:ok, map()}
    @type adapter() :: module() | {module(), Jidoka.UI.Persistence.Adapter.configuration()}
    @type application_view() :: Jidoka.UI.Persistence.Adapter.application_view()
    @type opener() :: (map(), String.t() -> {:error, term()} | {:ok, map()})
    @type snapshot_view() :: Jidoka.UI.Persistence.Adapter.snapshot_view()
  end

  public_api Jidoka.UI.Persistence.Adapter do
    @callback activate_snapshot(
                configuration(),
                String.t(),
                String.t(),
                String.t(),
                pos_integer()
              ) ::
                {:error, :stale_ui_revision | term()} | {:ok, application_view()}
    @callback fetch_application(configuration(), String.t()) ::
                {:error, :ui_application_not_found | term()} | {:ok, application_view()}
    @callback fetch_snapshot(configuration(), String.t()) ::
                {:error, :ui_snapshot_not_found | term()} | {:ok, snapshot_view()}
    @callback insert_application(configuration(), application_attrs()) ::
                {:error, :ui_application_exists | term()} | {:ok, application_view()}
    @callback insert_snapshot(configuration(), snapshot_attrs()) ::
                {:error, :ui_snapshot_exists | term()} | {:ok, snapshot_view()}
    @callback set_golden_snapshot(configuration(), String.t(), String.t()) ::
                {:error, term()} | {:ok, application_view()}
    @type application_attrs() :: %{
            id: String.t(),
            golden_snapshot_id: String.t(),
            active_snapshot_id: String.t(),
            last_good_snapshot_id: String.t(),
            revision: pos_integer()
          }
    @type application_view() :: %{
            :id => String.t(),
            :golden_snapshot_id => String.t(),
            :active_snapshot_id => String.t(),
            :last_good_snapshot_id => String.t(),
            :revision => pos_integer(),
            optional(atom()) => term()
          }
    @type configuration() :: term()
    @type snapshot_attrs() :: %{
            id: String.t(),
            application_id: String.t(),
            document: map(),
            digest: String.t(),
            annotations: map()
          }
    @type snapshot_view() :: %{
            :id => String.t(),
            :application_id => String.t(),
            :document => map(),
            :digest => String.t(),
            optional(atom()) => term()
          }
  end

  public_api Jidoka.UI.Persistence.ETS do
    @function child_spec: 1
    @function start_link: 0
    @spec adapter(server()) :: {module(), server()}
    @spec start_link(keyword()) :: GenServer.on_start()
    @type server() :: GenServer.server()
  end

  public_api Jidoka.UI.Projection do
    @spec new!(keyword() | map() | t()) :: t()
    @spec new(keyword() | map() | t()) :: {:error, Exception.t()} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @spec validate(term()) :: {:error, Exception.t()} | {:ok, t()}
    @struct data: :optional, definition: :required, metadata: :optional, status: :optional
    @type t() :: %Jidoka.UI.Projection{
            data: map(),
            definition: %Jidoka.UI.Definition{
              catalog: term(),
              description: term(),
              intents: term(),
              metadata: term(),
              name: term(),
              nodes: term(),
              root: term(),
              vsn: term()
            },
            metadata: map(),
            status: :busy | :complete | :error | :ready | :waiting
          }
  end

  public_api Jidoka.UI.Projection.Flow do
    @spec authoring_contract() :: map()
    @spec compiled() :: Runic.Workflow.t()
    @spec description() :: String.t() | nil
    @spec flow() :: Jido.Flow.t()
    @spec name() :: String.t()
    @spec output_schema() :: Jido.Action.schema()
    @spec run(map(), map()) :: Jido.Exec.exec_result()
    @spec schema() :: Jido.Action.schema()
    @spec step_action(String.t() | atom()) :: module()
    @spec validate_output(Jido.Action.Output.t() | map()) ::
            {:error, Jido.Error.ValidationError.t()} | {:ok, Jido.Action.Output.t() | map()}
    @spec validate_params(term()) :: {:error, term()} | {:ok, map()}
  end

  public_api Jidoka.UI.Recipe do
    @macro block: 2
    @spec from_json(Jidoka.UI.Authoring.t(), binary()) ::
            {:error, term()} | {:ok, Jidoka.UI.Definition.t()}
    @spec schema(Jidoka.UI.Authoring.t()) :: map()
  end

  public_api Jidoka.UI.Recipes do
    @spec all() :: [module()]
  end

  public_api Jidoka.UI.Recipes.ApprovalReview do
    @function project: 1
    @spec catalog() :: Jidoka.UI.SurfaceCatalog.t()
    @spec definition() :: Jidoka.UI.Definition.t()
    @spec instantiate(Jidoka.UI.Projection.t(), keyword()) ::
            {:error, Exception.t()} | {:ok, Jidoka.UI.Region.t()}
    @spec project(map(), keyword()) :: {:error, Exception.t()} | {:ok, Jidoka.UI.Projection.t()}
    @spec recipe() :: map()
  end

  public_api Jidoka.UI.Recipes.DecisionLog do
    @function project: 1
    @spec catalog() :: Jidoka.UI.SurfaceCatalog.t()
    @spec definition() :: Jidoka.UI.Definition.t()
    @spec instantiate(Jidoka.UI.Projection.t(), keyword()) ::
            {:error, Exception.t()} | {:ok, Jidoka.UI.Region.t()}
    @spec project(map(), keyword()) :: {:error, Exception.t()} | {:ok, Jidoka.UI.Projection.t()}
    @spec recipe() :: map()
  end

  public_api Jidoka.UI.Recipes.InferenceSettings do
    @function project: 1
    @spec catalog() :: Jidoka.UI.SurfaceCatalog.t()
    @spec definition() :: Jidoka.UI.Definition.t()
    @spec instantiate(Jidoka.UI.Projection.t(), keyword()) ::
            {:error, Exception.t()} | {:ok, Jidoka.UI.Region.t()}
    @spec project(map(), keyword()) :: {:error, Exception.t()} | {:ok, Jidoka.UI.Projection.t()}
    @spec recipe() :: map()
  end

  public_api Jidoka.UI.Recipes.RecordWorkbench do
    @function project: 1
    @spec catalog() :: Jidoka.UI.SurfaceCatalog.t()
    @spec definition() :: Jidoka.UI.Definition.t()
    @spec instantiate(Jidoka.UI.Projection.t(), keyword()) ::
            {:error, Exception.t()} | {:ok, Jidoka.UI.Region.t()}
    @spec project(map(), keyword()) :: {:error, Exception.t()} | {:ok, Jidoka.UI.Projection.t()}
    @spec recipe() :: map()
  end

  public_api Jidoka.UI.Recipes.SmallChatRoom do
    @function project: 1
    @spec catalog() :: Jidoka.UI.SurfaceCatalog.t()
    @spec definition() :: Jidoka.UI.Definition.t()
    @spec instantiate(Jidoka.UI.Projection.t(), keyword()) ::
            {:error, Exception.t()} | {:ok, Jidoka.UI.Region.t()}
    @spec project(map(), keyword()) :: {:error, Exception.t()} | {:ok, Jidoka.UI.Projection.t()}
    @spec recipe() :: map()
  end

  public_api Jidoka.UI.RecordDetail do
    @spec details(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.RecordEditor do
    @spec field_form(map()) :: Phoenix.LiveView.Rendered.t()
    @spec inline(map()) :: Phoenix.LiveView.Rendered.t()
    @spec record_form(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Region do
    @spec catalog(t()) :: String.t()
    @spec child_regions(t()) :: [String.t()]
    @spec new!(keyword() | map() | t()) :: t()
    @spec new(keyword() | map() | t()) :: {:error, Exception.t()} | {:ok, t()}
    @spec root(t()) :: Jidoka.UI.Node.t()
    @spec schema() :: Zoi.schema()
    @spec validate(term()) :: {:error, Exception.t()} | {:ok, t()}
    @struct actions: :optional,
            data: :optional,
            definition: :required,
            id: :required,
            metadata: :optional,
            nodes: :optional,
            owner: :required,
            revision: :required,
            status: :optional
    @type t() :: %Jidoka.UI.Region{
            actions: %{
              optional(binary()) => %Jidoka.UI.Region.Action{
                accepts: term(),
                event: term(),
                id: term(),
                input: term(),
                risk: term()
              }
            },
            data: map(),
            definition: %Jidoka.UI.Definition{
              catalog: term(),
              description: term(),
              intents: term(),
              metadata: term(),
              name: term(),
              nodes: term(),
              root: term(),
              vsn: term()
            },
            id: binary(),
            metadata: map(),
            nodes: %{
              optional(binary()) => %Jidoka.UI.Node{
                children: term(),
                component: term(),
                events: term(),
                id: term(),
                props: term()
              }
            },
            owner: %Jido.Agent.Address{id: term(), namespace: term(), partition: term()},
            revision: integer(),
            status: :busy | :complete | :error | :ready | :waiting
          }
  end

  public_api Jidoka.UI.Region.Action do
    @spec new!(keyword() | map() | t()) :: t()
    @spec new(keyword() | map() | t()) :: {:error, Jidoka.UI.Error.t()} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @spec validate(term()) :: {:error, Jidoka.UI.Error.t()} | {:ok, t()}
    @struct accepts: :optional, event: :required, id: :required, input: :optional, risk: :optional
    @type t() :: %Jidoka.UI.Region.Action{
            accepts: [binary()],
            event: binary(),
            id: binary(),
            input: map(),
            risk: :guarded | :local | :normal
          }
  end

  public_api Jidoka.UI.Release do
    @function definition!: 1
    @function definition: 1
    @function open: 1
    @spec decode(map()) :: {:error, Exception.t()} | {:ok, t()}
    @spec decode_json(String.t()) :: {:error, Exception.t()} | {:ok, t()}
    @spec definition!(t(), keyword()) :: Jidoka.UI.Definition.t()
    @spec definition(t(), keyword()) :: {:error, Exception.t()} | {:ok, Jidoka.UI.Definition.t()}
    @spec encode(t()) :: {:error, Exception.t()} | {:ok, map()}
    @spec encode_json(t()) :: {:error, Exception.t()} | {:ok, String.t()}
    @spec freeze(Jidoka.UI.Definition.t(), keyword()) :: {:error, Exception.t()} | {:ok, t()}
    @spec new!(keyword() | map() | t()) :: t()
    @spec new(keyword() | map() | t()) :: {:error, Exception.t()} | {:ok, t()}
    @spec open(map(), keyword()) :: {:error, Exception.t()} | {:ok, t(), Jidoka.UI.Definition.t()}
    @spec schema() :: Zoi.schema()
    @spec validate(term()) :: {:error, Exception.t()} | {:ok, t()}
    @struct application_id: :required,
            build_id: :required,
            catalog: :required,
            catalog_digest: :required,
            definition_version: :required,
            digest: :required,
            document: :required,
            id: :required,
            metadata: :optional,
            source: :optional
    @type t() :: %Jidoka.UI.Release{
            application_id: binary(),
            build_id: binary(),
            catalog: binary(),
            catalog_digest: binary(),
            definition_version: integer(),
            digest: binary(),
            document: map(),
            id: binary(),
            metadata: map(),
            source: map()
          }
  end

  public_api Jidoka.UI.Renderer do
    @callback render(Jidoka.UI.Surface.t(), keyword()) :: {:error, term()} | {:ok, term()}
  end

  public_api Jidoka.UI.Renderer.Text do
  end

  public_api Jidoka.UI.Review do
    @spec action_bar(map()) :: Phoenix.LiveView.Rendered.t()
    @spec approval_panel(map()) :: Phoenix.LiveView.Rendered.t()
    @spec artifact_inspector(map()) :: Phoenix.LiveView.Rendered.t()
    @spec confirmation_dialog(map()) :: Phoenix.LiveView.Rendered.t()
    @spec diff_viewer(map()) :: Phoenix.LiveView.Rendered.t()
    @spec evidence_panel(map()) :: Phoenix.LiveView.Rendered.t()
    @spec permission_scope(map()) :: Phoenix.LiveView.Rendered.t()
    @spec revision_summary(map()) :: Phoenix.LiveView.Rendered.t()
    @spec run_summary(map()) :: Phoenix.LiveView.Rendered.t()
    @spec tool_call_row(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Run do
    @spec directive_queue(map()) :: Phoenix.LiveView.Rendered.t()
    @spec plan(map()) :: Phoenix.LiveView.Rendered.t()
    @spec replay(map()) :: Phoenix.LiveView.Rendered.t()
    @spec run_comparison(map()) :: Phoenix.LiveView.Rendered.t()
    @spec run_timeline(map()) :: Phoenix.LiveView.Rendered.t()
    @spec signal_log(map()) :: Phoenix.LiveView.Rendered.t()
    @spec stream_controls(map()) :: Phoenix.LiveView.Rendered.t()
    @spec tool_call(map()) :: Phoenix.LiveView.Rendered.t()
    @spec trace_waterfall(map()) :: Phoenix.LiveView.Rendered.t()
    @spec tree_view(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Snapshot do
    @function open: 2
    @spec decode(map()) :: {:error, Exception.t()} | {:ok, t()}
    @spec encode(t()) :: {:error, Exception.t()} | {:ok, map()}
    @spec fetch_route(t(), String.t()) ::
            {:error, Jidoka.UI.Error.t()} | {:ok, Jidoka.UI.Snapshot.Route.t()}
    @spec freeze([Jidoka.UI.Snapshot.Route.t() | map()] | map(), keyword()) ::
            {:error, Exception.t()} | {:ok, t()}
    @spec new(keyword() | map() | t()) :: {:error, Exception.t()} | {:ok, t()}
    @spec open(map() | t(), String.t(), keyword()) :: {:error, Exception.t()} | {:ok, map()}
    @spec schema() :: Zoi.schema()
    @spec validate(term()) :: {:error, Exception.t()} | {:ok, t()}
    @struct application_id: :required,
            build_id: :required,
            catalog: :required,
            catalog_digest: :required,
            digest: :required,
            id: :required,
            metadata: :optional,
            routes: :required,
            source: :optional
    @type t() :: %Jidoka.UI.Snapshot{
            application_id: binary(),
            build_id: binary(),
            catalog: binary(),
            catalog_digest: binary(),
            digest: binary(),
            id: binary(),
            metadata: map(),
            routes: %{
              optional(binary()) => %Jidoka.UI.Snapshot.Route{
                id: term(),
                label: term(),
                path: term(),
                release: term()
              }
            },
            source: map()
          }
  end

  public_api Jidoka.UI.Snapshot.Route do
    @spec new(keyword() | map() | t()) :: {:error, Jidoka.UI.Error.t()} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @spec validate(term()) :: {:error, Jidoka.UI.Error.t()} | {:ok, t()}
    @struct id: :required, label: :required, path: :required, release: :required
    @type t() :: %Jidoka.UI.Snapshot.Route{
            id: binary(),
            label: binary(),
            path: binary(),
            release: %Jidoka.UI.Release{
              application_id: term(),
              build_id: term(),
              catalog: term(),
              catalog_digest: term(),
              definition_version: term(),
              digest: term(),
              document: term(),
              id: term(),
              metadata: term(),
              source: term()
            }
          }
  end

  public_api Jidoka.UI.Sources do
    @spec browser(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Surface do
    @function compose!: 2
    @function compose!: 3
    @function compose: 2
    @function compose: 3
    @spec compose!(String.t(), Jidoka.UI.Region.t(), [Jidoka.UI.Region.t()] | map(), keyword()) ::
            t()
    @spec compose(String.t(), Jidoka.UI.Region.t(), [Jidoka.UI.Region.t()] | map(), keyword()) ::
            {:error, Exception.t()} | {:ok, t()}
    @spec fetch_region(t(), String.t()) ::
            {:error, Jidoka.UI.Error.t()} | {:ok, Jidoka.UI.Region.t()}
    @spec new!(keyword() | map() | t()) :: t()
    @spec new(keyword() | map() | t()) :: {:error, Exception.t()} | {:ok, t()}
    @spec replace_region(t(), Jidoka.UI.Region.t()) :: {:error, Exception.t()} | {:ok, t()}
    @spec schema() :: Zoi.schema()
    @spec validate(term()) :: {:error, Exception.t()} | {:ok, t()}
    @struct catalog: :required,
            id: :required,
            metadata: :optional,
            regions: :optional,
            root_region: :required,
            status: :optional
    @type t() :: %Jidoka.UI.Surface{
            catalog: binary(),
            id: binary(),
            metadata: map(),
            regions: %{
              optional(binary()) => %Jidoka.UI.Region{
                actions: term(),
                data: term(),
                definition: term(),
                id: term(),
                metadata: term(),
                nodes: term(),
                owner: term(),
                revision: term(),
                status: term()
              }
            },
            root_region: binary(),
            status: :busy | :complete | :error | :ready | :waiting
          }
  end

  public_api Jidoka.UI.SurfaceCatalog do
    @function new!: 2
    @function new: 2
    @spec digest(module() | t()) :: {:error, Jidoka.UI.Error.t()} | {:ok, String.t()}
    @spec document(module() | t()) :: {:error, Jidoka.UI.Error.t()} | {:ok, map()}
    @spec fetch_capability(t(), String.t()) ::
            {:error, Jidoka.UI.Error.t()} | {:ok, Jidoka.UI.SurfaceCatalog.Capability.t()}
    @spec new!(String.t(), map(), map()) :: t()
    @spec new(String.t(), map(), map()) :: {:error, Jidoka.UI.Error.t()} | {:ok, t()}
    @spec resolve(String.t() | module() | t()) :: {:error, Jidoka.UI.Error.t()} | {:ok, t()}
    @spec validate_definition(t(), Jidoka.UI.Definition.t()) ::
            {:error, Jidoka.UI.Error.t()} | {:ok, Jidoka.UI.Definition.t()}
    @spec validate_region(t(), Jidoka.UI.Region.t()) ::
            {:error, Jidoka.UI.Error.t()} | {:ok, Jidoka.UI.Region.t()}
    @spec validate_surface(t(), Jidoka.UI.Surface.t()) ::
            {:error, Exception.t()} | {:ok, Jidoka.UI.Surface.t()}
    @struct capabilities: :required,
            components: :required,
            digest: :required,
            document: :required,
            id: :required
    @type t() :: %Jidoka.UI.SurfaceCatalog{
            capabilities: %{required(String.t()) => Jidoka.UI.SurfaceCatalog.Capability.t()},
            components: %{required(String.t()) => Zoi.schema()},
            digest: String.t(),
            document: map(),
            id: String.t()
          }
  end

  public_api Jidoka.UI.SurfaceCatalog.Basic do
    @spec catalog() :: Jidoka.UI.SurfaceCatalog.t()
  end

  public_api Jidoka.UI.SurfaceCatalog.Capability do
    @spec new!(keyword() | map() | t()) :: t()
    @spec new(keyword() | map() | t()) :: {:error, Jidoka.UI.Error.t()} | {:ok, t()}
    @spec validate(term()) :: {:error, Jidoka.UI.Error.t()} | {:ok, t()}
    @struct accepts: :optional, event: :required, id: :required, input: :optional, risk: :optional
    @type t() :: %Jidoka.UI.SurfaceCatalog.Capability{
            accepts: [binary()],
            event: binary(),
            id: binary(),
            input: map(),
            risk: :guarded | :local | :normal
          }
  end

  public_api Jidoka.UI.Table do
    @spec column_menu(map()) :: Phoenix.LiveView.Rendered.t()
    @spec data_table(map()) :: Phoenix.LiveView.Rendered.t()
    @spec hidden_columns([String.t()], map()) :: [String.t()]
    @spec row_menu(map()) :: Phoenix.LiveView.Rendered.t()
    @spec selection_checkbox(map()) :: Phoenix.LiveView.Rendered.t()
    @spec sort_header(map()) :: Phoenix.LiveView.Rendered.t()
    @spec table(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Theme do
    @function colors: 2
    @function roles: 0
    @function validate: 1
    @spec declarations(String.t() | map()) :: {:error, String.t()} | {:ok, String.t()}
    @spec default_palette() :: String.t()
    @spec edit(map(), map()) :: {:error, String.t()} | {:ok, map()}
    @spec editor(map()) :: Phoenix.LiveView.Rendered.t()
    @spec mode_switch(map()) :: Phoenix.LiveView.Rendered.t()
    @spec palette_label(String.t()) :: String.t()
    @spec palettes() :: [String.t()]
    @spec scope(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Tokens.Color do
    @spec args(String.t()) :: [String.t()]
    @spec contrast(t(), t()) :: float()
    @spec eval(String.t(), :dark | :light) :: :error | {:ok, t()}
    @spec over(t(), t()) :: t()
    @spec to_hex(t()) :: String.t()
    @type t() :: {float(), float(), float(), float()}
  end

  public_api Jidoka.UI.Tokens.Contrast do
    @function check: 0
    @function check_palette: 2
    @spec check(Jidoka.UI.Tokens.Stylesheet.palettes()) :: [result()]
    @spec check_palette(String.t(), Jidoka.UI.Tokens.Stylesheet.variables(), String.t() | nil) ::
            [
              result()
            ]
    @spec failures([result()]) :: [result()]
    @spec pairs() :: [{kind(), String.t(), String.t()}]
    @spec required(kind(), String.t()) :: float()
    @spec to_markdown([result()]) :: String.t()
    @type kind() :: :decorative | :text | :ui
    @type result() :: %{
            palette: String.t(),
            mode: :dark | :light,
            kind: kind(),
            foreground: String.t(),
            background: String.t(),
            ratio: float(),
            required: float(),
            pass: boolean(),
            gating: boolean()
          }
  end

  public_api Jidoka.UI.Tokens.Lint do
    @function default_paths: 0
    @spec default_paths(Path.t()) :: [Path.t()]
    @spec scan([Path.t()]) :: [{Path.t(), pos_integer(), String.t()}]
  end

  public_api Jidoka.UI.Tokens.Source do
    @function load: 0
    @function outputs: 1
    @function paths: 0
    @spec bootstrap(String.t()) :: source()
    @spec group(String.t()) :: String.t()
    @spec load(Path.t()) :: source()
    @spec outputs(source(), Path.t()) :: [{Path.t(), String.t()}]
    @spec paths(Path.t()) :: paths()
    @spec resolve(source()) :: %{required(String.t()) => Jidoka.UI.Tokens.Stylesheet.palettes()}
    @spec to_css(source()) :: String.t()
    @spec to_html(source()) :: String.t()
    @spec to_json(source()) :: String.t()
    @type paths() :: %{source: Path.t(), css: Path.t(), json: Path.t(), html: Path.t()}
    @type source() :: %{required(String.t()) => term()}
  end

  public_api Jidoka.UI.Tokens.Stylesheet do
    @function read: 0
    @function substitute: 2
    @function tokens: 0
    @spec classify(String.t()) :: selector()
    @spec declarations(String.t()) :: [{String.t(), String.t()}]
    @spec default_path() :: Path.t()
    @spec palettes() :: [String.t()]
    @spec read(Path.t()) :: String.t()
    @spec resolve(palettes(), String.t(), String.t(), :dark | :light) ::
            Jidoka.UI.Tokens.Color.t()
    @spec rules(String.t()) :: [{String.t(), String.t()}]
    @spec substitute(String.t(), variables(), non_neg_integer()) :: String.t()
    @spec tokens(String.t()) :: palettes()
    @type palettes() :: %{required(String.t()) => variables()}
    @type selector() :: :base | :other | {:palette, String.t()} | {:surfaces, [String.t()]}
    @type variables() :: %{required(String.t()) => String.t()}
  end

  public_api Jidoka.UI.Tokens.Vision do
    @function delta_e: 2
    @spec delta_e(Jidoka.UI.Tokens.Color.t(), Jidoka.UI.Tokens.Color.t(), kind()) :: float()
    @spec kinds() :: [kind()]
    @type kind() :: :deuteranopia | :normal | :protanopia | :tritanopia
  end

  public_api Jidoka.UI.Upload do
    @spec ingestion_run(map()) :: Phoenix.LiveView.Rendered.t()
    @spec queue(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UI.Workspace do
    @spec browser_view(map()) :: Phoenix.LiveView.Rendered.t()
    @spec connector_list(map()) :: Phoenix.LiveView.Rendered.t()
    @spec shell_session(map()) :: Phoenix.LiveView.Rendered.t()
    @spec workflow_canvas(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Jidoka.UIWeb.Components.Icon do
    @spec icon(map()) :: Phoenix.LiveView.Rendered.t()
  end

  public_api Mix.Tasks.JidokaUi.Contrast do
  end

  public_api Mix.Tasks.JidokaUi.LintColors do
  end

  public_api Mix.Tasks.JidokaUi.Scores do
  end

  public_api Mix.Tasks.JidokaUi.Tokens do
  end
end
