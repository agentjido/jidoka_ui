function selectionToken(field) {
  if (field.selectionStart !== field.selectionEnd) return null;
  const left = field.value.slice(0, field.selectionStart);
  const match = left.match(/(?:^|\s)([/@][\p{L}\p{N}-]*)$/u);
  if (!match) return null;
  const end = left.length + (field.value.slice(left.length).match(/^[\p{L}\p{N}-]*/u)?.[0].length ?? 0);
  return { value: match[1], start: left.length - match[1].length, end };
}

export const AdvancedChatSuggestions = {
  mounted() {
    this.controller = new AbortController();
    const signal = this.controller.signal;
    this.el.addEventListener("input", (event) => {
      if (event.target === this.field && !event.isComposing) this.refresh();
    }, { signal });
    this.el.addEventListener("compositionend", () => this.refresh(), { signal });
    this.el.addEventListener("click", (event) => {
      const option = event.target.closest("[data-chat-suggestion]");
      if (option) this.select(option);
      else if (event.target === this.field) this.refresh();
    }, { signal });
    this.el.addEventListener("pointerdown", (event) => {
      if (event.target.closest("[data-chat-suggestion]")) event.preventDefault();
    }, { signal });
    this.el.addEventListener("focusout", (event) => {
      if (event.target === this.field) this.close();
    }, { signal });
    this.el.addEventListener("keydown", (event) => this.keydown(event), { capture: true, signal });
    this.el.addEventListener("keyup", (event) => {
      if (event.target === this.field && ["ArrowLeft", "ArrowRight", "Home", "End"].includes(event.key)) this.refresh();
    }, { signal });
    this.bind();
  },

  updated() {
    this.bind();
    if (this.token) this.refresh();
  },

  bind() {
    this.field = this.el.querySelector("textarea");
    this.list = this.el.querySelector("[data-chat-suggestions]");
    this.options = Array.from(this.list.querySelectorAll("[data-chat-suggestion]"));
    this.field.setAttribute("aria-autocomplete", "list");
    this.field.setAttribute("aria-controls", this.list.id);
    this.field.setAttribute("aria-haspopup", "listbox");
  },

  refresh() {
    const next = selectionToken(this.field);
    if (!next || document.activeElement !== this.field) return this.close();
    const match = next.value.toLocaleLowerCase();
    const keep = this.token?.value === next.value ? this.visible[this.active]?.id : null;
    this.token = next;
    this.visible = this.options.filter((option) => option.dataset.chatSuggestion.toLocaleLowerCase().startsWith(match));
    if (this.visible.length === 0) return this.close();

    for (const option of this.options) option.hidden = !this.visible.includes(option);
    this.list.hidden = false;
    this.activate(Math.max(this.visible.findIndex((option) => option.id === keep), 0));
  },

  activate(index) {
    this.active = index;
    for (const option of this.visible) option.setAttribute("aria-selected", String(option === this.visible[index]));
    this.field.setAttribute("aria-activedescendant", this.visible[index].id);
  },

  close() {
    this.token = null;
    this.list.hidden = true;
    this.field.removeAttribute("aria-activedescendant");
  },

  keydown(event) {
    if (!this.token || event.target !== this.field || event.isComposing || event.keyCode === 229 ||
        event.shiftKey || event.altKey || event.metaKey || event.ctrlKey) return;
    if (!["ArrowDown", "ArrowUp", "Enter", "Escape"].includes(event.key)) return;

    event.preventDefault();
    event.stopPropagation();

    if (event.key === "Escape") this.close();
    if (event.key === "Enter") this.select(this.visible[this.active]);
    if (event.key === "ArrowDown") this.activate((this.active + 1) % this.visible.length);
    if (event.key === "ArrowUp") this.activate((this.active + this.visible.length - 1) % this.visible.length);
  },

  select(option) {
    if (!this.token) return;
    const { start, end } = this.token;
    const source = option.dataset.source;
    this.field.focus();
    this.field.setRangeText(option.dataset.insert ?? "", start, end, "end");
    this.close();
    this.field.dispatchEvent(new Event("input", { bubbles: true }));
    if (source) this.pushEvent("chat-source", { id: source });
  },

  destroyed() {
    this.controller.abort();
  }
};

export const AdvancedChatPlayback = {
  mounted() {
    this.controller = new AbortController();
    this.playing = null;
    this.el.addEventListener("click", (event) => {
      const button = event.target.closest("[data-chat-read-aloud]");
      if (!button) return;
      if (this.playing?.id === button.id) this.stop();
      else this.play(button);
    }, { signal: this.controller.signal });
    this.handleEvent("advanced-chat:stop", () => this.stop());
  },

  updated() {
    if (!this.playing) return;
    const button = document.getElementById(this.playing.id);
    if (button) button.setAttribute("aria-pressed", "true");
    else this.stop();
  },

  play(button) {
    const engine = window.speechSynthesis;
    this.stop();
    const voice = engine?.getVoices().find((candidate) => candidate.localService && candidate.lang.startsWith("en"));
    const message = document.getElementById(button.dataset.chatReadAloud);
    const text = message?.querySelector(".jidoka-chat-message__text")?.textContent.trim();
    if (!voice || !text) {
      this.announce("Read aloud requires an installed English voice.");
      return;
    }

    const utterance = new SpeechSynthesisUtterance(text);
    utterance.voice = voice;
    utterance.rate = Number(this.el.dataset.speechRate ?? 1);
    this.playing = button;
    this.utterance = utterance;
    button.setAttribute("aria-pressed", "true");
    utterance.onstart = () => this.announce("Reading the reply.");
    utterance.onend = () => this.finish(utterance);
    utterance.onerror = () => this.finish(utterance, "Playback ended.");
    engine.speak(utterance);
  },

  finish(utterance, message = "") {
    if (utterance !== this.utterance) return;
    document.getElementById(this.playing.id)?.setAttribute("aria-pressed", "false");
    this.playing = null;
    this.utterance = null;
    this.announce(message);
  },

  stop() {
    if (!this.playing) return;
    this.finish(this.utterance);
    window.speechSynthesis.cancel();
  },

  announce(message) {
    this.el.querySelector("[data-chat-playback-status]").textContent = message;
  },

  disconnected() {
    this.stop();
  },

  destroyed() {
    this.stop();
    this.controller.abort();
  }
};
