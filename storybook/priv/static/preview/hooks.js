import { hooks } from "/ui/jidoka_ui/hooks.js";
import { AdvancedChatPlayback, AdvancedChatSuggestions } from "./advanced-chat.js";

const previewParams = new URLSearchParams(location.search);

if (previewParams.get("component_review") === "preview") {
  document.body.classList.add("jidoka-component-review-preview");
  if (previewParams.get("density") === "compact") {
    const useCompactDensity = () => {
      for (const sandbox of document.querySelectorAll(".psb-sandbox.jidoka-ui")) {
        sandbox.dataset.jidokaDensity = "compact";
      }
    };
    useCompactDensity();
    new MutationObserver(useCompactDensity).observe(document.body, {
      childList: true,
      subtree: true,
    });
  }
}

const ComponentReview = {
  mounted() {
    this.main = document.getElementById("psb-main");
    this.density = "default";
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
    this.onDensityChange = (event) => {
      if (!event.target.matches("[data-preview-density]")) return;
      this.density = event.target.value;
      this.updatePreviews();
    };
    this.el.addEventListener("change", this.onDensityChange);
    this.updatePreviews();
  },

  updated() {
    this.updatePreviews();
  },

  destroyed() {
    this.el.removeEventListener("change", this.onDensityChange);
    this.modeObserver.disconnect();
    this.frameObserver.disconnect();
  },

  updatePreviews() {
    const picker = this.el.querySelector("[data-preview-density]");
    if (picker) {
      picker.value = this.density;
      this.el.dataset.jidokaDensity = this.density;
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
    if (this.density === "compact") url.searchParams.set("density", this.density);

    const src = url.pathname + url.search;
    if (frame.getAttribute("src") !== src) frame.setAttribute("src", src);
  },
};

window.storybook = {
  Hooks: { ...hooks, AdvancedChatPlayback, AdvancedChatSuggestions, ComponentReview },
};
