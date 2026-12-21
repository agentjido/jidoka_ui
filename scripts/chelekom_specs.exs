# Run after formatting. A component can have several function clauses.
for path <- Path.wildcard("lib/jidoka_ui_web/components/**/*.ex") do
  source = File.read!(path)

  specs =
    for [_, name] <- Regex.scan(~r/^  def (\w+)\(.*\bassigns\)/m, source), into: %{} do
      {name, "(map()) :: Phoenix.LiveView.Rendered.t()"}
    end

  {source_with_types, specs} =
    if Path.basename(path) == "badge.ex" do
      signature = "(command(), String.t()) :: command()"

      types = ~S"""
        @typedoc "A LiveView command that can be combined with other badge actions."
        @type command :: %JS{}

      """

      typed =
        if String.contains?(source, "@type command ::") do
          source
        else
          String.replace(source, "  @icon_positions [", types <> "  @icon_positions [",
            global: false
          )
        end

      {typed, Map.merge(specs, %{"show_badge" => signature, "hide_badge" => signature})}
    else
      {source, specs}
    end

  updated =
    Enum.reduce(specs, source_with_types, fn {name, signature}, text ->
      head = "  def #{name}("
      spec = "  @spec #{name}("

      cond do
        String.contains?(text, spec) ->
          text

        String.contains?(text, head) ->
          String.replace(text, head, "  @spec #{name}#{signature}\n#{head}", global: false)

        true ->
          raise "Missing #{name} in #{path}"
      end
    end)

  if source != updated, do: File.write!(path, updated)
end
