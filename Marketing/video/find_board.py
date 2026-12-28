"""Finds a 4x4 board for the riddle video.

The board can be cleared completely, and exactly one path on it adds up to the
target, so the claim "only one path works" is true.
Usage: python3 find_board.py [target] [seed]
       python3 find_board.py --check episode-1.json
       python3 find_board.py --story episode-2.json
"""
import json, random, sys

SIZE = 4


def neighbours(cell):
    r, c = divmod(cell, SIZE)
    if r > 0: yield cell - SIZE
    if r < SIZE - 1: yield cell + SIZE
    if c > 0: yield cell - 1
    if c < SIZE - 1: yield cell + 1


def paths_for(digits, target):
    """Every path of two or more tiles with this sum, each direction once."""
    found = []

    def walk(path, total):
        if total == target and len(path) > 1 and path[0] < path[-1]:
            found.append(list(path))
        for n in neighbours(path[-1]):
            if n not in path and total + digits[n] <= target:
                path.append(n)
                walk(path, total + digits[n])
                path.pop()

    for start in range(SIZE * SIZE):
        walk([start], digits[start])
    return found


def split(rng):
    """Divides the whole board into paths of 2 to 4 tiles, as on an easy board."""
    free = set(range(SIZE * SIZE))
    parts = []
    while free:
        cell = min(free, key=lambda c: (sum(n in free for n in neighbours(c)), rng.random()))
        path = [cell]
        free.discard(cell)
        length = rng.randint(2, 4)
        while len(path) < length:
            options = [n for n in neighbours(path[-1]) if n in free]
            if not options: break
            path.append(rng.choice(options))
            free.discard(path[-1])
        if len(path) < 2: return None
        parts.append(path)
    return parts


def bends(path):
    steps = [b - a for a, b in zip(path, path[1:])]
    return sum(a != b for a, b in zip(steps, steps[1:]))


def check(file):
    e = json.load(open(file))
    digits, parts = e["digits"], [e["answer"]] + e["rest"]
    assert sorted(c for p in parts for c in p) == list(range(SIZE * SIZE)), "paths do not cover the board"
    assert all(b in neighbours(a) for p in parts + [e["demo"]] for a, b in zip(p, p[1:])), "path is not connected"
    assert sorted(sum(digits[c] for c in p) for p in parts) == e["targets"], "targets do not match the paths"
    found = paths_for(digits, e["target"])
    assert found in ([e["answer"]], [e["answer"][::-1]]), f"{len(found)} paths give {e['target']}"
    print(f"{file}: solvable, exactly one path gives {e['target']}")


def check_story(file):
    """The wrong moves are legal but strand one or two tiles; the right ones clear the board."""
    e = json.load(open(file))
    size, digits = e["size"], e["digits"]
    near = lambda a, b: abs(a // size - b // size) + abs(a % size - b % size) == 1

    def play(moves):
        left, targets = set(range(size * size)), list(e["targets"])
        for m in moves:
            cells = m["cells"]
            assert set(cells) <= left and len(set(cells)) == len(cells) > 1, "tile used twice"
            assert all(near(a, b) for a, b in zip(cells, cells[1:])), "path is not connected"
            targets.remove(sum(digits[c] for c in cells))
            left -= set(cells)
        return left, targets

    assert play(e["right"]) == (set(), []), "the right moves do not clear the board"
    left, targets = play(e["wrong"])
    assert [sum(digits[c] for c in left)] == targets and (len(left) == 1 or len(left) == 2 and not near(*left))
    print(f"{file}: right moves clear the board; wrong moves strand {[digits[c] for c in sorted(left)]}, worth the "
          f"last target {targets[0]}, but {'they do not touch' if len(left) == 2 else 'a path needs two tiles'}")


def main():
    if len(sys.argv) > 2 and sys.argv[1] == "--story":
        return check_story(sys.argv[2])
    if len(sys.argv) > 2 and sys.argv[1] == "--check":
        return check(sys.argv[2])
    target = int(sys.argv[1]) if len(sys.argv) > 1 else 21
    rng = random.Random(int(sys.argv[2]) if len(sys.argv) > 2 else 1)
    cells = range(SIZE * SIZE)
    for _ in range(3000):
        parts = split(rng)
        if not parts or not 5 <= len(parts) <= 6: continue
        answers = [p for p in parts if len(p) == 4 and bends(p) >= 1]
        if not answers: continue
        answer = rng.choice(answers)
        # Start from random digits whose answer adds up, then swap digits as
        # long as that lowers the number of other paths with the same sum.
        digits = [rng.randint(1, 9) for _ in cells]
        while sum(digits[c] for c in answer) != target:
            for c in answer: digits[c] = rng.randint(1, 9)
        others = [c for c in cells if c not in answer]
        count = len(paths_for(digits, target))
        for _ in range(400):
            if count == 1: break
            c = rng.choice(others)
            old, digits[c] = digits[c], rng.randint(1, 9)
            new = len(paths_for(digits, target))
            if new <= count: count = new
            else: digits[c] = old
        targets = sorted(sum(digits[c] for c in p) for p in parts)
        if count != 1 or len(set(digits)) < 6 or len(set(targets)) != len(targets): continue
        if max(digits.count(d) for d in digits) > 4: continue
        rest = [p for p in parts if p is not answer]
        print(json.dumps({"size": SIZE, "digits": digits, "target": target, "answer": answer, "rest": rest,
                          "targets": targets}))
        return
    sys.exit("no board found")


if __name__ == "__main__":
    main()
