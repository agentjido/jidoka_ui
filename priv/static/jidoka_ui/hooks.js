import { JidokaFlowBoard } from "./flow_builder.js";
import { chelekomHooks } from "./chelekom.js";
import { JidokaChatComposer, JidokaChatTranscript } from "./chat.js";
import { JidokaClearField, JidokaCommand, JidokaLocalTime, JidokaLogViewport, JidokaReorder, JidokaSectionNav, JidokaShortcutHelp, JidokaTypeahead } from "./components.js";

const { ContextMenu, Drawer, HeadlessCarousel, HeadlessCombobox, Popover } = chelekomHooks;

const KeyboardContextMenu = {
  ...ContextMenu,

  mounted() {
    ContextMenu.mounted.call(this);
    this.openFromKeyboard = (event) => {
      if (event.defaultPrevented || this.disabled) return;
      if (event.key !== "ContextMenu" && !(event.shiftKey && event.key === "F10")) return;

      event.preventDefault();
      const bounds = event.target.getBoundingClientRect();
      this.openAt(bounds.left, bounds.bottom);
    };
    this.trigger.addEventListener("keydown", this.openFromKeyboard);
  },

  destroyed() {
    this.trigger.removeEventListener("keydown", this.openFromKeyboard);
    ContextMenu.destroyed.call(this);
  },
};

const InertCarousel = {
  ...HeadlessCarousel,

  reflect(index) {
    HeadlessCarousel.reflect.call(this, index);
    this.slides.forEach((slide, position) => { slide.inert = position !== index; });
  },
};

const JidokaCopy = {
  mounted() {
    this.button = this.el.querySelector("[data-copy-button]");
    this.status = this.el.querySelector("[data-copy-status]");
    this.copy = async () => {
      this.status.textContent = "";
      try {
        const input = document.getElementById(this.el.dataset.input || "");
        await navigator.clipboard.writeText(input?.value ?? this.el.dataset.text);
        this.status.textContent = this.el.dataset.success;
      } catch {
        this.status.textContent = this.el.dataset.failure;
      }
    };
    this.button.addEventListener("click", this.copy);
  },

  destroyed() {
    this.button.removeEventListener("click", this.copy);
  },
};

const LabelledCombobox = {
  ...HeadlessCombobox,

  mounted() {
    HeadlessCombobox.mounted.call(this);
    this.boundItems = new WeakSet(this.items());
    if (this.el.dataset.jidokaLabel) {
      // A search query is local. The hook emits a change for a committed selection.
      this.input.addEventListener("input", (event) => event.stopPropagation());
      this.input.addEventListener("change", (event) => {
        if (event.isTrusted) event.stopPropagation();
      });
    }
    this.syncLabelledInput();
    this.sync();
  },

  updated() {
    for (const item of this.items()) {
      if (!this.boundItems.has(item)) {
        item.addEventListener("click", () => this.select(item));
        this.boundItems.add(item);
      }
    }
    this.syncLabelledInput();
    this.sync();
  },

  labelOf(item) {
    if (this.el.dataset.jidokaLabel) return item.textContent.trim();
    return HeadlessCombobox.labelOf.call(this, item);
  },

  sync() {
    HeadlessCombobox.sync.call(this);
    if (!this.el.dataset.jidokaLabel || !this.chips) return;

    for (const chip of this.chips.querySelectorAll('[data-part="chip"]')) {
      const label = chip.querySelector("[data-chip-label]")?.textContent.trim();
      const remove = chip.querySelector('[data-part="chip-remove"]');
      if (label && remove) remove.setAttribute("aria-label", `Remove ${label}`);
    }
  },

  syncLabelledInput() {
    if (!this.el.dataset.jidokaLabel) return;

    this.input.id = this.el.id + "-input";
    this.input.setAttribute("aria-labelledby", this.el.dataset.jidokaLabel);
    this.input.setAttribute("role", "combobox");
    this.input.setAttribute("aria-autocomplete", "list");
    this.input.setAttribute("aria-expanded", String(this.popup.hasAttribute("data-open")));
    const validationAttributes = {
      "aria-describedby": this.el.dataset.jidokaDescribedby,
      "aria-invalid": this.el.dataset.jidokaInvalid,
    };
    for (const [attribute, value] of Object.entries(validationAttributes)) {
      if (value) this.input.setAttribute(attribute, value);
      else this.input.removeAttribute(attribute);
    }
    this.restoreSelectionLabel();
  },

  restoreSelectionLabel() {
    if (!this.el.dataset.jidokaLabel || this.multiple || this.popup.hasAttribute("data-open")) return;
    const selected = this.items().find((item) => item.getAttribute("aria-selected") === "true");
    this.input.value = selected ? this.labelOf(selected) : "";
  },

  onKey(event) {
    if (event.key === "Tab") this.close();
    else HeadlessCombobox.onKey.call(this, event);
  },

  close() {
    HeadlessCombobox.close.call(this);
    this.restoreSelectionLabel();
  },
};

const LivePopover = {
  ...Popover,

  handleKeydown(event) {
    if (event.key === "Escape" && (event.defaultPrevented || this.popup?.querySelector(
      '[role="menu"][data-open]:not([hidden])'
    ))) return;

    Popover.handleKeydown.call(this, event);
  },

  updated() {
    if (!this.el.hasAttribute("data-jidoka-popover") || !this.active) {
      Popover.updated.call(this);
      return;
    }

    // LiveView renders the closed defaults. Restore the open state without moving focus.
    this.el.setAttribute("data-open", "");
    this.el.removeAttribute("data-closed");
    this.trigger.setAttribute("aria-expanded", "true");
    this.trigger.setAttribute("data-popup-open", "");
    this.trigger.setAttribute("data-pressed", "");
    this.popup.setAttribute("data-open", "");
    this.reposition();
  },
};

const NestedDrawer = {
  ...Drawer,

  handleKeydown(event) {
    // Drawer listens in capture mode. Give open controls inside it Escape first.
    if (event.key === "Escape" && this.popup?.querySelector(
      '[data-part="popup"][data-open], .chelekom-tree-select__trigger[aria-expanded="true"]'
    )) return;

    Drawer.handleKeydown.call(this, event);
  },
};

// Only the card that held focus can restore it after a host update.
const JidokaChatChoice = {
  beforeUpdate() {
    const current = document.activeElement;
    if (this.el.contains(current) && current.hasAttribute("phx-value-option")) {
      this.choice = current;
    } else if (current !== document.body) {
      this.choice = null;
    }
  },
  updated() {
    if (!this.choice || this.el.getAttribute("aria-busy") === "true") return;
    if (document.activeElement === document.body) {
      const result = this.el.querySelector(".jidoka-chat-selected");
      (result || (this.el.contains(this.choice) && this.choice) || null)?.focus();
    }
    this.choice = null;
  },
};

export const hooks = {
  JidokaChatChoice,
  ...chelekomHooks,
  ContextMenu: KeyboardContextMenu,
  Drawer: NestedDrawer,
  HeadlessCarousel: InertCarousel,
  HeadlessCombobox: LabelledCombobox,
  JidokaCopy,
  JidokaFlowBoard,
  Popover: LivePopover,
  JidokaChatComposer,
  JidokaChatTranscript,
  JidokaClearField,
  JidokaCommand,
  JidokaLocalTime,
  JidokaLogViewport,
  JidokaReorder,
  JidokaSectionNav,
  JidokaShortcutHelp,
  JidokaTypeahead,
};

export default hooks;
