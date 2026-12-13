defmodule JidokaUIStorybook.RootIndex do
  use PhoenixStorybook.Index

  def entry("component_library"), do: [name: "Component Library", index: -2]
  def entry("component_review"), do: [name: "Design System", index: -1]
  def entry("block_library"), do: [name: "Block Library", index: -3]
  def entry("block_examples"), do: [name: "Block Examples", index: 4]
  def entry("programmable"), do: [name: "Programmable UI", index: 1]
  def entry("programmable_blocks"), do: [name: "Programmable Blocks", index: 2]
  def entry("application_ui"), do: [name: "Application UI", index: 2]
  def entry("marketing_ui"), do: [name: "Marketing UI", index: 3]
  def entry("start_here"), do: [name: "Start Here", index: 5]
end
