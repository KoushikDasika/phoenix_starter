import { useMemo } from "react";
import { useStore } from "zustand";

import { Button } from "@/ui/button";
import { createCounterStore } from "./counter/store";

type CounterProps = {
  initialCount: number;
  pushEvent: (event: string, payload?: Record<string, unknown>) => void;
};

export function Counter({ initialCount, pushEvent }: CounterProps) {
  const store = useMemo(() => createCounterStore(initialCount), [initialCount]);
  const count = useStore(store, (state) => state.count);
  const increment = useStore(store, (state) => state.increment);

  function handleIncrement() {
    const next = count + 1;
    increment();
    pushEvent("counter_changed", { count: next });
  }

  return (
    <div data-testid="counter" className="flex items-center gap-3">
      <span data-testid="count" className="text-2xl font-semibold tabular-nums">
        {count}
      </span>
      <Button onClick={handleIncrement}>Increment</Button>
    </div>
  );
}
