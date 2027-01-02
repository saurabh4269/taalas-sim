"""Transaction scoreboard (S0 §§3.4–3.7)."""

from __future__ import annotations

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
    expected_activation: tuple[int, ...] | None = None
    mismatches: list[Mismatch] = field(default_factory=list)
    fatal_latched: bool = False
    group_acc: dict[int, int] = field(default_factory=dict)

    def expect_stream(self, txs: Iterable[WeightTransaction]) -> None:
        self.pending = list(txs)

    def accept_request(self, tx: WeightTransaction, activation: Sequence[int]) -> None:
        if self.fatal_latched:
            self.mismatches.append(Mismatch("fatal_active", "request while fatal", tx.tag))
            return
        if not self.pending or self.pending[0].tag != tx.tag:
            self.mismatches.append(Mismatch("ordering", "unexpected request order", tx.tag))
            return
        self.expected_activation = tuple(int(a) for a in activation)

    def observe_response(self, resp: DutResponse, *, advance: bool = True) -> None:
        if resp.stalled_hold_violation:
            self.mismatches.append(Mismatch("stall", "metadata moved under stall", resp.tag))
        if self.fatal_latched and not resp.fatal:
            self.mismatches.append(Mismatch("fatal", "response after fatal latch", resp.tag))
        if resp.fatal:
            self.fatal_latched = True
            self.mismatches.append(Mismatch("fatal", "DUT fatal response", resp.tag))
            if advance and self.pending and self.pending[0].tag == resp.tag:
                self.pending.pop(0)
                self.expected_activation = None
            return
        if resp.error:
            self.mismatches.append(Mismatch("error", "DUT error response", resp.tag))
            if advance and self.pending and self.pending[0].tag == resp.tag:
                self.pending.pop(0)
                self.expected_activation = None
            return
        if not self.pending:
            self.mismatches.append(Mismatch("unexpected_rsp", "no pending transaction", resp.tag))
            return
        tx = self.pending[0]
        if tx.tag != resp.tag:
            self.mismatches.append(Mismatch("tag", "tag mismatch", resp.tag))
        if tx.trit_word != resp.trit_word:
            self.mismatches.append(Mismatch("payload", "trit_word mismatch", resp.tag))
        if self.expected_activation is not None and tuple(resp.activation) != self.expected_activation:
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
        contrib = contribution_op(trits, resp.activation[0])
        key = tx.output_base
        self.group_acc[key] = self.group_acc.get(key, 0) + contrib
        if advance:
            self.pending.pop(0)
            self.expected_activation = None

    def inject_bubble(self) -> None:
        """No request accepted; pipeline may still advance empty stage."""
        pass

    def after_reset(self, *, response_seen: bool, record_pending: bool = True) -> None:
        """Clear in-flight state after DUT reset. Never clears ``mismatches``."""
        del record_pending  # pending-at-reset is always recorded (L-204 / re-score 4)
        if response_seen:
            self.mismatches.append(Mismatch("reset", "stale response after reset", None))
        if self.pending:
            self.mismatches.append(
                Mismatch(
                    "reset",
                    f"{len(self.pending)} transactions pending at reset",
                    self.pending[0].tag,
                )
            )
        self.pending.clear()
        self.expected_activation = None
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