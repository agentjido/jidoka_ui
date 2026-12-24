defmodule Jidoka.UI.Agent.Projector do
  @moduledoc "Projects Agent state, then adds its trusted committed boundary."

  alias Jidoka.UI.{Error, Projection, Region}

  @callback project(Jido.Agent.instance(), map()) ::
              {:ok, Projection.t()} | {:error, term()}

  @doc """
  Runs a Projector and makes its Agent-owned Region.

  Options are `:context` (passed to the Projector), `:id` and `:catalog`.
  A Projector error that is not an exception is wrapped in a
  `Jidoka.UI.Error` with code `:projector_failed` and the reason in `details`.
  """
  @spec instantiate(
          module(),
          Jido.Agent.instance(),
          Jido.Agent.Address.t(),
          non_neg_integer(),
          keyword()
        ) ::
          {:ok, Region.t()} | {:error, Exception.t()}
  def instantiate(module, agent, owner, revision, opts \\ []) do
    case project(module, agent, owner, revision, opts) do
      {:error, reason} when not is_exception(reason) ->
        {:error,
         Error.new(:projector_failed, "Projector returned an error", details: %{reason: reason})}

      result ->
        result
    end
  end

  @doc "Runs a Projector and makes its Agent-owned Region."
  @deprecated "Use instantiate/5, which always returns an exception on error"
  @spec project(
          module(),
          Jido.Agent.instance(),
          Jido.Agent.Address.t(),
          non_neg_integer(),
          keyword()
        ) ::
          {:ok, Region.t()} | {:error, term()}
  def project(module, %Jido.Agent{} = agent, %Jido.Agent.Address{} = owner, revision, opts \\ [])
      when is_atom(module) and is_integer(revision) and revision >= 0 and is_list(opts) do
    context = Keyword.get(opts, :context, %{})

    with {:ok, %Projection{} = projection} <- module.project(agent, context),
         {:ok, projection} <- Projection.validate(projection) do
      Jidoka.UI.instantiate(projection,
        owner: owner,
        revision: revision,
        id: Keyword.get(opts, :id, projection.definition.name),
        catalog: Keyword.get(opts, :catalog)
      )
    else
      {:ok, value} ->
        {:error,
         Error.new(:invalid_projection, "Projector did not return a Projection",
           details: %{value: value}
         )}

      {:error, _reason} = error ->
        error
    end
  end
end
