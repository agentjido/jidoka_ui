const JidokaChatTranscript = {
  mounted() {
    this.scroller = this.el.querySelector("[data-chat-scroll]");
    this.content = this.el.querySelector("[data-chat-content]");
    this.following = this.el.dataset.initialPosition === "end";

    this.onScroll = () => this.syncFollowing();
    this.onJump = (event) => {
      if (!event.target.closest("[data-chat-jump]")) return;
      this.scrollToEnd();
      this.syncFollowing();
      this.scroller.focus({ preventScroll: true });
    };
    this.handleEvent("jidoka:chat:follow", ({ id }) => {
      if (id !== this.el.id) return;
      this.scrollToEnd();
      this.syncFollowing();
    });
    this.scroller.addEventListener("scroll", this.onScroll, { passive: true });
    this.el.addEventListener("click", this.onJump);

    this.resize = new ResizeObserver(() => {
      if (this.following) this.scrollToEnd();
      this.syncFollowing();
    });
    this.resize.observe(this.scroller);
    this.resize.observe(this.content);

    if (this.following) this.scrollToEnd();
    this.syncFollowing();
  },

  beforeUpdate() {
    this.syncFollowing();
    this.anchor = null;
    if (this.following) return;

    const viewportTop = this.scroller.getBoundingClientRect().top;
    for (const message of this.content.querySelectorAll("[data-chat-message][id]")) {
      const rect = message.getBoundingClientRect();
      if (rect.bottom > viewportTop) {
        this.anchor = { id: message.id, offset: rect.top - viewportTop };
        break;
      }
    }
  },

  updated() {
    if (this.following) {
      this.scrollToEnd();
    } else if (this.anchor) {
      const message = document.getElementById(this.anchor.id);
      if (message && this.content.contains(message)) {
        const viewportTop = this.scroller.getBoundingClientRect().top;
        this.scroller.scrollTop += message.getBoundingClientRect().top - viewportTop - this.anchor.offset;
      }
    }
    this.syncFollowing();
  },

  syncFollowing() {
    const { scrollHeight, scrollTop, clientHeight } = this.scroller;
    this.following = scrollHeight - scrollTop - clientHeight <= 4;
    this.el.dataset.following = String(this.following);

    const event = this.el.dataset.onFollowChange;
    if (event && this.following !== this.reportedFollowing) {
      this.reportedFollowing = this.following;
      this.pushEvent(event, { following: this.following });
    }
  },

  scrollToEnd() {
    this.scroller.scrollTop = this.scroller.scrollHeight;
  },

  destroyed() {
    this.resize.disconnect();
    this.scroller.removeEventListener("scroll", this.onScroll);
    this.el.removeEventListener("click", this.onJump);
  },
};

// Rich composer. JidokaChatComposer starts it when the composer has data-rich.

function markdown(node) {
  if (node.nodeType === Node.TEXT_NODE) return node.data.replaceAll("\u00a0", " ");
  if (node.nodeType !== Node.ELEMENT_NODE) return "";
  if (node.tagName === "BR") return "\n";

  const text = Array.from(node.childNodes, markdown).join("");
  if (["DIV", "P"].includes(node.tagName)) return text === "\n" ? text : "\n" + text;

  const markers = { B: "**", STRONG: "**", I: "*", EM: "*" };
  const marker = markers[node.tagName];
  if (!marker || !text.trim()) return text;

  return text.replace(/^(\s*)([\s\S]*?\S)(\s*)$/, (_, before, value, after) =>
    before + marker + value + marker + after
  );
}

function visible(element) {
  return element && !element.disabled && element.getClientRects().length > 0;
}

class ChatEditor {
  get form() {
    return this.field.form;
  }

  constructor(hook) {
    this.hook = hook;
    this.root = hook.el;
    this.surface = this.root.querySelector("[data-chat-surface]");
    this.field = this.root.querySelector("[data-chat-field]");
    this.tools = this.root.querySelector("[data-chat-format]");
    this.events = new AbortController();
    const options = { signal: this.events.signal };

    this.required = this.field.required;
    this.field.required = false;
    this.surface.textContent = this.field.value;
    this.root.querySelector("[data-chat-editor-fallback]").hidden = true;
    this.surface.hidden = false;

    this.surface.addEventListener("input", () => this.sync(), options);
    this.surface.addEventListener("paste", (event) => {
      event.preventDefault();
      document.execCommand("insertText", false, event.clipboardData.getData("text/plain"));
    }, options);
    this.surface.addEventListener("drop", (event) => event.preventDefault(), options);
    this.surface.addEventListener("keydown", (event) => this.keydown(event), options);
    document.addEventListener("submit", (event) => {
      if (event.target !== this.form) return;
      this.sync();
      if (this.required && !this.field.value.trim()) {
        event.preventDefault();
        event.stopImmediatePropagation();
        this.surface.focus();
      }
    }, { capture: true, signal: this.events.signal });

    this.tools.addEventListener("mousedown", (event) => {
      if (event.target.closest("button")) event.preventDefault();
    }, options);
    this.tools.addEventListener("click", (event) => {
      const command = event.target.closest("[data-chat-format-command]")?.dataset.chatFormatCommand;
      if (command) this.format(command);
    }, options);
    document.addEventListener("selectionchange", () => this.updateSelection(), options);

    hook.handleEvent("jidoka:chat:draft", ({ id, text, replace }) => {
      if (id !== this.root.id) return;
      const accepts = replace || !this.field.value.trim() || this.field.value === this.starter;
      this.surface.focus();
      if (!accepts) return;
      this.surface.textContent = text;
      this.select(this.endRange());
      this.starter = replace ? null : text;
      this.sync();
    });

    const popup = this.root.querySelector("[data-chat-suggestions]");
    if (popup) this.suggestions = new ChatSuggestions(this, popup, this.events.signal);
    if (this.root.querySelector("[data-dictation-mic]")) {
      this.dictation = new ChatDictation(this, this.events.signal);
    }
    this.updated();
  }

  keydown(event) {
    if (this.suggestions?.keydown(event) || event.defaultPrevented) return;
    if (event.key !== "Enter" || event.isComposing || event.keyCode === 229) return;
    if (event.shiftKey || event.altKey) return;

    const modifier = event.metaKey || event.ctrlKey;
    if (!modifier && this.root.dataset.enterToSend !== "true") return;
    event.preventDefault();
    if (!event.repeat) this.submit();
  }

  submit() {
    this.sync();
    const send = this.root.querySelector("[data-chat-send]:not(:disabled)");
    if (send && send.form === this.form) this.form.requestSubmit(send);
  }

  updated() {
    this.describe();
    this.suggestions?.update();
    this.dictation?.update();
    this.updateSelection();
  }

  // The editor ignores server patches, so copy the field description from its root.
  describe() {
    const id = this.root.querySelector("[data-chat-editor-root]")?.dataset.describedby;
    for (const element of [this.surface, this.field]) {
      if (id) element.setAttribute("aria-describedby", id);
      else element.removeAttribute("aria-describedby");
    }
  }

  disconnected() {
    this.suggestions?.close();
    this.dictation?.reset();
  }

  destroy() {
    this.dictation?.reset();
    this.events.abort();
  }

  sync() {
    const text = Array.from(this.surface.childNodes, markdown).join("").replace(/^\n+|\n+$/g, "");
    if (this.field.value !== text) {
      this.field.value = text;
      this.field.dispatchEvent(new Event("input", { bubbles: true }));
    }
    this.updateSelection();
  }

  updateSelection() {
    const selection = window.getSelection();
    const range = selection?.rangeCount ? selection.getRangeAt(0) : null;
    const inEditor = range && this.surface.contains(range.commonAncestorContainer);
    if (inEditor) this.range = range.cloneRange();
    if (!this.tools.contains(document.activeElement)) {
      this.tools.hidden = !inEditor || range.collapsed;
    }
  }

  select(range) {
    this.surface.focus();
    if (!range || !this.surface.contains(range.commonAncestorContainer)) return;
    const selection = window.getSelection();
    selection.removeAllRanges();
    selection.addRange(range);
  }

  endRange() {
    const range = document.createRange();
    range.selectNodeContents(this.surface);
    range.collapse(false);
    return range;
  }

  insertTranscript(text, recording) {
    const unchanged = this.field.value === recording.draftText;
    const valid = recording.cursor && this.surface.contains(recording.cursor.startContainer);
    const range = unchanged && valid ? recording.cursor : this.endRange();
    const before = range.cloneRange();
    before.setStart(this.surface, 0);
    const after = range.cloneRange();
    after.setEnd(this.surface, this.surface.childNodes.length);
    const leadingSpace = /\S$/.test(before.toString()) ? " " : "";
    const trailingSpace = /^[\p{L}\p{N}]/u.test(after.toString()) ? " " : "";
    this.select(range);
    document.execCommand("insertText", false, leadingSpace + text + trailingSpace);
    this.sync();
  }

  format(command) {
    this.select(this.range);
    document.execCommand(command);
    this.sync();
  }
}

class ChatSuggestions {
  constructor(editor, popup, signal) {
    this.editor = editor;
    this.surface = editor.surface;
    this.popup = popup;
    const options = { signal };

    this.surface.setAttribute("aria-autocomplete", "list");
    this.surface.setAttribute("aria-controls", popup.id);
    this.surface.addEventListener("input", (event) => {
      if (!event.isComposing) this.refresh();
    }, options);
    this.surface.addEventListener("click", () => this.refresh(), options);
    this.surface.addEventListener("compositionstart", () => this.close(), options);
    this.surface.addEventListener("compositionend", () => this.refresh(), options);
    this.surface.addEventListener("blur", () => this.close(), options);
    document.addEventListener("selectionchange", () => this.update(), options);

    // Keep focus and the insertion point in the editor during pointer selection.
    popup.addEventListener("mousedown", (event) => event.preventDefault(), options);
    popup.addEventListener("click", (event) => {
      const option = event.target.closest("[role=option]");
      const index = this.matches?.indexOf(option) ?? -1;
      if (index >= 0) this.choose(index);
    }, options);
  }

  update() {
    if (this.token) this.refresh();
  }

  triggers() {
    return Array.from(this.popup.querySelectorAll("[data-suggestion-group]"), (group) =>
      group.dataset.suggestionGroup
    );
  }

  tokenAtCursor() {
    const selection = window.getSelection();
    if (document.activeElement !== this.surface || !selection?.isCollapsed || !selection.rangeCount) return null;
    const range = selection.getRangeAt(0);
    const { startContainer: node, startOffset } = range;
    if (node.nodeType !== Node.TEXT_NODE || !this.surface.contains(node)) return null;

    const triggers = this.triggers().map((trigger) => trigger.replace(/[\\\]^-]/g, "\\$&")).join("");
    if (!triggers) return null;
    const pattern = new RegExp(`(?:^|[\\s([{"'“‘])([${triggers}])([\\p{L}\\p{M}\\p{N}_-]*)$`, "u");
    const match = node.data.slice(0, startOffset).match(pattern);
    if (!match) return null;

    const [, trigger, query] = match;
    const suffix = node.data.slice(startOffset).match(/^[\p{L}\p{M}\p{N}_-]*/u)[0];
    const replacement = range.cloneRange();
    replacement.setStart(node, startOffset - query.length - 1);
    replacement.setEnd(node, startOffset + suffix.length);
    return { trigger, query, range: replacement };
  }

  available(option) {
    const selector = option.dataset.suggestionControl;
    return !selector || visible(this.editor.root.querySelector(selector));
  }

  refresh() {
    const token = this.tokenAtCursor();
    if (!token) return this.close();

    const query = token.query.toLocaleLowerCase();
    let matches = [];
    for (const group of this.popup.querySelectorAll("[data-suggestion-group]")) {
      const active = group.dataset.suggestionGroup === token.trigger;
      const options = Array.from(group.querySelectorAll("[role=option]"));
      for (const option of options) {
        const show = active && this.available(option) &&
          option.dataset.suggestionMatch.split(" ").some((name) => name.includes(query));
        option.hidden = !show;
        if (show) matches.push(option);
      }
      group.hidden = !active || !options.some((option) => !option.hidden);
    }
    if (!matches.length) return this.close();

    const kept = this.token?.trigger === token.trigger ? this.matches?.[this.index] : null;
    this.token = token;
    this.matches = matches;
    this.popup.hidden = false;
    this.highlight(Math.max(matches.indexOf(kept), 0));
  }

  highlight(index, scroll = false) {
    this.index = index;
    const selected = this.matches[index];
    for (const option of this.popup.querySelectorAll("[role=option]")) {
      option.setAttribute("aria-selected", String(option === selected));
      option.toggleAttribute("data-highlighted", option === selected);
    }
    this.surface.setAttribute("aria-activedescendant", selected.id);
    if (scroll) selected.scrollIntoView({ block: "nearest" });
  }

  close() {
    this.token = null;
    this.matches = null;
    this.popup.hidden = true;
    this.surface.removeAttribute("aria-activedescendant");
  }

  choose(index) {
    if (!this.token) return;
    const { trigger, range } = this.token;
    const option = this.matches[index];
    this.close();
    if (!option || !this.surface.contains(range.commonAncestorContainer)) return;

    const editor = this.editor;
    editor.select(range);
    const insert = option.dataset.suggestionInsert;
    document.execCommand(insert ? "insertText" : "delete", false, insert || undefined);
    editor.sync();

    const group = this.popup.querySelector(`[data-suggestion-group="${CSS.escape(trigger)}"]`);
    const name = group?.dataset.suggestionField;
    const field = name && editor.form?.elements.namedItem(name);
    if (field && "value" in field) {
      field.value = option.dataset.suggestionValue ?? "";
      field.dispatchEvent(new Event("input", { bubbles: true }));
      field.dispatchEvent(new Event("change", { bubbles: true }));
    }

    const selector = option.dataset.suggestionControl;
    if (selector) editor.root.querySelector(selector)?.click();
  }

  // Returns true when the key event belongs to the open list.
  keydown(event) {
    if (!this.token || event.isComposing || event.altKey || event.metaKey || event.ctrlKey || event.shiftKey) {
      return false;
    }

    if (event.key === "Escape") {
      event.preventDefault();
      this.close();
    } else if (event.key === "ArrowDown" || event.key === "ArrowUp") {
      event.preventDefault();
      const step = event.key === "ArrowDown" ? 1 : -1;
      this.highlight((this.index + step + this.matches.length) % this.matches.length, true);
    } else if (event.key === "Enter" || event.key === "Tab") {
      event.preventDefault();
      this.choose(this.index);
    } else {
      return false;
    }
    return true;
  }
}

const dictationFormats = [
  ["audio/webm;codecs=opus", "webm"],
  ["audio/mp4", "mp4"],
];
let disclosedProvider;

class ChatDictation {
  constructor(editor, signal) {
    this.editor = editor;
    const root = editor.root;
    const part = (name) => root.querySelector(`[data-dictation-${name}]`);
    this.controls = part("controls");
    this.stop = part("stop");
    this.cancel = part("cancel");
    this.meter = part("meter");
    this.clock = part("time");
    this.status = part("status");
    this.notice = part("notice");
    this.message = part("message");
    this.confirm = part("confirm");
    this.retry = part("retry");
    this.discard = part("discard");
    this.phase = "idle";
    const options = { signal };

    root.addEventListener("click", (event) => {
      if (event.target.closest("[data-dictation-mic]")) this.request();
    }, options);
    this.confirm.addEventListener("click", () => this.record(), options);
    this.stop.addEventListener("click", () => this.stopRecording(), options);
    this.cancel.addEventListener("click", () => this.dismiss(), options);
    this.discard.addEventListener("click", () => this.dismiss(), options);
    this.retry.addEventListener("click", () => this.upload(this.recording), options);
    document.addEventListener("submit", (event) => {
      if (event.target !== editor.form || !this.busy()) return;
      event.preventDefault();
      event.stopImmediatePropagation();
    }, { capture: true, signal });
    editor.hook.handleEvent("jidoka:chat:dictation", (result) => this.result(result));
  }

  mic() {
    return this.editor.root.querySelector("[data-dictation-mic]");
  }

  busy() {
    return ["permission", "recording", "transcribing"].includes(this.phase);
  }

  update() {
    const busy = this.busy();
    const recording = this.phase === "recording";
    const mic = this.mic();
    const send = this.editor.root.querySelector("[data-chat-send]");
    if (mic) mic.hidden = busy;
    if (send && busy) send.disabled = true;
    if (send && !busy && send.dataset.dictationDisabled) send.disabled = false;
    if (send) send.dataset.dictationDisabled = busy ? "true" : "";
    this.controls.hidden = !busy;
    this.cancel.setAttribute("aria-label", recording ? "Cancel recording" : "Cancel dictation");
    this.stop.hidden = !recording;
    this.meter.hidden = !recording;
    this.clock.hidden = !recording;
    if (this.status.textContent !== (this.statusText || "")) this.status.textContent = this.statusText || "";
    this.status.dataset.recording = String(recording);
    this.notice.hidden = !["consent", "error"].includes(this.phase);
    this.confirm.hidden = this.phase !== "consent";
    this.retry.hidden = this.phase !== "error" || !this.recording?.blob;
    this.discard.textContent = this.recording?.blob ? "Discard" : "Dismiss";
  }

  request() {
    const mic = this.mic();
    if (!mic || this.busy()) return;
    if (!navigator.mediaDevices?.getUserMedia || typeof MediaRecorder === "undefined") {
      this.fail("This browser cannot record audio. You can still type a message.");
      return;
    }

    const format = dictationFormats.find(([type]) => MediaRecorder.isTypeSupported(type));
    if (!format) {
      this.fail("This browser cannot record audio in a supported format.");
      return;
    }

    this.reset();
    const cursor = this.editor.range?.cloneRange();
    cursor?.collapse(false);
    const data = mic.dataset;
    this.recording = {
      model: data.model,
      provider: data.provider,
      upload: data.upload,
      beginEvent: data.beginEvent,
      cancelEvent: data.cancelEvent,
      limit: Number(data.durationMs),
      maxBytes: Number(data.maxBytes),
      draft: data.draft || "",
      draftText: this.editor.field.value,
      cursor,
      format,
    };
    if (disclosedProvider === this.recording.provider) {
      this.record();
    } else {
      this.phase = "consent";
      this.message.textContent = `When you stop, this recording is sent to ${this.recording.provider} for transcription.`;
      this.update();
      this.confirm.focus();
    }
  }

  async record() {
    const recording = this.recording;
    if (!recording) return;
    disclosedProvider = recording.provider;
    this.phase = "permission";
    this.statusText = "Waiting for microphone access…";
    this.update();
    this.cancel.focus();

    try {
      try {
        recording.audio = new AudioContext();
        recording.audio.resume().catch(() => {});
      } catch {
        // The timer and static bars still show an active recording.
      }
      const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
      if (this.recording !== recording) {
        stream.getTracks().forEach((track) => track.stop());
        return;
      }

      recording.stream = stream;
      const [mimeType] = recording.format;
      const recorder = new MediaRecorder(stream, { mimeType });
      recording.recorder = recorder;
      recording.chunks = [];
      recorder.addEventListener("dataavailable", (event) => {
        if (this.recording === recording && event.data.size > 0) recording.chunks.push(event.data);
      });
      recorder.addEventListener("stop", () => {
        if (this.recording !== recording) return;
        recording.blob = new Blob(recording.chunks, { type: mimeType.split(";")[0] });
        recording.chunks = [];
        this.upload(recording);
      }, { once: true });
      recorder.addEventListener("error", () => {
        if (this.recording === recording) this.fail("The browser could not record audio.");
      }, { once: true });
      stream.getAudioTracks().forEach((track) => track.addEventListener("ended", () => {
        if (this.recording === recording && this.phase === "recording") {
          this.fail("The microphone disconnected. Check the device and try again.");
        }
      }, { once: true }));

      recorder.start();
      recording.startedAt = performance.now();
      this.phase = "recording";
      this.statusText = "Recording";
      this.clock.textContent = "0:00";
      this.update();
      this.startMeter(recording);
      recording.durationTimer = setTimeout(() => this.stopRecording(), recording.limit);
    } catch (error) {
      if (this.recording !== recording) return;
      const message = error.name === "NotAllowedError"
        ? "Microphone access was denied. Allow access in your browser and try again."
        : "The microphone could not be opened. Check the device and try again.";
      this.fail(message);
    }
  }

  stopRecording() {
    if (this.phase !== "recording") return;
    const recording = this.recording;
    recording.duration = Math.min(recording.limit, Math.round(performance.now() - recording.startedAt));
    this.phase = "transcribing";
    this.statusText = "Preparing recording…";
    this.update();
    this.cancel.focus();
    recording.recorder.stop();
    this.release(recording);
  }

  upload(recording) {
    if (!recording?.blob?.size || !recording.duration) {
      this.fail("The recording is empty. Try recording again.");
      return;
    }
    if (recording.blob.size > recording.maxBytes) {
      recording.blob = null;
      this.fail("The recording is too large. Try a shorter recording.");
      return;
    }

    const id = crypto.randomUUID();
    recording.id = id;
    this.phase = "transcribing";
    this.statusText = "Transcribing…";
    this.update();
    this.cancel.focus();
    recording.requestTimer = setTimeout(() => {
      if (this.recording !== recording || recording.id !== id) return;
      this.cancelRequest(recording);
      this.fail("Transcription took too long.");
    }, 45_000);

    this.editor.hook.pushEvent(recording.beginEvent, {
      id,
      model: recording.model,
      draft: recording.draft,
      duration: recording.duration,
    }, (reply) => {
      if (this.recording !== recording || recording.id !== id) return;
      if (!reply?.accepted) {
        recording.blob = null;
        this.fail("Dictation is unavailable. Check the transcription settings.");
        return;
      }
      const [, extension] = recording.format;
      const file = new File([recording.blob], `${id}.${extension}`, { type: recording.blob.type });
      this.editor.hook.upload(recording.upload, [file]);
    });
  }

  result({ id, draft, text, error }) {
    const recording = this.recording;
    if (!recording || id !== recording.id || (draft ?? "") !== recording.draft) return;

    if (error) {
      this.fail(error);
    } else if (typeof text === "string") {
      this.reset();
      this.editor.insertTranscript(text, recording);
    }
  }

  startMeter(recording) {
    const context = this.meter.getContext("2d");
    if (!context) return;
    const reducedMotion = matchMedia("(prefers-reduced-motion: reduce)");
    const levels = Array(72).fill(0);
    const samples = new Float32Array(512);
    const color = getComputedStyle(this.meter).color;

    if (recording.audio) {
      recording.analyser = recording.audio.createAnalyser();
      recording.analyser.fftSize = samples.length;
      recording.audio.createMediaStreamSource(recording.stream).connect(recording.analyser);
    }

    let lastSample = -Infinity;
    const draw = (now) => {
      if (this.phase !== "recording" || this.recording !== recording) return;
      recording.frame = requestAnimationFrame(draw);
      if (now - lastSample < 33) return;
      lastSample = now;
      const elapsed = Math.max(0, Math.floor((now - recording.startedAt) / 1000));
      const time = `${Math.floor(elapsed / 60)}:${String(elapsed % 60).padStart(2, "0")}`;
      if (this.clock.textContent !== time) this.clock.textContent = time;

      if (!reducedMotion.matches && recording.analyser) {
        recording.analyser.getFloatTimeDomainData(samples);
        const rms = Math.sqrt(samples.reduce((sum, value) => sum + value * value, 0) / samples.length);
        levels.shift();
        levels.push(Math.min(Math.sqrt(Math.max(rms - 0.006, 0)) * 2.05, 1));
      }

      const { width, height } = this.meter;
      const step = width / levels.length;
      context.clearRect(0, 0, width, height);
      context.fillStyle = color;
      levels.forEach((level, index) => {
        const strength = reducedMotion.matches ? 0 : level;
        const bar = 2 + strength * (height - 4);
        context.globalAlpha = 0.4 + strength * 0.6;
        context.fillRect(index * step + 1, (height - bar) / 2, step - 3, bar);
      });
    };
    recording.frame = requestAnimationFrame(draw);
  }

  release(recording) {
    if (!recording) return;
    clearTimeout(recording.durationTimer);
    cancelAnimationFrame(recording.frame);
    recording.stream?.getTracks().forEach((track) => track.stop());
    if (recording.audio && recording.audio.state !== "closed") recording.audio.close().catch(() => {});
    recording.stream = null;
    recording.audio = null;
    recording.analyser = null;
  }

  fail(message) {
    const recording = this.recording;
    this.phase = "error";
    if (recording) {
      clearTimeout(recording.requestTimer);
      recording.id = null;
      this.release(recording);
      if (!recording.blob?.size) this.recording = null;
    }
    this.message.textContent = message;
    this.update();
    (this.retry.hidden ? this.discard : this.retry).focus();
  }

  cancelRequest(recording) {
    if (recording?.id) this.editor.hook.pushEvent(recording.cancelEvent, { id: recording.id }, () => {});
  }

  dismiss() {
    this.cancelRequest(this.recording);
    this.reset();
    this.mic()?.focus();
  }

  reset() {
    const recording = this.recording;
    this.recording = null;
    this.phase = "idle";
    this.statusText = "";
    if (recording) {
      clearTimeout(recording.requestTimer);
      if (recording.recorder?.state === "recording") recording.recorder.stop();
      this.release(recording);
    }
    this.update();
  }
}

const JidokaChatComposer = {
  mounted() {
    this.onKeydown = (event) => {
      const field = event.target;
      if (
        this.el.dataset.enterToSend !== "true" ||
        event.defaultPrevented || event.key !== "Enter" || event.shiftKey ||
        event.altKey || event.ctrlKey || event.metaKey ||
        event.isComposing || event.keyCode === 229 ||
        !field.matches("textarea") || !field.form
      ) return;

      event.preventDefault();
      const submit = this.el.querySelector("[data-chat-send]");
      if (!event.repeat && submit && !submit.disabled && submit.form === field.form) {
        field.form.requestSubmit(submit);
      }
    };
    this.el.addEventListener("keydown", this.onKeydown);
    if (this.el.dataset.rich === "true") this.editor = new ChatEditor(this);
  },

  updated() {
    this.editor?.updated();
  },

  disconnected() {
    this.editor?.disconnected();
  },

  destroyed() {
    this.el.removeEventListener("keydown", this.onKeydown);
    this.editor?.destroy();
  },
};

export { JidokaChatTranscript, JidokaChatComposer };
