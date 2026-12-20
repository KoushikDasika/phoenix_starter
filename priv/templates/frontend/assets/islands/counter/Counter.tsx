import { useState } from "react";
import { useStore } from "zustand";
import type { LiveProps } from "live_react";

import { Button } from "@/components/ui/button";
import { createCounterStore } from "./store";

type CounterProps = Pick<LiveProps, "pushEvent"> & { initialCount: number };

export function Counter({ initialCount, pushEvent }: CounterProps) {
  const [store] = useState(() => createCounterStore(initialCount));
  const count = useStore(store, (state) => state.count);

  function handleClick() {
    store.getState().increment();
    pushEvent("counter_changed", { count: store.getState().count });
  }

  return (
    <div className="flex items-center gap-3">
      <output className="text-2xl font-semibold tabular-nums">{count}</output>
      <Button onClick={handleClick}>Increment</Button>
    </div>
  );
}
