// Easel draws the committed links. Keep pointer motion local until release.
export const JidokaFlowBoard = {
  mounted() {
    const root = this.el;
    const controller = new AbortController();
    this.destroyedListeners = () => controller.abort();
    const listen = (type, handler, capture = false) =>
      root.addEventListener(type, handler, { signal: controller.signal, capture });
    const handle = target => target.closest(".jidoka-flow__handle");
    const send = (op, fields) => this.pushEvent(root.dataset.event, {
      op, board: root.id, revision: root.dataset.revision, ...fields
    });

    const position = (step, dx, dy) => {
      const plane = step.parentElement;
      const padding = Number(root.dataset.padding);
      return {
        node: step.dataset.node,
        x: Math.round(Math.max(padding, Math.min(step.offsetLeft + dx, plane.clientWidth - step.offsetWidth - padding))),
        y: Math.round(Math.max(padding, Math.min(step.offsetTop + dy, plane.clientHeight - step.offsetHeight - padding))),
      };
    };

    let drag, suppressClick = false;
    this.cancelDrag = () => {
      if (!drag) return;
      drag.step.style.removeProperty("transform");
      drag.step.removeAttribute("data-dragging");
      drag = null;
    };

    listen("pointerdown", event => {
      suppressClick = false;
      const button = handle(event.target);
      if (!button || event.button !== 0 || !event.isPrimary) return;
      const step = button.closest("[data-node]");
      button.setPointerCapture(event.pointerId);
      drag = {
        id: event.pointerId, step, x: event.clientX, y: event.clientY,
        scale: step.getBoundingClientRect().width / step.offsetWidth
      };
    });
    listen("pointermove", event => {
      if (drag?.id !== event.pointerId) return;
      const dx = (event.clientX - drag.x) / drag.scale;
      const dy = (event.clientY - drag.y) / drag.scale;
      if (!drag.pos && Math.hypot(dx, dy) < 4) return;
      const step = drag.step;
      const pos = drag.pos = position(step, dx, dy);
      step.dataset.dragging = "true";
      step.style.transform = "translate(" + (pos.x - step.offsetLeft) + "px, " + (pos.y - step.offsetTop) + "px)";
    });
    listen("pointerup", event => {
      if (drag?.id !== event.pointerId) return;
      if (drag.pos) {
        suppressClick = true;
        send("move", drag.pos);
      }
      this.cancelDrag();
    });
    listen("lostpointercapture", this.cancelDrag);
    listen("click", event => {
      if (suppressClick && event.detail && handle(event.target)) {
        event.stopImmediatePropagation();
        event.preventDefault();
        suppressClick = false;
      } else if (root.dataset.pending && event.target.matches(".jidoka-flow__plane, .jidoka-flow__view")) {
        send("cancel");
      }
    }, true);
    const arrows = { ArrowUp: [0, -1], ArrowDown: [0, 1], ArrowLeft: [-1, 0], ArrowRight: [1, 0] };
    listen("keydown", event => {
      if (event.key === "Escape" && (drag || root.dataset.pending)) {
        event.preventDefault();
        this.cancelDrag();
        if (root.dataset.pending) send("cancel");
      }
      if (!handle(event.target) || !Object.hasOwn(arrows, event.key)) return;
      event.preventDefault();
      const [x, y] = arrows[event.key];
      const amount = event.shiftKey ? 1 : 8;
      send("move", position(event.target.closest("[data-node]"), x * amount, y * amount));
    });
    this.selected = root.querySelector('[data-selected="true"]');
  },

  beforeUpdate() {
    this.cancelDrag();
  },

  updated() {
    const step = this.el.querySelector('[data-selected="true"]');
    if (step && this.selected !== step) {
      const view = step.closest(".jidoka-flow__view");
      const frame = view.getBoundingClientRect(), rect = step.getBoundingClientRect();
      if (rect.left < frame.left || rect.right > frame.right) view.scrollLeft += rect.left - frame.left - 24;
      if (rect.top < frame.top || rect.bottom > frame.bottom) view.scrollTop += rect.top - frame.top - 24;
    }
    this.selected = step;
  },

  destroyed() {
    this.cancelDrag();
    this.destroyedListeners();
  }
};
