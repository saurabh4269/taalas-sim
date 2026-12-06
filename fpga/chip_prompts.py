"""AXI/UART prompt matrix for bit-exact chip tests (Codex review item 6)."""

from __future__ import annotations

from model.reference import TinyModel

from fpga.fixed import T_MAX


def _fold(model: TinyModel, text: str) -> str:
    return "".join(c if c in model.stoi else " " for c in text.lower())


def chip_test_cases(model: TinyModel) -> list[tuple[str, int]]:
    """(prompt, n_new) pairs within T_MAX and in-vocab."""
    letters = [c for c in model.itos if c.isalpha()]
    space = " " if " " in model.itos else letters[0]
    one = letters[0]
    cases: list[tuple[str, int]] = [
        (one, 0),
        (one + space, 0),
        ("once upon a time", 0),
        ("once upon a time", 4),
        ("once upon a time", 16),
        (_fold(model, "the little girl went"), 8),
    ]
    if len(letters) >= 2:
        unit = one + space
        for n_char in (159, 160):
            if n_char > T_MAX:
                continue
            reps = (n_char + len(unit) - 1) // len(unit)
            long_p = (unit * reps)[:n_char]
            if len(long_p) != n_char:
                continue
            try:
                if len(model.encode(long_p)) != n_char:
                    continue
            except ValueError:
                continue
            cases.append((long_p, 0))
    if len(letters) >= 3:
        long_p = (one + space) * 30 + one
        if len(long_p) <= min(127, T_MAX - 1):
            cases.append((long_p, 0))
    out: list[tuple[str, int]] = []
    for prompt, n_new in cases:
        try:
            ids = model.encode(prompt)
        except ValueError:
            continue
        if len(ids) + n_new > T_MAX:
            continue
        out.append((prompt, n_new))
    return out