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
  },

  destroyed() {
    this.el.removeEventListener("keydown", this.onKeydown);
  },
};

export { JidokaChatTranscript, JidokaChatComposer };
