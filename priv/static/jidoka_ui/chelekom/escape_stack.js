// Overlays that close on Escape, in the order they opened. Dialogs, drawers,
// and popovers share this stack, so one Escape closes only the topmost layer.
const stack = [];

export function pushLayer(layer) {
  popLayer(layer);
  stack.push(layer);
}

export function popLayer(layer) {
  const i = stack.indexOf(layer);
  if (i >= 0) stack.splice(i, 1);
}

// The top layer calls preventDefault, so a lower layer that sees the same
// event after the top layer has closed does not close too.
export function ownsEscape(layer, event) {
  return !event.defaultPrevented && (stack.length === 0 || stack[stack.length - 1] === layer);
}
