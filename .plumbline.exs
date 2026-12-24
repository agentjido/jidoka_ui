Code.require_file("checks/jidoka_ui.exs", __DIR__)

# The Jido standard, with the floors this project already enforced under
# Plumbline 0.7: 91% coverage, full Doctor coverage and the curated Credo rules.
[
  {:jido, coverage: 91, docs: 100, specs: 100},
  :plumbline_credo,
  {:behavior, requirements: ["definition.topology", "surface.topology"]},
  {:test_suite,
   topology: [
     file: "test/plumbline/behavior/topology_test.exs",
     scenarios: %{"shared" => 2, "cycle" => 2, "unreachable" => 2, "missing" => 2}
   ]},
  Jidoka.UI.Plumbline.Tokens,
  Jidoka.UI.Plumbline.Contrast,
  Jidoka.UI.Plumbline.RawColors
]
