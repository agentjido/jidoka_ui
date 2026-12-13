// Keyboard contract tests for docs/reference/keyboard-contracts.md.
// Each suite names a Storybook story path and gives one test for each
// contract row. Run in a story page:  await JidokaContracts.run("tabs")
// or run every suite with scripts/contracts/run.mjs.
(function () {
  const tick = (ms = 30) => new Promise((resolve) => setTimeout(resolve, ms));

  async function press(target, key, init = {}) {
    const el = typeof target === "string" ? document.querySelector(target) : target;
    if (!el) throw new Error(`no element for ${target}`);
    el.focus();
    el.dispatchEvent(new KeyboardEvent("keydown", { key, bubbles: true, cancelable: true, ...init }));
    await tick();
    return document.activeElement;
  }

  const text = (el) => (el?.textContent || "").trim();

  const suites = {
    "sheet-theme": {
      story: "/storybook/iframe/blocks/components/dialog_sheet?theme=standard&color_mode=dark",
      rows: {
        "A nested example inherits the dark host.": async () => {
          const wrapper = document.querySelector("#run-inspector").closest(".jidoka-ui");
          if (getComputedStyle(wrapper).colorScheme !== "dark")
            throw new Error("the example lost the dark theme");
        },
        "A closed sheet has no layout box before opening or after Escape.": async () => {
          const sheet = document.querySelector("#run-inspector");
          const trigger = sheet.querySelector('[data-part="trigger"]');
          const popup = sheet.querySelector(".jidoka-sheet__popup");
          if (popup.getClientRects().length) throw new Error("closed sheet covers the page");
          trigger.focus();
          trigger.click();
          await tick(80);
          if (!popup.getClientRects().length) throw new Error("sheet did not open");
          await press(document.activeElement, "Escape");
          await tick(80);
          if (popup.getClientRects().length || document.activeElement !== trigger)
            throw new Error("sheet stayed visible or focus did not return");
        }
      }
    },
    tabs: {
      story: "/storybook/iframe/components/chelekom/tabs",
      rows: {
        "→ Next enabled tab. Wraps from last to first.": async () => {
          const tabs = [...document.querySelectorAll('#example-tabs [role="tab"]:not([disabled])')];
          tabs[0].click();
          await tick();
          const next = await press(tabs[0], "ArrowRight");
          if (text(next) !== text(tabs[1])) throw new Error(`expected ${text(tabs[1])}, got ${text(next)}`);
          const wrapped = await press(tabs[tabs.length - 1], "ArrowRight");
          if (text(wrapped) !== text(tabs[0])) throw new Error(`wrap: expected ${text(tabs[0])}, got ${text(wrapped)}`);
        },
        "← Previous enabled tab. Wraps from first to last.": async () => {
          const tabs = [...document.querySelectorAll('#example-tabs [role="tab"]:not([disabled])')];
          const prev = await press(tabs[0], "ArrowLeft");
          if (text(prev) !== text(tabs[tabs.length - 1])) throw new Error(`got ${text(prev)}`);
        },
        "Home / End: first or last enabled tab.": async () => {
          const tabs = [...document.querySelectorAll('#example-tabs [role="tab"]:not([disabled])')];
          const end = await press(tabs[0], "End");
          if (text(end) !== text(tabs[tabs.length - 1])) throw new Error(`End got ${text(end)}`);
          const home = await press(end, "Home");
          if (text(home) !== text(tabs[0])) throw new Error(`Home got ${text(home)}`);
        },
        "Disabled tabs are skipped.": async () => {
          const all = [...document.querySelectorAll('#example-tabs [role="tab"]')];
          const landed = await press(all[1], "ArrowRight");
          if (landed.hasAttribute("disabled") || landed.getAttribute("aria-disabled") === "true")
            throw new Error("focus moved to a disabled tab");
        }
      }
    },
    "context-menu": {
      story: "/storybook/iframe/components/chelekom/context_menu",
      rows: {
        "↑ with no highlight goes to the last item (known gap 1).": async () => {
          const trigger = document.querySelector("[data-part='trigger'], [phx-hook='KeyboardContextMenu'] [tabindex]");
          if (!trigger) throw new Error("no trigger");
          await press(trigger, "F10", { shiftKey: true });
          const items = [...document.querySelectorAll('[role="menu"] [role^="menuitem"]:not([aria-disabled="true"])')];
          const landed = await press(document.activeElement, "ArrowUp");
          if (landed !== items[items.length - 1]) throw new Error(`landed on ${text(landed)}`);
          await press(document.activeElement, "Escape");
        }
      }
    },
    "r9-gaps": {
      story: "/storybook/components/keyboard_gaps",
      rows: {
        "Gap 1. ContextMenu: the first ↑ with no highlight goes to the last item.": async () => {
          const trigger = document.querySelector("#gap-menu [tabindex='0']");
          await press(trigger, "F10", { shiftKey: true });
          await tick(80);
          const menu = document.querySelector("#gap-menu [role='menu']");
          menu.querySelectorAll("[data-highlighted]").forEach((el) => el.removeAttribute("data-highlighted"));
          const items = [...menu.querySelectorAll("[role^='menuitem']")];
          const target = menu.contains(document.activeElement) ? document.activeElement : menu;
          target.dispatchEvent(new KeyboardEvent("keydown", { key: "ArrowUp", bubbles: true, cancelable: true }));
          await tick();
          const lit = menu.querySelector("[data-highlighted]");
          await press(document.activeElement, "Escape");
          if (lit !== items[items.length - 1]) throw new Error(`highlighted ${text(lit)}`);
        },
        "Gap 2. FocusTrap: one Escape closes only the top nested dialog.": async () => {
          document.querySelector("#gap-outer > [data-part='trigger']").click();
          await tick(80);
          document.querySelector("#gap-inner [data-part='trigger']").click();
          await tick(80);
          document.activeElement.dispatchEvent(new KeyboardEvent("keydown", { key: "Escape", bubbles: true, cancelable: true }));
          await tick(80);
          const outerOpen = document.querySelector("#gap-outer").hasAttribute("data-open");
          const innerOpen = document.querySelector("#gap-inner").hasAttribute("data-open");
          document.activeElement.dispatchEvent(new KeyboardEvent("keydown", { key: "Escape", bubbles: true, cancelable: true }));
          await tick(80);
          if (innerOpen || !outerOpen) throw new Error(`inner open ${innerOpen}, outer open ${outerOpen}`);
        },
        "Gap 3. Splitter: a value of 0 stays 0, so → gives 1.": async () => {
          const sep = document.querySelector("#gap-splitter [role='separator']");
          sep.setAttribute("aria-valuenow", "0");
          await press(sep, "ArrowRight");
          const now = sep.getAttribute("aria-valuenow");
          if (now !== "1") throw new Error(`aria-valuenow ${now}`);
        },
        "Gap 4. Slider swap: after a swap, focus follows the value.": async () => {
          const thumbs = [...document.querySelectorAll("#gap-slider [role='slider']")];
          for (let i = 0; i < 12; i++) await press(document.activeElement === thumbs[0] || i === 0 ? thumbs[0] : document.activeElement, "ArrowRight");
          const active = document.activeElement;
          const value = Number(active.getAttribute("aria-valuenow"));
          if (value !== 52) throw new Error(`focused thumb value ${value}, expected 52`);
          if (!thumbs.includes(active) || active === thumbs[0]) throw new Error("focus did not move to the second thumb");
        },
        "Gap 5. RTL: ← moves to the next tab and the next radio.": async () => {
          const tabs = [...document.querySelectorAll("#gap-tabs-rtl [role='tab']")];
          const next = await press(tabs[0], "ArrowLeft");
          if (next !== tabs[1]) throw new Error(`tabs: landed on ${text(next)}`);
          const radios = [...document.querySelectorAll("#gap-radio-rtl [role='radio']")];
          const nextRadio = await press(radios[0], "ArrowLeft");
          if (nextRadio !== radios[1]) throw new Error(`radio: landed on ${text(nextRadio)}`);
        },
        "Gap 6. Reorder: each row has Move up and Move down buttons in the Tab order.": async () => {
          const buttons = [...document.querySelectorAll("#gap-reorder button[phx-value-direction]")];
          const enabled = buttons.filter((b) => !b.disabled);
          if (buttons.length !== 4 || enabled.length !== 2) throw new Error(`${buttons.length} buttons, ${enabled.length} enabled`);
          if (!buttons.every((b) => /^Move (up|down) /.test(b.getAttribute("aria-label")))) throw new Error("missing names");
        }
      }
    }
  };

  async function run(name) {
    const suite = suites[name];
    if (!suite) throw new Error(`unknown suite ${name}`);
    const results = [];
    for (const [row, test] of Object.entries(suite.rows)) {
      try {
        await test();
        results.push({ suite: name, row, pass: true });
      } catch (error) {
        results.push({ suite: name, row, pass: false, error: String(error.message || error) });
      }
    }
    return results;
  }

  window.JidokaContracts = { suites, run, press, tick };
})();
