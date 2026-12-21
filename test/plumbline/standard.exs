[
  %Plumbline.Standard.Requirement{
    id: "definition.topology",
    boundary: "Jidoka.UI.Definition.new/1",
    must: "Accept a connected node graph with shared children and reject invalid references.",
    cases: %{
      "shared" => "Accept two parents that share a child and an external region mount.",
      "cycle" => "Report the node that closes a cycle below the root.",
      "unreachable" => "Report the disconnected node.",
      "missing" => "Report the parent and the missing local child."
    }
  },
  %Plumbline.Standard.Requirement{
    id: "surface.topology",
    boundary: "Jidoka.UI.Surface.compose/3",
    must: "Verify the mounts between regions separately from the nodes in each region.",
    cases: %{
      "shared" => "Accept a child region mounted by two parents.",
      "cycle" => "Reject a region that mounts an ancestor.",
      "unreachable" => "Report a supplied region with no path from the root.",
      "missing" => "Report the region and the missing mount."
    }
  }
]
