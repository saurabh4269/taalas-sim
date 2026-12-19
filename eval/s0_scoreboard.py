"""Transaction scoreboard for S0 streaming verification (Brief C2).

Compares DUT responses against :mod:`eval.s0_oracle` expectations. Functional
checks are simulated evidence, not measured board or EDA results.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from typing import Iterable, Sequence

from eval.s0_oracle import (
    IllegalCoefficientError,
    WeightTransaction,
    accumulate_ip,
    accumulate_op,
    trits_from_word,
)


@dataclass
class DutWeightResponse:
    tag: int
    trit_word: int
    activation: tuple[int, ...]
    result: int | None = None
    error: bool = False
    error_code: int = 0
    fatal: bool = False


@dataclass
class ScoreboardMismatch:
    kind: str
    detail: str
    tag: int | None = None


@dataclass
class Scoreboard:
    """Tracks accepted requests and checks ordering, payloads, and numerics."""

    schedule: str
    p: int
    pending: list[WeightTransaction] = field(default_factory=list)
    expected_activation: tuple[int, ...] | None = None
    completed: list[tuple[WeightTransaction, DutWeightResponse]] = field(default_factory=list)
    mismatches: list[ScoreboardMismatch] = field(default_factory=list)
    fatal_latched: bool = False
    acc_op: dict[int, int] = field(default_factory=dict)
    acc_ip: dict[int, int] = field(default_factory=dict)

    def expect_stream(self, txs: Iterable[WeightTransaction]) -> None:
        self.pending = list(txs)

    def accept_request(self, tx: WeightTransaction, activation: Sequence[int]) -> None:
        if self.fatal_latched:
            self.mismatches.append(ScoreboardMismatch("fatal_active", "request during fatal", tx.tag))
            return
        if not self.pending:
            self.mismatches.append(ScoreboardMismatch("unexpected", "no pending request", tx.tag))
            return
        head = self.pending[0]
        if head.tag != tx.tag:
            self.mismatches.append(
                ScoreboardMismatch("ordering", f"expected tag {head.tag}, got {tx.tag}", tx.tag)
            )
        if head.trit_word != tx.trit_word:
            self.mismatches.append(ScoreboardMismatch("payload", "trit_word mismatch", tx.tag))
        self.expected_activation = tuple(int(a) for a in activation)

    def observe_response(
        self,
        resp: DutWeightResponse,
        *,
        stalled: bool = False,
    ) -> None:
        if stalled and resp.result is not None:
            self.mismatches.append(
                ScoreboardMismatch("stall", "result changed while stalled", resp.tag)
            )
        if self.fatal_latched and resp.result is not None and not resp.fatal:
            self.mismatches.append(
                ScoreboardMismatch("fatal", "numerical result after fatal", resp.tag)
            )
        if resp.fatal:
            self.fatal_latched = True
            return
        if resp.error:
            return
        if not self.pending:
            self.mismatches.append(ScoreboardMismatch("unexpected_rsp", "response without request", resp.tag))
            return
        tx = self.pending.pop(0)
        if tx.tag != resp.tag:
            self.mismatches.append(
                ScoreboardMismatch("tag", f"rsp tag {resp.tag} != {tx.tag}", resp.tag)
            )
        try:
            trits = trits_from_word(resp.trit_word, self.p)
        except IllegalCoefficientError:
            self.mismatches.append(ScoreboardMismatch("illegal", "illegal trit code", resp.tag))
            return
        if tx.trit_word != resp.trit_word:
            self.mismatches.append(ScoreboardMismatch("trit_word", "response word mismatch", resp.tag))
        act = tuple(int(a) for a in resp.activation)
        if self.expected_activation is not None and act != self.expected_activation:
            self.mismatches.append(
                ScoreboardMismatch("activation", "activation misaligned with request", tx.tag)
            )
        if tx.schedule == "OP":
            if len(act) != 1:
                self.mismatches.append(ScoreboardMismatch("activation", "OP needs one activation", tx.tag))
                return
            key = tx.output_index
            contrib = accumulate_op(trits, act[0])
            self.acc_op[key] = self.acc_op.get(key, 0) + contrib
        else:
            if len(act) != self.p:
                self.mismatches.append(ScoreboardMismatch("activation", "IP needs P activations", tx.tag))
                return
            contrib = accumulate_ip(trits, act)
            self.acc_ip[tx.output_index] = self.acc_ip.get(tx.output_index, 0) + contrib
        self.completed.append((tx, resp))

    def drain_complete(self) -> bool:
        ok = not self.pending
        if self.pending:
            self.mismatches.append(
                ScoreboardMismatch("drain", f"{len(self.pending)} transactions still pending", None)
            )
        return ok

    def after_reset(self, response_seen: bool) -> None:
        if response_seen:
            self.mismatches.append(ScoreboardMismatch("reset", "stale response after reset", None))
        self.pending.clear()
        self.expected_activation = None
        self.completed.clear()
        self.acc_op.clear()
        self.acc_ip.clear()
        self.fatal_latched = False

    @property
    def ok(self) -> bool:
        return not self.mismatches and not self.pending