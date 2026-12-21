defmodule Jidoka.UI.Tokens.Color do
  @moduledoc """
  Evaluates the CSS color syntax that the Jidoka UI token blocks use.

  It supports hex, `hsl()`, `rgb()`, the keywords `white`, `black`, and
  `transparent`, `light-dark()`, and `color-mix(in srgb, ...)`. Colors are
  `{r, g, b, a}` tuples with channels from 0.0 to 1.0.
  """

  @type t :: {float, float, float, float}

  @named %{
    "white" => {1.0, 1.0, 1.0, 1.0},
    "black" => {0.0, 0.0, 0.0, 1.0},
    "transparent" => {0.0, 0.0, 0.0, 0.0}
  }

  @doc "Evaluates one color expression. `mode` is `:light` or `:dark`."
  @spec eval(String.t(), :light | :dark) :: {:ok, t} | :error
  def eval(text, mode) do
    {:ok, do_eval(String.trim(text), mode)}
  rescue
    _error -> :error
  end

  defp do_eval("light-dark(" <> _ = text, mode) do
    [light, dark] = args(text)
    do_eval(if(mode == :light, do: light, else: dark), mode)
  end

  defp do_eval("color-mix(" <> _ = text, mode) do
    ["in srgb" | colors] = args(text)
    [{a, pa}, {b, pb}] = Enum.map(colors, &mix_part(&1, mode))

    {pa, pb} =
      case {pa, pb} do
        {nil, nil} -> {0.5, 0.5}
        {nil, pb} -> {1 - pb, pb}
        {pa, nil} -> {pa, 1 - pa}
        both -> both
      end

    mix(a, b, pa / (pa + pb))
  end

  defp do_eval("hsl(" <> _ = text, _mode) do
    {[h, s, l], alpha} = channels(text)
    {r, g, b} = hsl_to_rgb(number(h), number(s) / 100, number(l) / 100)
    {r, g, b, alpha}
  end

  defp do_eval("rgb(" <> _ = text, _mode) do
    {[r, g, b], alpha} = channels(text)
    {number(r) / 255, number(g) / 255, number(b) / 255, alpha}
  end

  defp do_eval("#" <> hex, _mode) do
    hex =
      case String.length(hex) do
        3 -> hex |> String.graphemes() |> Enum.map_join(&(&1 <> &1))
        6 -> hex
      end

    <<r::binary-size(2), g::binary-size(2), b::binary-size(2)>> = hex
    {byte(r), byte(g), byte(b), 1.0}
  end

  defp do_eval(name, _mode), do: Map.fetch!(@named, name)

  defp mix_part(part, mode) do
    case Regex.run(~r/^(.*?)\s+(-?[\d.]+)%$/, String.trim(part)) do
      [_, color, pct] -> {do_eval(color, mode), number(pct) / 100}
      nil -> {do_eval(String.trim(part), mode), nil}
    end
  end

  # Mixes in premultiplied sRGB, as CSS Color 5 specifies.
  defp mix({r1, g1, b1, a1}, {r2, g2, b2, a2}, p) do
    q = 1 - p
    a = a1 * p + a2 * q

    if a == 0 do
      {0.0, 0.0, 0.0, 0.0}
    else
      {(r1 * a1 * p + r2 * a2 * q) / a, (g1 * a1 * p + g2 * a2 * q) / a,
       (b1 * a1 * p + b2 * a2 * q) / a, a}
    end
  end

  @doc "Splits the top-level comma arguments of a function call."
  @spec args(String.t()) :: [String.t()]
  def args(text) do
    inner = text |> String.replace(~r/^[a-z-]+\(/, "") |> String.replace(~r/\)\s*$/, "")

    {parts, current, _depth} =
      inner
      |> String.graphemes()
      |> Enum.reduce({[], "", 0}, fn
        "(", {parts, cur, d} -> {parts, cur <> "(", d + 1}
        ")", {parts, cur, d} -> {parts, cur <> ")", d - 1}
        ",", {parts, cur, 0} -> {[cur | parts], "", 0}
        ch, {parts, cur, d} -> {parts, cur <> ch, d}
      end)

    Enum.reverse([current | parts]) |> Enum.map(&String.trim/1)
  end

  defp channels(text) do
    inner = text |> String.replace(~r/^[a-z]+\(/, "") |> String.replace(~r/\)\s*$/, "")

    {values, alpha} =
      case String.split(inner, "/") do
        [values, alpha] -> {values, alpha |> String.trim() |> alpha()}
        [values] -> {values, 1.0}
      end

    {values |> String.replace(",", " ") |> String.split(), alpha}
  end

  defp alpha(text) do
    if String.ends_with?(text, "%"), do: number(text) / 100, else: number(text)
  end

  defp number(text) do
    {value, _rest} =
      text |> String.trim_trailing("%") |> String.replace(~r/deg$/, "") |> Float.parse()

    value
  end

  defp byte(hex), do: String.to_integer(hex, 16) / 255

  defp hsl_to_rgb(h, s, l) do
    c = (1 - abs(2 * l - 1)) * s
    hp = :math.fmod(h, 360) / 60
    x = c * (1 - abs(:math.fmod(hp, 2) - 1))
    m = l - c / 2

    {r, g, b} =
      cond do
        hp < 1 -> {c, x, 0}
        hp < 2 -> {x, c, 0}
        hp < 3 -> {0, c, x}
        hp < 4 -> {0, x, c}
        hp < 5 -> {x, 0, c}
        true -> {c, 0, x}
      end

    {r + m, g + m, b + m}
  end

  @doc "Puts a color with alpha over an opaque background."
  @spec over(t(), t()) :: t()
  def over({r, g, b, a}, {br, bg, bb, _}),
    do: {r * a + br * (1 - a), g * a + bg * (1 - a), b * a + bb * (1 - a), 1.0}

  @doc "Returns the WCAG 2 contrast ratio of two opaque colors."
  @spec contrast(t(), t()) :: float()
  def contrast(a, b) do
    [hi, lo] = Enum.sort([luminance(a), luminance(b)], :desc)
    (hi + 0.05) / (lo + 0.05)
  end

  defp luminance({r, g, b, _}) do
    [r, g, b] =
      Enum.map([r, g, b], fn c ->
        if c <= 0.04045, do: c / 12.92, else: :math.pow((c + 0.055) / 1.055, 2.4)
      end)

    0.2126 * r + 0.7152 * g + 0.0722 * b
  end

  @doc "Formats an opaque color as lowercase hex, or a color with alpha as `rgb()`."
  @spec to_hex(t()) :: String.t()
  def to_hex({r, g, b, a}) when a >= 0.999 do
    "#" <> Enum.map_join([r, g, b], &hex_byte/1)
  end

  def to_hex({r, g, b, a}) do
    [r, g, b] = Enum.map([r, g, b], &round(&1 * 255))
    "rgb(#{r} #{g} #{b} / #{round(a * 100)}%)"
  end

  defp hex_byte(c),
    do:
      c
      |> Kernel.*(255)
      |> round()
      |> max(0)
      |> min(255)
      |> Integer.to_string(16)
      |> String.pad_leading(2, "0")
      |> String.downcase()
end
