"""Transaction scoreboard (S0 §§3.4–3.7)."""

from __future__ import annotations

from collections import deque
from dataclasses import dataclass, field
from typing import Iterable, Sequence

from eval.matched_v2.oracle.accumulate import contribution_op
from eval.matched_v2.oracle.codec import IllegalCoefficientError, trits_from_word
from eval.matched_v2.oracle.transactions import WeightTransaction


@dataclass
class DutResponse:
    tag: int
    trit_word: int
    activation: tuple[int, ...]
    error: bool = False
    fatal: bool = False
    stalled_hold_violation: bool = False


@dataclass
class Mismatch:
    kind: str
    detail: str
    tag: int | None = None


@dataclass
class Scoreboard:
    p: int
    pending: list[WeightTransaction] = field(default_factory=list)
    # The accepted prefix of pending owns one activation per handshake.
    # The rest of pending is still expected, including at drain time.
    accepted: deque[tuple[int, ...]] = field(default_factory=deque)
    mismatches: list[Mismatch] = field(default_factory=list)
    fatal_latched: bool = False
    group_acc: dict[int, int] = field(default_factory=dict)

    def expect_stream(self, txs: Iterable[WeightTransaction]) -> None:
        if self.pending:
            raise ValueError("cannot replace a pending stream without reset")
        self.pending = list(txs)

    @property
    def expected_activation(self) -> tuple[int, ...] | None:
        return self.accepted[0] if self.accepted else None

    def accept_request(self, tx: WeightTransaction, activation: Sequence[int]) -> None:
        if self.fatal_latched:
            self.mismatches.append(Mismatch("fatal_active", "request while fatal", tx.tag))
            return
        index = len(self.accepted)
        if index >= len(self.pending) or self.pending[index] != tx:
            self.mismatches.append(Mismatch("ordering", "unexpected request order", tx.tag))
            return
        self.accepted.append(tuple(int(a) for a in activation))

    def observe_response(self, resp: DutResponse, *, advance: bool = True) -> None:
        if resp.stalled_hold_violation:
            self.mismatches.append(Mismatch("stall", "metadata moved under stall", resp.tag))
        if self.fatal_latched and not resp.fatal:
            self.mismatches.append(Mismatch("fatal", "response after fatal latch", resp.tag))
        if resp.fatal:
            self.fatal_latched = True
        if resp.error or resp.fatal:
            self.mismatches.append(Mismatch("fatal" if resp.fatal else "error", "legal OP stream", resp.tag))
            return
        if not self.accepted:
            self.mismatches.append(Mismatch("unexpected_rsp", "no accepted request", resp.tag))
            return
        tx = self.pending[0]
        if tx.tag != resp.tag:
            self.mismatches.append(Mismatch("tag", "tag mismatch", resp.tag))
        if tx.trit_word != resp.trit_word:
            self.mismatches.append(Mismatch("payload", "trit_word mismatch", resp.tag))
        if tuple(resp.activation) != self.expected_activation:
            self.mismatches.append(Mismatch("activation", "activation misaligned", tx.tag))
        if len(resp.activation) != 1:
            self.mismatches.append(Mismatch("activation", "OP expects one activation", tx.tag))
            return
        try:
            trits = trits_from_word(resp.trit_word, self.p)
        except IllegalCoefficientError:
            self.mismatches.append(Mismatch("illegal", "illegal stored code", resp.tag))
            self.fatal_latched = True
            return
        if advance:
            contrib = contribution_op(trits, resp.activation[0])
            key = tx.output_base
            self.group_acc[key] = self.group_acc.get(key, 0) + contrib
            self.pending.pop(0)
            self.accepted.popleft()

    def inject_bubble(self) -> None:
        """No request accepted; pipeline may still advance empty stage."""
        pass

    def after_reset(self, *, response_seen: bool) -> None:
        if response_seen:
            self.mismatches.append(Mismatch("reset", "stale response after reset", None))
        self.pending.clear()
        self.accepted.clear()
        self.group_acc.clear()
        self.fatal_latched = False

    def drain_complete(self) -> bool:
        if self.pending:
            self.mismatches.append(
                Mismatch("drain", f"{len(self.pending)} transactions pending", None)
            )
        return not self.pending

    @property
    def ok(self) -> bool:
        return not self.mismatches and not self.pending
