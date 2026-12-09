import { createStore } from "zustand/vanilla";

export type CounterStore = {
  count: number;
  increment: () => void;
};

// One store per island instance; never a module-level singleton, so separate
// islands (and separate server renders) cannot share or mutate each other.
export function createCounterStore(initial: number) {
  return createStore<CounterStore>((set) => ({
    count: initial,
    increment: () => set((state) => ({ count: state.count + 1 })),
  }));
}
