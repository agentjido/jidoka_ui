# Jidoka UI examples

Use a checkout of this repository. The examples stay out of the Hex package.
Run the commands below from the repository root with Elixir 1.20 and OTP 29.

| Example | What to try | How to start |
| --- | --- | --- |
| [Northline](northline/README.md) | Follow an order to its support ticket in a full LiveView application. | `(cd examples/northline && mix deps.get --check-locked && mix phx.server)` |
| [Phoenix starter](phoenix/README.md) | Connect the stylesheet, hooks and a LiveView event on one page. | `(cd examples/phoenix && mix deps.get --check-locked && mix phx.server)` |
| [Static page](static/index.html) | Queue a sample run in a browser without a server. | Open the HTML file from the checkout. |
| [Blocks](blocks/definition.ex) | Compare the Elixir definition with [the JSON candidate](blocks/candidate.json) and [sample data](blocks/data.json). | `mix test test/programmable/block_set_test.exs` |
| [Lifecycle](lifecycle/README.md) | Repair a definition, freeze a release and route an interaction to its owner. | `mix run examples/lifecycle/run.exs` |

The starter runs on [port 4014](http://localhost:4014/). Northline runs
on [port 4015](http://localhost:4015/). Each app has its own Mix project
and lock file. Both use the local package at `../..`.

For Blocks and Lifecycle, run `mix deps.get --check-locked` in the repository
root first. To copy the static page into a separate workspace, follow the
[static prototype guide](../docs/guides/static-prototype.md).
