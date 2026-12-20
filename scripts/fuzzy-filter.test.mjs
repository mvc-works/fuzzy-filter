import assert from "node:assert/strict";
import test from "node:test";
import * as c from "../js-out/calcit.core.mjs";
import { comp_container } from "../js-out/fuzzy-filter.comp.container.mjs";
import { store, new_reel } from "../js-out/fuzzy-filter.schema.mjs";
import { updater } from "../js-out/fuzzy-filter.updater.mjs";
import { event__GT_edn } from "../js-out/respo.util.format.mjs";
import {
  component_$q_, component_tree, element_$q_, element_children,
  element_name, element_event, element_attrs, render_node_value,
} from "../js-out/respo.util.detect.mjs";

import { format_cirru_edn, option_$o_unwrap_or } from "../js-out/calcit.core.mjs";
import { parse_by_letter } from "../js-out/fuzzy-filter.core.mjs";
import {
  add_event_listener_$x_,
  query_selector,
  set_interval_$x_,
  storage_get,
  storage_set_$x_,
} from "../js-out/js-ffi.browser.mjs";

const formatResult = (text, query) => format_cirru_edn(parse_by_letter(text, query));
const tags = c.init_tags(['store', 'input', 'value', 'type', 'content', 'query']);
const read = (value, key) => c.option_$o_unwrap(c.get(value, key));
const toArr = (xs) => c.listToArray(xs);
const render = (value) => comp_container(new_reel(value), () => undefined);
const inputs = (component) => {
  const found = [];
  const walk = (node) => {
    if (component_$q_(node)) return walk(c.option_$o_unwrap(component_tree(node)));
    if (!element_$q_(node)) return;
    if (element_name(node) === tags.input) found.push(node);
    for (const entry of toArr(element_children(node))) {
      const child = read(entry, c.to_tag('node'));
      if (!c.option_$o_none_$q_(child)) walk(render_node_value(c.option_$o_unwrap(child)));
    }
  };
  walk(component);
  return found;
};

for (const [index, key, value] of [[0, tags.content, 'abc'], [1, tags.query, 'ac']]) {
  test(`actual ${typeof key === 'symbol' ? key.description : (key.value ?? String(key))} input accepts two arguments and dispatches a single Enum`, () => {
    const event = event__GT_edn({ type: "input", target: { value, checked: false } });
    const rendered = inputs(render(store));
    assert.equal(rendered.length, 2);
    const handler = read(element_event(rendered[index]), tags.input);
    assert.equal(handler.length, 2);
    let updated = store;
    handler(event, (...args) => {
      assert.equal(args.length, 1);
      assert.ok(c._$n_enum_$o_nth(args[0], 0) != null);
      updated = updater(store, args[0], 'test-op', 0);
    });
    assert.equal(read(updated, key), value);
    const rerendered = inputs(render(updated));
    const attrs = element_attrs(rerendered[index]);
    let renderedValue;
    for (const pair of toArr(attrs)) {
      const [attrName, attrVal] = toArr(pair);
      if (attrName === tags.value || attrName === 'value') renderedValue = attrVal;
    }
    assert.equal(renderedValue, value);
    assert.equal(read(store, key), index === 0 ? 'this and that to search' : 'that search');
  });
}

test("keeps unmatched suffix when the query finishes first", () => {
  const result = formatResult("abc", "a");
  assert.match(result, /:matches\? true/);
  assert.match(result, /\(\[\] :rest \|bc\)/);
});

test("matches a non-contiguous subsequence", () => {
  const result = formatResult("abc", "ac");
  assert.match(result, /\(\[\] :hit \|a\)/);
  assert.match(result, /\(\[\] :rest \|b\)/);
  assert.match(result, /\(\[\] :hit \|c\)/);
});

test("reports the unmatched query suffix", () => {
  const result = formatResult("abc", "abcd");
  assert.match(result, /:matches\? false/);
  assert.match(result, /\(\[\] :missed \|d\)/);
});

test("typed browser lookup and storage preserve missing values", () => {
  const previousDocument = Object.getOwnPropertyDescriptor(globalThis, "document");
  const previousWindow = Object.getOwnPropertyDescriptor(globalThis, "window");
  const previousStorage = Object.getOwnPropertyDescriptor(globalThis, "localStorage");
  const element = {};
  const values = new Map();
  const storage = {
    get length() { return values.size; },
    getItem: (key) => values.get(key) ?? null,
    setItem: (key, value) => values.set(key, value),
    key: (index) => [...values.keys()][index] ?? null,
    removeItem: (key) => values.delete(key),
    clear: () => values.clear(),
  };
  try {
    globalThis.document = { querySelector: (selector) => selector === ".app" ? element : null };
    globalThis.window = { localStorage: storage };
    globalThis.localStorage = storage;

    assert.equal(option_$o_unwrap_or(query_selector(".app"), null), element);
    assert.equal(option_$o_unwrap_or(query_selector(".missing"), null), null);
    assert.equal(option_$o_unwrap_or(storage_get("fuzzy-filter"), "fallback"), "fallback");
    assert.equal(storage_set_$x_("fuzzy-filter", "saved"), undefined);
    assert.equal(option_$o_unwrap_or(storage_get("fuzzy-filter"), "fallback"), "saved");
  } finally {
    if (previousDocument) Object.defineProperty(globalThis, "document", previousDocument);
    else Reflect.deleteProperty(globalThis, "document");
    if (previousWindow) Object.defineProperty(globalThis, "window", previousWindow);
    else Reflect.deleteProperty(globalThis, "window");
    if (previousStorage) Object.defineProperty(globalThis, "localStorage", previousStorage);
    else Reflect.deleteProperty(globalThis, "localStorage");
  }
});

test("typed browser scheduling registers the expected callback", () => {
  const previousWindow = Object.getOwnPropertyDescriptor(globalThis, "window");
  const previousInterval = Object.getOwnPropertyDescriptor(globalThis, "setInterval");
  const calls = [];
  let intervalCallback;
  try {
    globalThis.window = {
      devicePixelRatio: 1,
      document: {},
      innerHeight: 600,
      innerWidth: 800,
      onbeforeunload: null,
      addEventListener(name, callback) {
        calls.push(name);
        callback({ type: name });
      },
      matchMedia() {
        return { matches: false };
      },
      open() {
        return null;
      },
      postMessage() {},
      removeEventListener() {},
    };
    globalThis.setInterval = (callback, delay) => {
      intervalCallback = callback;
      calls.push(delay);
      return 42;
    };

    const persist = () => calls.push("persist");
    assert.equal(add_event_listener_$x_("beforeunload", persist), undefined);
    assert.equal(set_interval_$x_(persist, 60000), 42);
    intervalCallback();
    assert.deepEqual(calls, ["beforeunload", "persist", 60000, "persist"]);
  } finally {
    if (previousWindow) Object.defineProperty(globalThis, "window", previousWindow);
    else Reflect.deleteProperty(globalThis, "window");
    if (previousInterval) Object.defineProperty(globalThis, "setInterval", previousInterval);
    else Reflect.deleteProperty(globalThis, "setInterval");
  }
});
