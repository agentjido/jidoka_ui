defmodule Jidoka.UI.Builder do
  @moduledoc """
  Public authoring boundary for persistent UI Builder Agents.

  A Builder Agent owns editable draft metadata and immutable Releases. An AI
  harness can use `authoring_packet/2` to produce or repair a candidate, then
  submit that candidate with `propose_signal/1`.
  """

  alias Jidoka.UI.Authoring.Properties
  alias Jidoka.UI.Builder.{Agent, Lifecycle, State}
  alias Jidoka.UI.{Error, Release, SurfaceCatalog}
  alias Jidoka.UI.JSON, as: UIJSON

  @build_schema Zoi.object(
                  %{
                    "id" => Zoi.string() |> Zoi.min(1),
                    "application_id" => Zoi.string() |> Zoi.min(1),
                    "goal" => Zoi.string() |> Zoi.min(1),
                    "catalog" => Zoi.string() |> Zoi.min(1),
                    "source" => Zoi.map(),
                    "source_state_revision" => Zoi.integer() |> Zoi.min(0) |> Zoi.nullable()
                  },
                  unrecognized_keys: :error
                )

  @doc "Returns a Signal that starts a new editable build."
  defdelegate start_signal(input), to: Agent, as: :start_signal

  @doc "Returns a Signal that proposes a complete candidate Definition."
  @spec propose_signal(map()) :: {:ok, Jido.Signal.t()} | {:error, term()}
  def propose_signal(candidate), do: Agent.propose_signal(%{candidate: candidate})

  @doc "Returns a Signal that freezes the current valid Definition."
  @spec freeze_signal(map()) :: {:ok, Jido.Signal.t()} | {:error, term()}
  def freeze_signal(metadata \\ %{}), do: Agent.freeze_signal(%{metadata: metadata})

  @doc "Returns a Signal that activates a stored Release."
  @spec activate_signal(String.t() | nil) :: {:ok, Jido.Signal.t()} | {:error, term()}
  def activate_signal(release_id \\ nil), do: Agent.activate_signal(%{release_id: release_id})

  @doc "Builds trusted execution context for one application Catalog."
  @spec catalog_context(SurfaceCatalog.t() | module(), keyword()) ::
          {:ok, map()} | {:error, Error.t()}
  def catalog_context(catalog, opts \\ [])

  def catalog_context(catalog, opts) when is_list(opts) do
    if Keyword.keyword?(opts) do
      with {:ok, resolved} <- SurfaceCatalog.resolve(catalog) do
        ui =
          %{catalogs: %{resolved.id => resolved}}
          |> maybe_put_dispatch(Keyword.get(opts, :dispatch))

        {:ok, %{jidoka_ui: ui}}
      end
    else
      invalid(:invalid_options, "Builder context options must be a keyword list", %{options: opts})
    end
  end

  def catalog_context(_catalog, opts) do
    invalid(:invalid_options, "Builder context options must be a keyword list", %{options: opts})
  end

  @doc "Builds trusted Catalog context or raises its error."
  @spec catalog_context!(SurfaceCatalog.t() | module(), keyword()) :: map()
  def catalog_context!(catalog, opts \\ []) do
    case catalog_context(catalog, opts) do
      {:ok, context} -> context
      {:error, error} -> raise error
    end
  end

  @doc "Returns portable Builder context for an external design harness."
  @spec authoring_packet(map(), SurfaceCatalog.t() | module()) ::
          {:ok, map()} | {:error, Error.t()}
  def authoring_packet(state, catalog) when is_map(state) do
    with {:ok, state} <- parse_builder_state(state),
         {:ok, build} <- authoring_build(state),
         {:ok, catalog} <- SurfaceCatalog.resolve(catalog),
         {:ok, catalog} <- Lifecycle.matching_catalog(build["catalog"], catalog),
         {:ok, catalog_document} <- authoring_catalog_document(catalog),
         {:ok, output_schema} <- output_schema(catalog) do
      packet = %{
        "application_id" => build["application_id"],
        "build_id" => build["id"],
        "goal" => build["goal"],
        "status" => state.status,
        "proposal_revision" => state.proposal_revision,
        "catalog" => catalog_document,
        "candidate" => state.draft,
        "diagnostics" => state.diagnostics,
        "output_schema" => output_schema
      }

      with :ok <- UIJSON.validate(packet), do: {:ok, packet}
    end
  end

  def authoring_packet(state, _catalog) do
    invalid(:invalid_builder_state, "Builder state must be a map", %{state: state})
  end

  @doc "Returns portable Builder context or raises its error."
  @spec authoring_packet!(map(), SurfaceCatalog.t() | module()) :: map()
  def authoring_packet!(state, catalog) do
    case authoring_packet(state, catalog) do
      {:ok, packet} -> packet
      {:error, error} -> raise error
    end
  end

  @doc "Returns the JSON Schema for one complete candidate Definition."
  @spec output_schema(SurfaceCatalog.t() | module()) :: {:ok, map()} | {:error, Error.t()}
  def output_schema(catalog), do: output_schema(catalog, [])

  @doc "Restricts each {component, property path} to host-approved binding paths."
  @spec output_schema(SurfaceCatalog.t() | module(), keyword()) ::
          {:ok, map()} | {:error, Error.t()}
  def output_schema(catalog, opts) do
    with {:ok, catalog} <- SurfaceCatalog.resolve(catalog) do
      schema =
        definition_output_schema(
          catalog,
          catalog.document["components"],
          Keyword.get(opts, :bindings, :any)
        )

      with :ok <- UIJSON.validate(schema), do: {:ok, schema}
    end
  end

  @doc "Validates and freezes one complete candidate through the Builder Agent lifecycle."
  @spec freeze_candidate(map(), keyword()) ::
          {:ok, %{release: Release.t(), state: map(), audit: map()}}
          | {:error, term()}
  def freeze_candidate(candidate, opts)
      when is_map(candidate) and not is_struct(candidate) and is_list(opts) do
    if Keyword.keyword?(opts) do
      with {:ok, application_id} <- builder_option(opts, :application_id),
           {:ok, goal} <- builder_option(opts, :goal),
           {:ok, catalog} <- builder_catalog(opts),
           {:ok, agent} <-
             Agent.instantiate(id: Keyword.get(opts, :agent_id, "ui-builder-#{unique_id()}")),
           context <- catalog_context!(catalog),
           {:ok, start_signal} <-
             Agent.start_signal(
               %{
                 application_id: application_id,
                 goal: goal,
                 catalog: catalog.id,
                 source: Keyword.get(opts, :source, %{}),
                 source_state_revision: Keyword.get(opts, :source_state_revision)
               },
               id: Keyword.get(opts, :build_id, unique_id())
             ),
           {:ok, started, _directives} <- Agent.cmd(agent, start_signal, context: context),
           {:ok, propose_signal} <- propose_signal(candidate),
           {:ok, proposed, _directives} <-
             Agent.cmd(started, propose_signal, context: context),
           :ok <- valid_candidate(proposed.state),
           {:ok, freeze_signal} <- freeze_signal(Keyword.get(opts, :metadata, %{})),
           {:ok, frozen, _directives} <-
             Agent.cmd(proposed, freeze_signal, context: context),
           {:ok, audit} <- audit_document(frozen.state) do
        {:ok, %{release: frozen.state.release, state: frozen.state, audit: audit}}
      end
    else
      invalid(:invalid_options, "Builder options must be a keyword list", %{options: opts})
    end
  end

  def freeze_candidate(_candidate, opts) do
    invalid(:invalid_builder_candidate, "Builder candidate and options are invalid", %{
      options: opts
    })
  end

  @doc "Returns a portable audit document for one Builder state."
  @spec audit_document(map()) :: {:ok, map()} | {:error, Error.t()}
  def audit_document(state) do
    with {:ok, state} <- parse_builder_state(state),
         {:ok, release} <- encode_optional_release(state.release) do
      document = %{
        "status" => state.status,
        "build" => state.build,
        "proposal_revision" => state.proposal_revision,
        "draft" => state.draft,
        "definition" => state.definition,
        "diagnostics" => state.diagnostics,
        "release" => release,
        "active_release_id" => state.active_release_id
      }

      with :ok <- UIJSON.validate(document), do: {:ok, document}
    end
  end

  @doc false
  defdelegate start_schema(), to: Lifecycle

  @doc false
  defdelegate propose_schema(), to: Lifecycle

  @doc false
  defdelegate freeze_schema(), to: Lifecycle

  @doc false
  defdelegate activate_schema(), to: Lifecycle

  @doc false
  defdelegate begin_build(input, context), to: Lifecycle

  @doc false
  defdelegate record_draft(candidate, context), to: Lifecycle

  @doc false
  defdelegate validate_draft(state, context), to: Lifecycle

  @doc false
  defdelegate freeze_release(metadata, context), to: Lifecycle

  @doc false
  defdelegate store_release(state, context), to: Lifecycle

  @doc false
  defdelegate activate_release(input, context), to: Lifecycle

  @doc false
  defdelegate resolve_catalog(id, context), to: Lifecycle

  defp builder_option(opts, key) do
    case Keyword.get(opts, key) do
      value when is_binary(value) and value != "" ->
        {:ok, value}

      value ->
        invalid(:invalid_options, "Builder option is required", %{option: key, value: value})
    end
  end

  defp builder_catalog(opts) do
    case Keyword.fetch(opts, :catalog) do
      {:ok, catalog} -> SurfaceCatalog.resolve(catalog)
      :error -> invalid(:invalid_options, "Builder Catalog is required", %{option: :catalog})
    end
  end

  defp valid_candidate(%{status: "valid"}), do: :ok

  defp valid_candidate(%{} = state) do
    invalid(:invalid_builder_candidate, "Builder candidate did not pass validation", %{
      status: state.status,
      diagnostics: state.diagnostics
    })
  end

  defp encode_optional_release(nil), do: {:ok, nil}
  defp encode_optional_release(%Release{} = release), do: Release.encode(release)

  defp maybe_put_dispatch(context, nil), do: context
  defp maybe_put_dispatch(context, dispatch), do: Map.put(context, :dispatch, dispatch)

  defp parse_builder_state(state) do
    case Zoi.parse(State.schema(), state) do
      {:ok, state} ->
        {:ok, state}

      {:error, issues} ->
        invalid(:invalid_builder_state, "Builder state is invalid", %{issues: issues})
    end
  end

  defp authoring_build(%{status: status, build: build})
       when status in ["drafting", "invalid", "valid"] do
    case Zoi.parse(@build_schema, build) do
      {:ok, build} ->
        {:ok, build}

      {:error, issues} ->
        invalid(:invalid_builder_state, "Builder build data is invalid", %{issues: issues})
    end
  end

  defp authoring_build(%{status: status}) do
    invalid(:invalid_builder_transition, "Builder cannot produce an authoring packet", %{
      status: status,
      allowed: ["drafting", "invalid", "valid"]
    })
  end

  defp authoring_catalog_document(catalog) do
    capabilities =
      Map.new(catalog.capabilities, fn {id, capability} ->
        {id,
         %{
           "accepts" => capability.accepts,
           "risk" => Atom.to_string(capability.risk)
         }}
      end)

    {:ok,
     %{
       "id" => catalog.id,
       "components" => catalog.document["components"],
       "capabilities" => capabilities
     }}
  end

  defp definition_output_schema(catalog, component_schemas, bindings) do
    child = %{
      "oneOf" => [
        %{"type" => "string", "minLength" => 1},
        %{
          "type" => "object",
          "additionalProperties" => false,
          "required" => ["kind", "id"],
          "properties" => %{
            "kind" => %{"enum" => ["node", "region"]},
            "id" => %{"type" => "string", "minLength" => 1}
          }
        }
      ]
    }

    node_variants =
      component_schemas
      |> Enum.sort_by(&elem(&1, 0))
      |> Enum.map(fn {id, document} ->
        props_schema = Properties.schema(document, id, bindings)

        required =
          if props_schema["required"] in [nil, []],
            do: ["component"],
            else: ["component", "props"]

        %{
          "type" => "object",
          "additionalProperties" => false,
          "required" => required,
          "properties" => %{
            "component" => %{"const" => id},
            "props" => props_schema,
            "children" => %{"type" => "array", "items" => child},
            "events" => %{
              "type" => "object",
              "additionalProperties" => %{"type" => "string", "minLength" => 1}
            }
          }
        }
      end)

    capability_ids = catalog.capabilities |> Map.keys() |> Enum.sort()

    %{
      "$schema" => "https://json-schema.org/draft/2020-12/schema",
      "type" => "object",
      "additionalProperties" => false,
      "required" => ["name", "catalog", "root", "nodes"],
      "properties" => %{
        "name" => %{"type" => "string", "minLength" => 1},
        "description" => %{"type" => ["string", "null"]},
        "vsn" => %{"type" => "integer", "minimum" => 1},
        "catalog" => %{"const" => catalog.id},
        "root" => %{"type" => "string", "minLength" => 1},
        "nodes" => %{
          "type" => "object",
          "minProperties" => 1,
          "propertyNames" => %{"type" => "string", "minLength" => 1},
          "additionalProperties" => %{"oneOf" => node_variants}
        },
        "intents" => %{
          "type" => "object",
          "propertyNames" => %{"type" => "string", "minLength" => 1},
          "additionalProperties" => intent_schema(capability_ids)
        },
        "metadata" => %{"type" => "object"}
      }
    }
  end

  defp intent_schema([]), do: %{"not" => %{}}

  defp intent_schema(capability_ids) do
    %{
      "type" => "object",
      "additionalProperties" => false,
      "required" => ["capability"],
      "properties" => %{
        "capability" => %{"enum" => capability_ids},
        "input" => %{"type" => "object"}
      }
    }
  end

  defp invalid(code, message, details) do
    {:error, Error.new(code, message, details: details)}
  end

  defp unique_id, do: :crypto.strong_rand_bytes(16) |> Base.url_encode64(padding: false)
end
