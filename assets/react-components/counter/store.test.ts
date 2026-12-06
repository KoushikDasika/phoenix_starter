import { describe, expect, it } from "vitest";

import { createCounterStore } from "./store";

describe("createCounterStore", () => {
  it("initializes from the given count", () => {
    expect(createCounterStore(3).getState().count).toBe(3);
  });

  it("increments the count", () => {
    const store = createCounterStore(0);
    store.getState().increment();
    store.getState().increment();
    expect(store.getState().count).toBe(2);
  });

  it("keeps separate stores independent", () => {
    const a = createCounterStore(0);
    const b = createCounterStore(10);
    a.getState().increment();
    expect(a.getState().count).toBe(1);
    expect(b.getState().count).toBe(10);
  });
});
