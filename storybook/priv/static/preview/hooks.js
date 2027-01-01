import { hooks } from "/ui/jidoka_ui/hooks.js";
import { AdvancedChatPlayback, AdvancedChatSuggestions } from "./advanced-chat.js";

// Phoenix Storybook passes the fragment to querySelector before mounting
// our hook. Convert saved HEEx paths to valid selectors before that step.
if (location.pathname.endsWith("/block_library") && location.hash.startsWith("#blocks/")) {
  const link = new URL(location.href);
  link.hash = link.hash.replaceAll("/", ".");
  history.replaceState(history.state, "", link);
}

const previewParams = new URLSearchParams(location.search);

if (previewParams.get("component_review") === "preview") {
  document.body.classList.add("jidoka-component-review-preview");
  const frame = window.frameElement;
  const story = document.querySelector("[data-phx-main]");
  if (frame?.classList.contains("library-frame") && story) {
    document.body.classList.add("library-story");
    // Follow the rendered example, including menus and interactive stories.
    // The parent caps the height so the code remains in reach.
    new ResizeObserver(([entry]) => {
      frame.style.setProperty("--story-height", Math.ceil(entry.contentRect.height) + "px");
    }).observe(story);

    // Keep the live story and its draft mounted when preview settings change.
    const scope = frame.closest(".jidoka-theme");
    if (scope) {
      let custom = [];
      const applySettings = () => {
        const next = Array.from(scope.style).filter(name => name.startsWith("--jidoka-"));
        const { jidokaTheme, jidokaPalette, jidokaDensity, jidokaTypography } = scope.dataset;
        // The frame's viewport scrollbar takes its palette from html, outside the story.
        const root = document.documentElement;
        const palette = Array.from(root.classList).find(name => name.startsWith("jidoka-palette-"));
        if (palette) root.classList.replace(palette, "jidoka-palette-" + jidokaPalette);
        for (const node of document.querySelectorAll(":root, .psb-sandbox.jidoka-ui")) {
          node.dataset.jidokaPalette = jidokaPalette;
          node.dataset.jidokaDensity = jidokaDensity;
          node.dataset.jidokaTypography = jidokaTypography;
          node.style.colorScheme = jidokaTheme === "system" ? "light dark" : jidokaTheme;
          // Theme.scope has already validated the Studio overrides.
          for (const name of custom) node.style.removeProperty(name);
          for (const name of next) node.style.setProperty(name, scope.style.getPropertyValue(name));
        }
        custom = next;
      };
      const observer = new MutationObserver(applySettings);
      observer.observe(scope, { attributes: true });
      window.addEventListener("pagehide", () => observer.disconnect(), { once: true });
      applySettings();
    }
  }
  const compact = ["density", "typography"].filter(key => previewParams.get(key) === "compact");
  if (compact.length) {
    const applyCompact = () => {
      for (const sandbox of document.querySelectorAll(".psb-sandbox.jidoka-ui")) {
        for (const key of compact) sandbox.setAttribute("data-jidoka-" + key, "compact");
      }
    };
    applyCompact();
    new MutationObserver(applyCompact).observe(document.body, {
      childList: true,
      subtree: true,
    });
  }
}

const ComponentReview = {
  mounted() {
    this.main = document.getElementById("psb-main") || document.documentElement;
    this.settings = {density: "default", typography: "default"};
    this.visibleFrames = new WeakSet();
    this.frameObserver = new IntersectionObserver((entries) => {
      for (const { target, isIntersecting } of entries) {
        if (!isIntersecting) continue;
        this.frameObserver.unobserve(target);
        this.visibleFrames.add(target);
        this.updateFrame(target);
      }
    }, { rootMargin: "350px" });
    this.modeObserver = new MutationObserver(() => this.updatePreviews());
    this.modeObserver.observe(this.main, { attributeFilter: ["data-psb-color-mode"] });
    this.onSettingChange = ({target}) => {
      const key = Object.keys(this.settings).find(name => target.matches("[data-preview-" + name + "]"));
      if (!key) return;
      this.settings[key] = target.value;
      this.updatePreviews();
    };
    this.el.addEventListener("change", this.onSettingChange);
    this.updatePreviews();
  },

  updated() {
    this.updatePreviews();
  },

  destroyed() {
    this.el.removeEventListener("change", this.onSettingChange);
    this.modeObserver.disconnect();
    this.frameObserver.disconnect();
  },

  updatePreviews() {
    for (const [key, value] of Object.entries(this.settings)) {
      const picker = this.el.querySelector("[data-preview-" + key + "]");
      if (picker) picker.value = value;
      this.el.setAttribute("data-jidoka-" + key, value);
    }

    for (const frame of this.el.querySelectorAll("[data-preview-src]")) {
      if (this.visibleFrames.has(frame)) this.updateFrame(frame);
      else this.frameObserver.observe(frame);
    }
  },

  updateFrame(frame) {
    const url = new URL(frame.dataset.previewSrc, location.origin);
    const mode = this.main.dataset.psbColorMode;
    if (mode) url.searchParams.set("color_mode", mode);
    for (const [key, value] of Object.entries(this.settings)) {
      if (value === "compact") url.searchParams.set(key, value);
    }

    const src = url.pathname + url.search;
    if (frame.getAttribute("src") !== src) frame.setAttribute("src", src);
  },
};

// This example stores a single theme in the browser. Applications choose their own store.
const ThemeStorage = {
  mounted() {
    const key = "jidoka-ui:appearance:v1";
    this.load = () => {
      try {
        this.pushEvent("load", {json: localStorage.getItem(key), state: "loaded"});
      } catch {
        this.pushEvent("storage-error", {});
      }
    };
    this.change = (event) => {
      if (event.key === key || event.key === null) this.load();
    };
    window.addEventListener("storage", this.change);
    this.handleEvent("save-palette", ({json, revision}) => {
      try {
        const current = localStorage.getItem(key);
        if (current !== revision) {
          this.pushEvent("load", {json: current, state: "conflict"});
          return;
        }
        localStorage.setItem(key, json);
        this.pushEvent("load", {json, state: "saved"});
      } catch {
        this.pushEvent("storage-error", {});
      }
    });
    this.load();
  },
  reconnected() { this.load(); },
  destroyed() { window.removeEventListener("storage", this.change); },
};

// Both libraries use one keyboard stop in the list. The current selection
// also has a link that survives a refresh or a palette change.
const LibraryBrowser = {
  mounted() {
    this.controller = new AbortController();
    const options = { signal: this.controller.signal };
    this.items = this.el.querySelector("#library-items");
    this.items.addEventListener("keydown", event => {
      const rows = Array.from(this.items.querySelectorAll("button"));
      const index = rows.indexOf(event.target);
      if (index < 0) return;
      const next = { ArrowDown: index + 1, ArrowUp: index - 1, Home: 0, End: rows.length - 1 }[event.key];
      if (next === undefined) return;
      event.preventDefault();
      const row = rows[Math.max(0, Math.min(next, rows.length - 1))];
      row.focus({ preventScroll: true });
      row.click();
    }, options);
    this.el.querySelector("#find-item").addEventListener("keydown", event => {
      if (event.key === "ArrowDown") {
        event.preventDefault();
        this.items.querySelector("[aria-current]")?.focus();
      }
    }, options);
    const openLink = () => {
      const key = location.hash.slice(1);
      const id = key.startsWith("blocks.") ? key.replaceAll(".", "/") : key;
      if (id && id !== this.el.dataset.current) this.pushEvent("open-link", { id });
    };
    window.addEventListener("hashchange", openLink, options);
    this.current = this.el.dataset.current;
    openLink();
    this.reveal();
  },
  updated() {
    this.reveal();
    if (this.current !== this.el.dataset.current) {
      this.current = this.el.dataset.current;
      this.el.closest("#psb-live-container")?.scrollTo({ top: 0 });
      const url = new URL(location.href);
      url.hash = this.current.replaceAll("/", ".");
      history.replaceState(history.state, "", url);
    }
  },
  reveal() {
    const current = this.items.querySelector("[aria-current]");
    if (!current || !this.items.clientHeight) return;
    const rail = this.items.getBoundingClientRect();
    const row = current.getBoundingClientRect();
    if (row.top < rail.top + 26 || row.bottom > rail.bottom) {
      this.items.scrollTop += row.top - rail.top - 30;
    }
  },
  destroyed() { this.controller.abort(); },
};

window.storybook = {
  Hooks: { ...hooks, LibraryBrowser, ThemeStorage, AdvancedChatPlayback, AdvancedChatSuggestions, ComponentReview },
};
