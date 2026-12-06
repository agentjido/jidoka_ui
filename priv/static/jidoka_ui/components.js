export const JidokaCommand = {
  mounted() {
    this.onKeydown = (event) => {
      if (event.defaultPrevented || event.repeat || event.altKey || event.shiftKey ||
          !(event.metaKey || event.ctrlKey) || event.key.toLowerCase() !== "k" ||
          !this.el.hasAttribute("data-shortcut")) return;

      const trigger = this.el.querySelector("[data-part=trigger]");
      if (!trigger?.getClientRects().length || trigger.getAttribute("aria-expanded") === "true") return;

      event.preventDefault();
      trigger.focus();
      trigger.click();
    };
    this.onSelection = (event) => {
      // The combobox emits a synthetic change on selection. Native blur does not select an action.
      if (!event.isTrusted && event.target.matches("[data-jidoka-command-search] [data-part=input]")) {
        this.el.querySelector("[data-close]").click();
      }
    };

    window.addEventListener("keydown", this.onKeydown);
    this.el.addEventListener("change", this.onSelection);
    this.updated();
  },

  updated() {
    const trigger = this.el.querySelector("[data-part=trigger]");
    if (this.el.hasAttribute("data-shortcut")) trigger.setAttribute("aria-keyshortcuts", "Meta+K Control+K");
    else trigger.removeAttribute("aria-keyshortcuts");
  },

  destroyed() {
    window.removeEventListener("keydown", this.onKeydown);
    this.el.removeEventListener("change", this.onSelection);
  },
};

const timeStyles = {
  date: { dateStyle: "medium" },
  time: { timeStyle: "short" },
  "date-time": { dateStyle: "medium", timeStyle: "short" },
};
const localZone = new Intl.DateTimeFormat(undefined, { timeZoneName: "short" });

export const JidokaLocalTime = {
  mounted() {
    this.updated();
  },

  updated() {
    const date = new Date(this.el.dateTime);
    const options = timeStyles[this.el.dataset.format];
    if (options && Number.isFinite(date.valueOf())) {
      const formatted = new Intl.DateTimeFormat(undefined, options).format(date);
      const zone = this.el.dataset.showZone === "true"
        ? localZone.formatToParts(date).find(({ type }) => type === "timeZoneName")?.value
        : null;
      this.el.textContent = zone ? formatted + " " + zone : formatted;
    }
  },
};

export const JidokaLogViewport = {
  mounted() {
    this.updated();
  },

  updated() {
    if (this.el.dataset.following === "true") this.el.scrollTop = this.el.scrollHeight;
  },
};

export const JidokaClearField = {
  mounted() {
    this.clearField = () => {
      const field = document.getElementById(this.el.getAttribute("aria-controls"));
      if (!field || field.disabled || field.readOnly) return;

      field.value = "";
      field.dispatchEvent(new Event("input", { bubbles: true }));
      field.focus();
    };
    this.el.addEventListener("click", this.clearField);
  },

  destroyed() {
    this.el.removeEventListener("click", this.clearField);
  },
};

export const JidokaSectionNav = {
  mounted() {
    this.schedule = (preferHash = false) => {
      if (preferHash === true) this.preferHash = true;
      if (this.pendingFrame !== undefined) return;
      this.pendingFrame = requestAnimationFrame(() => {
        this.pendingFrame = undefined;
        this.highlightSection(this.preferHash);
        this.preferHash = false;
      });
    };
    this.onHashChange = () => this.schedule(true);

    document.addEventListener("scroll", this.schedule, { capture: true, passive: true });
    window.addEventListener("resize", this.schedule);
    window.addEventListener("hashchange", this.onHashChange);
    this.updated();
    this.onHashChange();
  },

  updated() {
    this.links = [...this.el.querySelectorAll("[data-section]")];
    this.schedule();
  },

  destroyed() {
    document.removeEventListener("scroll", this.schedule, true);
    window.removeEventListener("resize", this.schedule);
    window.removeEventListener("hashchange", this.onHashChange);
    cancelAnimationFrame(this.pendingFrame);
  },

  highlightSection(preferHash) {
    const offset = Number(this.el.dataset.offset);
    const hashTarget = this.links.find((link) => link.hash === location.hash);
    const targetSection = hashTarget && document.getElementById(hashTarget.dataset.section);
    let current = targetSection && (preferHash || this.isAtScrollEnd(targetSection)) ? hashTarget : null;

    if (!current) {
      for (const link of this.links) {
        const section = document.getElementById(link.dataset.section);
        if (!section || !section.getClientRects().length) continue;
        if (!current || section.getBoundingClientRect().top <= offset) current = link;
      }
    }

    for (const link of this.links) {
      if (link === current) link.setAttribute("aria-current", "location");
      else link.removeAttribute("aria-current");
    }
  },

  isAtScrollEnd(section) {
    // A native anchor can stop before the section reaches the viewport offset.
    const root = document.scrollingElement;
    let scroller = section.parentElement;

    while (scroller && scroller !== root) {
      const canScroll = scroller.scrollHeight > scroller.clientHeight;
      if (canScroll && /^(auto|scroll|overlay)$/.test(getComputedStyle(scroller).overflowY)) break;
      scroller = scroller.parentElement;
    }

    scroller ||= root;
    if (scroller.scrollHeight - scroller.clientHeight - scroller.scrollTop > 1) return false;

    const bounds = scroller === root ? { top: 0, bottom: window.innerHeight } : scroller.getBoundingClientRect();
    const top = section.getBoundingClientRect().top;
    return top >= bounds.top && top < bounds.bottom;
  },
};

export const JidokaReorder = {
  mounted() {
    this.listeners = {
      dragstart: (event) => {
        const grip = event.target.closest("[data-reorder-grip]");
        const row = grip?.closest("[data-reorder-id]");
        if (!event.dataTransfer || row?.parentElement !== this.el) return;

        this.dragged = row;
        row.setAttribute("data-dragging", "");
        event.dataTransfer.effectAllowed = "move";
        event.dataTransfer.setData("text/plain", row.dataset.reorderId);
      },
      dragover: (event) => {
        if (!this.dragged || !event.dataTransfer) return;

        const row = event.target.closest("[data-reorder-id]");
        const validTarget = row?.parentElement === this.el && row !== this.dragged;
        if (!validTarget) {
          this.clearTarget();
          return;
        }

        event.preventDefault();
        event.dataTransfer.dropEffect = "move";
        const bounds = row.getBoundingClientRect();
        const placement = event.clientY < bounds.top + bounds.height / 2 ? "before" : "after";

        if (row !== this.dropTarget) this.clearTarget();
        this.dropTarget = row;
        row.dataset.dropPlacement = placement;
      },
      dragleave: (event) => {
        if (!this.el.contains(event.relatedTarget)) this.clearTarget();
      },
      drop: (event) => {
        const target = event.target.closest("[data-reorder-id]");
        if (!this.dragged || target !== this.dropTarget) return;

        event.preventDefault();
        const receiver = this.el.dataset.dropTarget || this.el;
        this.pushEventTo(receiver, this.el.dataset.onDrop, {
          id: this.dragged.dataset.reorderId,
          target_id: target.dataset.reorderId,
          placement: target.dataset.dropPlacement,
        });
        this.clearDrag();
      },
      dragend: () => this.clearDrag(),
    };

    for (const [event, listener] of Object.entries(this.listeners)) {
      this.el.addEventListener(event, listener);
    }
  },

  updated() {
    this.clearDrag();
  },

  destroyed() {
    for (const [event, listener] of Object.entries(this.listeners)) {
      this.el.removeEventListener(event, listener);
    }
    this.clearDrag();
  },

  clearTarget() {
    this.dropTarget?.removeAttribute("data-drop-placement");
    this.dropTarget = undefined;
  },

  clearDrag() {
    this.dragged?.removeAttribute("data-dragging");
    this.dragged = undefined;
    this.clearTarget();
  },
};

// C7: moves focus to the next item whose text starts with the typed letters.
// Letters typed within 500ms build one search string.
export const JidokaTypeahead = {
  mounted() {
    this.query = "";
    this.onKeydown = (event) => {
      if (event.ctrlKey || event.metaKey || event.altKey || event.key.length !== 1 || event.key === " ") return;
      const selector = this.el.dataset.item || "[role=treeitem]";
      const current = event.target.closest(selector);
      if (!current || !this.el.contains(current)) return;

      clearTimeout(this.timer);
      this.timer = setTimeout(() => (this.query = ""), 500);
      this.query += event.key.toLowerCase();

      const items = [...this.el.querySelectorAll(selector)].filter((item) => item.getClientRects().length);
      const start = items.indexOf(current) + (this.query.length === 1 ? 1 : 0);
      const ordered = items.slice(start).concat(items.slice(0, start));
      const text = (item) =>
        (item.querySelector("[data-part=label-text], [data-part=label]") || item).textContent.trim().toLowerCase();
      const match = ordered.find((item) => text(item).startsWith(this.query));
      if (!match) return;

      event.preventDefault();
      event.stopPropagation();
      // Let the owning widget move focus, so it keeps its own roving state.
      const handled = !match.dispatchEvent(new CustomEvent("jidoka:focus-item", { bubbles: true, cancelable: true }));
      if (handled) return;
      for (const item of items) item.setAttribute("tabindex", item === match ? "0" : "-1");
      match.focus();
    };
    this.el.addEventListener("keydown", this.onKeydown, true);
  },

  destroyed() {
    clearTimeout(this.timer);
    this.el.removeEventListener("keydown", this.onKeydown, true);
  },
};

// C15: opens the shortcut help dialog when the user types "?" outside a text field.
export const JidokaShortcutHelp = {
  mounted() {
    this.onKeydown = (event) => {
      if (event.key !== "?" || event.defaultPrevented || event.ctrlKey || event.metaKey || event.altKey) return;
      const field = event.target.closest?.("input, textarea, select, [role=textbox], [role=combobox], [role=searchbox]");
      if (field || event.target.isContentEditable) return;
      const trigger = this.el.querySelector("[data-part=trigger]");
      if (!trigger || trigger.getAttribute("aria-expanded") === "true") return;

      event.preventDefault();
      trigger.click();
    };
    window.addEventListener("keydown", this.onKeydown);
    this.el.querySelector("[data-part=trigger]")?.setAttribute("aria-keyshortcuts", "Shift+?");
  },

  destroyed() {
    window.removeEventListener("keydown", this.onKeydown);
  },
};
