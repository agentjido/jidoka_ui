defmodule Jidoka.UI.Builder.Lifecycle do
  @moduledoc false

  alias Jido.Agent.Directive
  alias Jido.Signal
  alias Jidoka.UI.Authoring.Codec
  alias Jidoka.UI.{Definition, Error, Release, SurfaceCatalog}

  @typep transition :: {:ok, map(), list()} | {:error, term()}

  # Keep the field order in the exported schema and validation errors.
  @start_schema Zoi.object(
                  source: Zoi.map() |> Zoi.default(%{}),
                  catalog: Zoi.string() |> Zoi.min(1),
                  application_id: Zoi.string() |> Zoi.min(1),
                  goal: Zoi.string() |> Zoi.min(1),
                  source_state_revision:
                    Zoi.integer() |> Zoi.min(0) |> Zoi.nullable() |> Zoi.default(nil)
                )
  @propose_schema Zoi.object(%{candidate: Zoi.map()})
  @freeze_schema Zoi.object(%{metadata: Zoi.map() |> Zoi.default(%{})})
  @activate_schema Zoi.object(%{
                     release_id: Zoi.string() |> Zoi.min(1) |> Zoi.nullable() |> Zoi.default(nil)
                   })

  @doc false
  @spec start_schema() :: Zoi.schema()
  def start_schema, do: @start_schema

  @doc false
  @spec propose_schema() :: Zoi.schema()
  def propose_schema, do: @propose_schema

  @doc false
  @spec freeze_schema() :: Zoi.schema()
  def freeze_schema, do: @freeze_schema

  @doc false
  @spec activate_schema() :: Zoi.schema()
  def activate_schema, do: @activate_schema

  @doc false
  @spec begin_build(map(), map()) :: transition()
  def begin_build(input, context) do
    with {:ok, _catalog} <- resolve_catalog(input.catalog, context) do
      state = context.agent_state

      build = %{
        "id" => context.signal.id,
        "application_id" => input.application_id,
        "goal" => input.goal,
        "catalog" => input.catalog,
        "source" => input.source,
        "source_state_revision" => input.source_state_revision
      }

      next = %{
        state
        | status: "drafting",
          build: build,
          proposal_revision: 0,
          draft: %{},
          definition: nil,
          diagnostics: [],
          release: nil
      }

      {:ok, next, emit("build.started", next, %{}, context)}
    end
  end

  @doc false
  @spec record_draft(map(), map()) :: transition()
  def record_draft(candidate, context) do
    state = context.agent_state

    with :ok <- allow_status(state, ["drafting", "invalid", "valid"], "propose a candidate") do
      next = %{
        state
        | status: "drafting",
          proposal_revision: state.proposal_revision + 1,
          draft: candidate,
          definition: nil,
          diagnostics: [],
          release: nil
      }

      {:ok, %{state: next}, emit("candidate.proposed", next, %{}, context)}
    end
  end

  @doc false
  @spec validate_draft(map(), map()) :: transition()
  def validate_draft(state, context) do
    with {:ok, catalog} <- resolve_catalog(state.build["catalog"], context) do
      case Jidoka.UI.define(state.draft, catalog: catalog) do
        {:ok, definition} -> accept_definition(state, definition, context)
        {:error, error} -> reject_definition(state, error, context)
      end
    end
  end

  @doc false
  @spec freeze_release(map(), map()) :: transition()
  def freeze_release(metadata, context) do
    state = context.agent_state

    with :ok <- allow_status(state, ["valid"], "freeze a Release"),
         {:ok, catalog} <- resolve_catalog(state.build["catalog"], context),
         {:ok, definition} <- decode_definition(state.definition),
         {:ok, definition} <- Jidoka.UI.define(definition, catalog: catalog),
         {:ok, release} <-
           Release.freeze(definition,
             application_id: state.build["application_id"],
             build_id: state.build["id"],
             catalog: catalog,
             source: source_metadata(state.build),
             metadata: metadata
           ) do
      next = %{state | status: "frozen", release: release}

      {:ok, %{state: next},
       emit(
         "release.frozen",
         next,
         %{"release_id" => release.id, "digest" => release.digest},
         context
       )}
    end
  end

  @doc false
  @spec store_release(map(), map()) :: transition()
  def store_release(state, context) do
    release = state.release
    next = %{state | releases: Map.put(state.releases, release.id, release)}
    {:ok, %{state: next}, emit("release.stored", next, %{"release_id" => release.id}, context)}
  end

  @doc false
  @spec activate_release(map(), map()) :: transition()
  def activate_release(input, context) do
    state = context.agent_state
    release_id = input.release_id || current_release_id(state)

    case Map.fetch(state.releases, release_id) do
      {:ok, release} ->
        next = %{state | active_release_id: release.id}
        {:ok, next, emit("release.activated", next, %{"release_id" => release.id}, context)}

      :error ->
        invalid(:unknown_release, "Builder cannot activate an unknown Release", %{
          release_id: release_id
        })
    end
  end

  @doc false
  @spec resolve_catalog(String.t(), map()) :: {:ok, SurfaceCatalog.t()} | {:error, Error.t()}
  def resolve_catalog(id, context) when is_binary(id) do
    catalogs = get_in(context, [:jidoka_ui, :catalogs]) || %{}

    case Map.get(catalogs, id) do
      nil -> SurfaceCatalog.resolve(id)
      catalog -> matching_catalog(id, catalog)
    end
  end

  defp accept_definition(state, definition, context) do
    case encode_definition(definition) do
      {:ok, document} ->
        next = %{state | status: "valid", definition: document, diagnostics: []}
        {:ok, %{state: next}, emit("candidate.validated", next, %{}, context)}

      {:error, error} ->
        {:error, error}
    end
  end

  defp reject_definition(state, error, context) do
    diagnostic = diagnostic(error)
    next = %{state | status: "invalid", definition: nil, diagnostics: [diagnostic]}

    {:ok, %{state: next},
     emit("candidate.rejected", next, %{"diagnostic" => diagnostic}, context)}
  end

  defp encode_definition(%Definition{} = definition) do
    Jido.Codec.encode(definition,
      codec: Codec,
      catalog: Jido.Catalog.new!([])
    )
  end

  defp decode_definition(document) do
    case Jido.Codec.decode(document,
           codec: Codec,
           catalog: Jido.Catalog.new!([])
         ) do
      {:ok, %Definition{} = definition} ->
        {:ok, definition}

      {:error, issues} ->
        invalid(:invalid_builder_definition, "Builder Definition cannot be decoded", %{
          issues: issues
        })
    end
  end

  @doc false
  @spec matching_catalog(String.t(), SurfaceCatalog.t() | module() | String.t()) ::
          {:ok, SurfaceCatalog.t()} | {:error, Error.t()}
  def matching_catalog(id, catalog) do
    with {:ok, catalog} <- SurfaceCatalog.resolve(catalog) do
      if catalog.id == id do
        {:ok, catalog}
      else
        invalid(:catalog_mismatch, "Builder Catalog does not match the build", %{
          expected: id,
          actual: catalog.id
        })
      end
    end
  end

  defp allow_status(state, allowed, operation) do
    if state.status in allowed do
      :ok
    else
      invalid(
        :invalid_builder_transition,
        "Builder cannot #{operation} from its current state",
        %{
          status: state.status,
          allowed: allowed
        }
      )
    end
  end

  defp current_release_id(%{release: %Release{id: id}}), do: id
  defp current_release_id(_state), do: nil

  defp source_metadata(build) do
    %{
      "input" => build["source"],
      "state_revision" => build["source_state_revision"]
    }
  end

  defp diagnostic(error) do
    %{
      "code" => error |> Map.get(:code, :validation_failed) |> to_string(),
      "message" => Exception.message(error),
      "path" => error |> Map.get(:path, []) |> Enum.map(&to_string/1),
      "details" => error |> Map.get(:details, %{}) |> portable_detail()
    }
  end

  defp portable_detail(value)
       when is_nil(value) or is_boolean(value) or is_number(value) or is_binary(value),
       do: value

  defp portable_detail(value) when is_atom(value), do: Atom.to_string(value)
  defp portable_detail(values) when is_list(values), do: Enum.map(values, &portable_detail/1)

  defp portable_detail(value) when is_map(value) and not is_struct(value) do
    Map.new(value, fn {key, item} -> {to_string(key), portable_detail(item)} end)
  end

  defp portable_detail(value), do: inspect(value)

  defp emit(stage, state, data, context) do
    case get_in(context, [:jidoka_ui, :dispatch]) do
      nil ->
        []

      dispatch ->
        signal =
          Signal.new!(
            "jido.ui.builder.#{stage}",
            Map.merge(
              %{
                "application_id" => state.build["application_id"],
                "build_id" => state.build["id"],
                "status" => state.status,
                "proposal_revision" => state.proposal_revision
              },
              data
            ),
            source: "/jido/ui/builder"
          )

        [Directive.emit(signal, dispatch)]
    end
  end

  defp invalid(code, message, details) do
    {:error, Error.new(code, message, details: details)}
  end
end
