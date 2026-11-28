defmodule JidokaUIStorybook.RootIndex do
  use PhoenixStorybook.Index

  def entry("component_review"), do: [name: "Design System", index: -1]
  def entry("application_ui"), do: [name: "Application UI", index: 2]
  def entry("marketing_ui"), do: [name: "Marketing UI", index: 3]
  def entry("start_here"), do: [name: "Start Here", index: 5]
end
