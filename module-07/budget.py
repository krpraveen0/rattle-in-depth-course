"""Reference policy and exhaustive checks over the u8 input domain."""


def remaining(available: int, cost: int) -> int:
    """Apply the policy to two u8 values."""
    if not (0 <= available < 256 and 0 <= cost < 256):
        raise ValueError("inputs must fit u8")
    return available - cost if cost <= available else available


def main() -> None:
    for available, cost in [(0, 0), (9, 4), (9, 9), (9, 10), (255, 255)]:
        print(f"available={available:3} cost={cost:3} remaining={remaining(available, cost):3}")

    count = 0
    charged = 0
    for available in range(256):
        for cost in range(256):
            actual = remaining(available, cost)
            if not 0 <= actual <= available:
                raise AssertionError((available, cost, actual))
            if cost <= available:
                if actual + cost != available:
                    raise AssertionError((available, cost, actual))
                charged += 1
            elif actual != available:
                raise AssertionError((available, cost, actual))
            count += 1

    print(f"checked={count} accepted={charged} refused={count - charged}")


if __name__ == "__main__":
    main()
