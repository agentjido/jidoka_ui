defmodule Jidoka.UI.Chart do
  @moduledoc "Charts for small series of host-owned data."
  use Phoenix.Component

  alias Jidoka.UI.{Navigation, Table}

  @doc "Compares labeled values on a common scale. Bars for negative values extend to the left."
  attr(:title, :string, required: true)
  attr(:values, :list, required: true, doc: "Ordered list of {label, numeric_value} tuples.")
  attr(:empty_label, :string, default: "No values")
  attr(:format_value, :any, default: &String.Chars.to_string/1)

  attr(:series, :integer,
    default: nil,
    doc: "Optional categorical color, 1 to 8, from the data palette."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec bar_chart(map()) :: Phoenix.LiveView.Rendered.t()
  def bar_chart(assigns) do
    {minimum, maximum} = [0 | Enum.map(assigns.values, &elem(&1, 1))] |> Enum.min_max()
    range = maximum - minimum
    zero = if range == 0, do: 0, else: -minimum * 100 / range
    assigns = assign(assigns, range: range, zero: zero)

    ~H"""
    <figure class={["jidoka-bar-chart", @class]} data-series={@series} {@rest}>
      <figcaption>{@title}</figcaption>
      <p :if={@values == []} class="jidoka-summary-text">{@empty_label}</p>
      <ul :if={@values != []}>
        <li :for={{label, value} <- @values} style={bar_style(value, @range, @zero)}>
          <div class="jidoka-bar-chart__label">
            <span>{label}</span>
            <data value={value}>{@format_value.(value)}</data>
          </div>
          <span class="jidoka-bar-chart__track" aria-hidden="true"><span></span></span>
        </li>
      </ul>
    </figure>
    """
  end

  defp bar_style(value, range, zero) do
    width = if range == 0, do: 0, else: abs(value) * 100 / range
    start = if value < 0, do: zero - width, else: zero
    "--jidoka-bar-zero: #{zero}%; --jidoka-bar-start: #{start}%; --jidoka-bar-width: #{width}%"
  end

  @doc "Shows how nonnegative values divide a whole. The legend lists every value in text."
  attr(:title, :string, required: true)
  attr(:format_value, :any, default: &String.Chars.to_string/1)
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :segment, required: true do
    attr(:label, :string, required: true)
    attr(:value, :any, required: true, doc: "Nonnegative numeric value.")
    attr(:tone, :string, values: ~w(accent info success warning danger neutral))

    attr(:series, :integer,
      doc: "Categorical color, 1 to 8. Use it instead of a tone for categories."
    )
  end

  @spec distribution_chart(map()) :: Phoenix.LiveView.Rendered.t()
  def distribution_chart(assigns) do
    total = Enum.sum(for %{value: value} <- assigns.segment, value > 0, do: value)
    assigns = assign(assigns, :total, total)

    ~H"""
    <figure class={["jidoka-distribution", @class]} {@rest}>
      <figcaption>{@title}</figcaption>
      <div :if={@total > 0} class="jidoka-distribution__track" aria-hidden="true">
        <span
          :for={segment <- @segment}
          :if={segment.value > 0}
          data-tone={segment[:tone] || "neutral"}
          data-series={segment[:series]}
          style={"inline-size: #{100 * segment.value / @total}%"}
        ></span>
      </div>
      <ul>
        <li :for={segment <- @segment}>
          <span
            data-tone={segment[:tone] || "neutral"}
            data-series={segment[:series]}
            aria-hidden="true"
          ></span>
          {segment.label} <data value={segment.value}>{@format_value.(segment.value)}</data>
        </li>
      </ul>
    </figure>
    """
  end

  @doc "Shows a trend and provides the underlying values in a disclosure."
  attr(:title, :string, required: true)
  attr(:points, :list, required: true, doc: "Ordered list of {label, numeric_value} tuples.")
  attr(:label_heading, :string, default: "Period")
  attr(:value_heading, :string, default: "Value")
  attr(:empty_label, :string, default: "No data points")
  attr(:values_label, :string, default: "View chart data")

  attr(:series, :integer,
    default: nil,
    doc: "Optional categorical color, 1 to 8, from the data palette."
  )

  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec line_chart(map()) :: Phoenix.LiveView.Rendered.t()
  def line_chart(assigns) do
    assigns = assign(assigns, :coordinates, coordinates(assigns.points))

    ~H"""
    <figure class={["jidoka-line-chart", @class]} data-series={@series} {@rest}>
      <figcaption>{@title}</figcaption>
      <p :if={@coordinates == []} class="jidoka-summary-text">{@empty_label}</p>
      <svg :if={@coordinates != []} viewBox="0 0 300 96" aria-hidden="true">
        <path d="M 8 88 H 292 M 8 48 H 292 M 8 8 H 292" class="jidoka-line-chart__grid" />
        <polyline
          points={Enum.map_join(@coordinates, " ", fn {x, y} -> "#{x},#{y}" end)}
          class="jidoka-line-chart__line"
        />
        <circle :for={{x, y} <- @coordinates} cx={x} cy={y} r="3" />
      </svg>
      <Navigation.disclosure :if={@points != []}>
        <:summary>{@values_label}</:summary>
        <Table.table label={@title}>
          <thead>
            <tr>
              <th scope="col">{@label_heading}</th><th scope="col">{@value_heading}</th>
            </tr>
          </thead>
          <tbody>
            <tr :for={{label, value} <- @points}>
              <th scope="row">{label}</th><td>{value}</td>
            </tr>
          </tbody>
        </Table.table>
      </Navigation.disclosure>
    </figure>
    """
  end

  defp coordinates([]), do: []

  defp coordinates(points) do
    {min, max} = points |> Enum.map(&elem(&1, 1)) |> Enum.min_max()
    last = length(points) - 1

    for {{_label, value}, index} <- Enum.with_index(points) do
      x = if last == 0, do: 150, else: 8 + 284 * index / last
      y = if min == max, do: 48, else: 88 - 80 * (value - min) / (max - min)
      {x, y}
    end
  end
end
