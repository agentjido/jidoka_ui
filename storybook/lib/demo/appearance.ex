defmodule JidokaUIStorybook.Demo.Appearance do
  @moduledoc false
  @studio %{
    "version" => 1,
    "base" => "plum",
    "id" => "studio",
    "light" => %{
      "accent" => "#005f58",
      "accent-hover" => "#004b45",
      "on-accent" => "#ffffff",
      "accent-ink" => "#005f58",
      "focus" => "#006b64"
    },
    "dark" => %{
      "accent" => "#007e72",
      "accent-hover" => "#006459",
      "on-accent" => "#ffffff",
      "accent-ink" => "#78e2d3",
      "focus" => "#78e2d3"
    }
  }

  def studio, do: @studio
end
