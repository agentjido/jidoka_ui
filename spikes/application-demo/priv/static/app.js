import { Socket } from "/vendor/phoenix/phoenix.mjs";
import { LiveSocket } from "/vendor/live-view/phoenix_live_view.esm.js";
import { hooks } from "/ui/jidoka_ui/hooks.js";

const AdminNavigation = {
  mounted() {
    this.page = this.el.dataset.page;
    this.open = false;
    this.mobile = window.matchMedia("(max-width: 890px)");
    this.mobile.addEventListener("change", this.onBreakpoint = event => {
      if (!event.matches && this.open) this.pushEvent("close-menu", {});
    });
  },
  updated() {
    const { page, menuOpen } = this.el.dataset;
    const open = menuOpen === "true";

    if (page !== this.page) {
      document.getElementById("main-content").focus({ preventScroll: true });
      window.scrollTo(0, 0);
    } else if (open && !this.open) {
      this.el.querySelector("nav [aria-current='page']")?.focus();
    } else if (!open && this.open && this.mobile.matches) {
      document.getElementById("workspace-menu-button").focus();
    }

    this.page = page;
    this.open = open;
  },
  destroyed() {
    this.mobile.removeEventListener("change", this.onBreakpoint);
  },
};

const AdminDialog = {
  mounted() {
    this.trigger = document.activeElement;
    this.el.addEventListener("cancel", this.onCancel = event => {
      event.preventDefault();
      this.pushEvent(this.el.dataset.closeEvent, {});
    });
    this.el.showModal();
    this.el.querySelector("[data-dialog-focus]")?.focus({ preventScroll: true });
  },
  updated() {
    if (!this.el.open) this.el.showModal();
  },
  destroyed() {
    this.el.removeEventListener("cancel", this.onCancel);
    this.el.close();
    const fallback = document.getElementById("add-product") || document.getElementById("main-content");
    (this.trigger?.isConnected ? this.trigger : fallback)?.focus({ preventScroll: true });
  },
};

const ReplyForm = {
  mounted() {
    this.replies = this.el.dataset.replies;
  },
  updated() {
    if (this.replies === this.el.dataset.replies) return;
    this.replies = this.el.dataset.replies;
    this.el.querySelector("textarea").value = "";
  },
};

const csrfToken = document.querySelector('meta[name="csrf-token"]').content;
window.addEventListener("phx:filters-reset", () => {
  document.getElementById("record-filters_query")?.focus();
});
window.addEventListener("phx:calendar-focus-editor", () => {
  const form = document.getElementById("work-schedule");
  (form?.querySelector('[aria-invalid="true"]') || form?.querySelector("input"))?.focus();
});
window.addEventListener("phx:calendar-focus-day", () => {
  document.getElementById("work-day")?.focus();
});
window.addEventListener("phx:board-focus-card", ({ detail }) => {
  document.getElementById(detail.id)?.focus();
});
window.addEventListener("phx:account-step", () => {
  document.getElementById("northline-account-heading")?.focus();
});
window.addEventListener("phx:artifact-focus-search", () => {
  document.getElementById("artifact-search")?.focus();
});
window.addEventListener("phx:activity-read", ({ detail }) => {
  const next = document.getElementById(`read-activity-${detail.next_id}`);
  (next || document.getElementById("activity-filter-unread"))?.focus();
});
window.addEventListener("phx:product-invalid", () => {
  document.querySelector('#product-form [aria-invalid="true"]')?.focus();
});
window.addEventListener("phx:reply-invalid", () => {
  document.querySelector('#ticket-reply [aria-invalid="true"]')?.focus();
});
const liveSocket = new LiveSocket("/live", Socket, {
  params: { _csrf_token: csrfToken },
  hooks: { ...hooks, AdminNavigation, AdminDialog, ReplyForm },
});

liveSocket.connect();
