# Experiment: Tricycle Multi-Stop Batching

## Hypothesis
Batching two stops into one trip costs no more battery or time per
kilometre than running them separately: the model's battery drain
and ETA are both linear in distance (1%/km flat, 20 km/h constant),
with no per-stop term, so a two-stop trip should cost exactly what
its distance costs — nothing extra for the second stop.

## Method
1. **Stops:** Scenario A (flat, Coal Harbour, all legs 1%/km).
   Generic stops, NOT bottle-return stops — this experiment is
   about multi-stop routing, not about what is carried.
2. **1-stop run:** A1 -> A2, one leg, 313 m.
3. **2-stop run:** A1 -> A2 -> A3, two legs, 313 + 415 = 728 m.
4. **Measure:** battery used and ETA for each run, and the per-km
   rates. If the per-km rates match, battery/ETA hold under
   batching.

## Run (task 148)

Run 2026-11-21, computed from Scenario A's legs (flat, 1%/km,
20 km/h):

| Run | Distance | Battery used | ETA | Per-km battery | Per-km ETA |
|-----|----------|--------------|-----|----------------|------------|
| 1 stop (A1 -> A2) | 0.313 km | 0.31% | 0.9 min | 1.00%/km | 3.0 min/km |
| 2 stops (A1 -> A2 -> A3) | 0.728 km | 0.73% | 2.2 min | 1.00%/km | 3.0 min/km |

Battery and ETA hold exactly under batching: the per-km rates are
identical (1.00%/km, 3.0 min/km) because the model charges distance
only. The second stop adds 415 m of travel and nothing else — no
per-stop battery cost, no per-stop time cost. That is a property of
the model, not a measured fact about real trikes: a real trike
loses time at each stop (slow down, stop, start again), and this
model has no dwell term for it.

## Result
*TBD - Pending task 149*

## Keep/Kill
*TBD - Pending task 149*
