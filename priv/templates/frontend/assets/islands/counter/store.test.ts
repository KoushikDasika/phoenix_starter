import { expect, test } from "vitest";
import { createCounterStore } from "./store";

test("increments from the initial count", () => {
  const store = createCounterStore(2);
  store.getState().increment();
  expect(store.getState().count).toBe(3);
});

test("stores do not share state", () => {
  const first = createCounterStore(0);
  const second = createCounterStore(0);
  first.getState().increment();
  expect(second.getState().count).toBe(0);
});
