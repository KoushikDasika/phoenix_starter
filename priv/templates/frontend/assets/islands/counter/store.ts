import { createStore } from "zustand/vanilla";

export type CounterState = {
  count: number;
  increment: () => void;
};

// Call this once per island. A store created at module level would be shared
// between visitors when the server renders.
export function createCounterStore(count: number) {
  return createStore<CounterState>((set) => ({
    count,
    increment: () => set((state) => ({ count: state.count + 1 })),
  }));
}
