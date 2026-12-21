defmodule Jidoka.UI.Tokens.Vision do
  @moduledoc """
  Simulates color vision deficiency and measures color difference.

  The simulation uses the Machado, Oliveira, and Fernandes (2009) matrices
  at full severity on linear sRGB. The difference is CIE76 ΔE in CIELAB.
  """

  @matrices %{
    normal: [[1, 0, 0], [0, 1, 0], [0, 0, 1]],
    protanopia: [
      [0.152286, 1.052583, -0.204868],
      [0.114503, 0.786281, 0.099216],
      [-0.003882, -0.048116, 1.051998]
    ],
    deuteranopia: [
      [0.367322, 0.860646, -0.227968],
      [0.280085, 0.672501, 0.047413],
      [-0.011820, 0.042940, 0.968881]
    ],
    tritanopia: [
      [1.255528, -0.076749, -0.178779],
      [-0.078411, 0.930809, 0.147602],
      [0.004733, 0.691367, 0.303900]
    ]
  }

  @type kind :: :normal | :protanopia | :deuteranopia | :tritanopia

  @doc "List the vision profiles available for color comparisons."
  @spec kinds() :: [kind()]
  def kinds, do: Map.keys(@matrices)

  @doc "Returns the CIE76 color difference of two colors as one kind of viewer sees them."
  @spec delta_e(Jidoka.UI.Tokens.Color.t(), Jidoka.UI.Tokens.Color.t(), kind()) :: float()
  def delta_e(a, b, kind \\ :normal) do
    [l1, a1, b1] = a |> simulate(kind) |> lab()
    [l2, a2, b2] = b |> simulate(kind) |> lab()
    :math.sqrt(:math.pow(l1 - l2, 2) + :math.pow(a1 - a2, 2) + :math.pow(b1 - b2, 2))
  end

  defp simulate({r, g, b, _a}, kind) do
    lin = Enum.map([r, g, b], &linear/1)

    @matrices
    |> Map.fetch!(kind)
    |> Enum.map(fn row ->
      row
      |> Enum.zip(lin)
      |> Enum.map(fn {m, c} -> m * c end)
      |> Enum.sum()
      |> max(0.0)
      |> min(1.0)
    end)
  end

  defp linear(c), do: if(c <= 0.04045, do: c / 12.92, else: :math.pow((c + 0.055) / 1.055, 2.4))

  defp lab([r, g, b]) do
    x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047
    y = 0.2126 * r + 0.7152 * g + 0.0722 * b
    z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883
    [fx, fy, fz] = Enum.map([x, y, z], &f/1)
    [116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)]
  end

  defp f(t), do: if(t > 216 / 24_389, do: :math.pow(t, 1 / 3), else: (24_389 / 27 * t + 16) / 116)
end
