"""Independent verifier for the loom's finite graph. Python 3.9+, no packages."""
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def require(ok, message):
    if not ok:
        raise ValueError(message)


def patterns():
    for name in ("patterns.gd", "ink.gd", "atlas.gd"):
        require((ROOT / "starter" / name).read_bytes() == (ROOT / "reference" / name).read_bytes(),
                "Starter/reference diverged: " + name)
    raw = (ROOT / "starter/patterns.gd").read_text(encoding="utf-8")
    data = [json.loads(line.strip().rstrip(",")) for line in raw.splitlines() if line.lstrip().startswith("{")]
    require(len(data) == 12, "Expected 12 patterns")
    return data


def movement(card):
    # Use source-to-destination routing, the inverse indexing of the game's gather operation.
    out = {}
    for slot, k in enumerate(card):
        out[abs(k) - 1] = (slot, 1 if k > 0 else -1)
    return tuple(out[j] for j in range(len(card)))


def step(state, routing):
    out = [0] * len(state)
    for colour, (slot, face) in zip(state, routing):
        out[slot] = colour * face
    return tuple(out)


def signed_name(state):
    return "".join(chr(64 + k if k > 0 else 96 - k) for k in state)


def search(index, pattern):
    start, goal = tuple(pattern["start"]), tuple(pattern["target"])
    size, cap = len(start), pattern["cap"]
    raw = pattern["cards"]
    require(4 <= size <= 6 and 3 <= len(raw) <= 5 and start != goal, "Invalid board")
    for v in [start, goal, *raw]:
        require(sorted(map(abs, v)) == list(range(1, size+1)), "Not a signed permutation")
    require(all(abs(abs(k)-j) <= 1 for card in raw for j, k in enumerate(card, 1)),
            "Card exceeds adjacent crossing limit")
    cards = list(map(movement, raw))
    pins = {}
    for d, slot, target in pattern["pins"]:
        require(1 <= d <= cap and 1 <= slot <= size and 1 <= abs(target) <= size, "Bad pin")
        pins.setdefault(d, {})[slot - 1] = target
    require(sum(map(len, pins.values())) == len(pattern["pins"]), "Duplicate pin")
    require(list(pins) == sorted(pins), "Pins must be ordered by time")
    final_pin = max(pins, default=0)
    layers = [{start: (1, "")}]
    edges = {}
    wins = []
    explored = jammed = live = 0
    solved = set()
    for depth in range(cap+1):
        nxt = {}
        for src, (multiplicity, prefix) in layers[-1].items():
            node = depth, src
            if src == goal and depth >= final_pin:
                solved.add(node)
                wins.append({"length": depth, "path": prefix, "ways": multiplicity})
                continue
            if depth >= cap:
                continue
            live += 1
            children = []
            for k, card in enumerate(cards, 1):
                explored += 1
                dst = step(src, card)
                if any(dst[r] != v for r, v in pins.get(depth+1, {}).items()):
                    jammed += 1
                    continue
                children.append((str(k), dst))
                seen, first = nxt.get(dst, (0, prefix + str(k)))
                nxt[dst] = seen + multiplicity, first
            edges[node] = children
        if depth < cap:
            layers.append(nxt)
    require(wins and wins[0]["ways"] == 1 and wins[0]["length"] == pattern["par"],
            "Expected unique optimal path at par")
    # Backward distance labels on the breadth-first layers count all reachable
    # prefixes, including states with no legal suffix and terminal states.
    tails, records = {}, []
    rescuable = 0
    for depth in reversed(range(cap+1)):
        for state in layers[depth]:
            node = depth, state
            best = "!"
            if node in solved:
                best = ""
            elif node in edges:
                options = [key + tails[depth+1, dst] for key, dst in edges[node]
                           if tails[depth+1, dst] != "!"]
                if options:
                    rescuable += 1
                    best = min(options, key=lambda s: (len(s), s))
            tails[node] = best
            records.append(f"{depth:02d}:{signed_name(state)}:{best}")
    require(tails[0, start] == wins[0]["path"], "Backward and forward searches disagree")
    digest = hashlib.sha256("\n".join(sorted(records)).encode("ascii")).hexdigest()
    shared = dict(level=index, states=sum(map(len, layers)), live=live, continuable=rescuable,
                  edges=explored, jam_edges=jammed, path=wins[0]["path"], signature=digest)
    return dict(common=shared, widths=list(map(len, layers)), wins=wins, name=pattern["name"],
                cards=len(raw), pins=len(pattern["pins"]), par=pattern["par"], cap=cap)


def verify():
    data = patterns()
    result = [search(k, p) for k, p in enumerate(data, 1)]
    # A deliberate shortcut for the last pattern. With no pin validation the
    # endpoint alone would be accepted after eight moves.
    spec = data[-1]
    state, invalid = tuple(spec["start"]), []
    for d, ch in enumerate("14125423", 1):
        state = step(state, movement(spec["cards"][int(ch)-1]))
        for tick, row, required in spec["pins"]:
            if tick == d and state[row-1] != required:
                invalid.append([tick, row, state[row-1], required])
    require(state == tuple(spec["target"]) and invalid and invalid[0][0] == 3, "Lost shortcut trap")
    summary = {key: sum(p["common"][key] for p in result)
               for key in ("states", "live", "continuable", "edges", "jam_edges")}
    summary["moves"] = sum(p["par"] for p in result)
    summary["cards"] = sum(p["cards"] for p in result)
    summary["unique_optima"] = len(result)
    return dict(totals=summary, endpoint_only=dict(path="14125423", endpoint=state,
                violated_at_or_before_8=invalid, pending_after_8=2), patterns=result)


if __name__ == "__main__":
    print(json.dumps(verify(), ensure_ascii=False, indent=2))
