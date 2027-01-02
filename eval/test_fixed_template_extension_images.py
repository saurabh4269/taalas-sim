"""Fixed-template extension image catalog (does not alter frozen 50/50 protocol)."""

from __future__ import annotations

from eval.matched_v2.prospective_v2.constants import N_TRITS
from eval.matched_v2.prospective_v2.fixed_template_extension import (
    FIXED_TEMPLATE_VERIFY_IMAGE_SPECS,
    checkerboard_alt_codes,
    degenerate_pos_codes,
    extension_digest,
    random_dense_codes,
)
from eval.matched_v2.prospective_v2.images import HOLDOUT_IMAGE_SPECS, resolve_codes, spec_by_id


def test_extension_specs_distinct_from_holdout_protocol() -> None:
    holdout_ids = {s.image_id for s in HOLDOUT_IMAGE_SPECS}
    ext_ids = {s.image_id for s in FIXED_TEMPLATE_VERIFY_IMAGE_SPECS}
    assert len(ext_ids) >= 3
    assert ext_ids.isdisjoint(holdout_ids)


def test_extension_codes_n_trits_and_populations() -> None:
    assert len(degenerate_pos_codes()) == N_TRITS
    assert all(c == 1 for c in degenerate_pos_codes())

    cb = checkerboard_alt_codes()
    assert len(cb) == N_TRITS
    assert set(cb) <= {1, 2}
    assert cb[0] != cb[1]

    rnd = random_dense_codes()
    assert len(rnd) == N_TRITS
    assert 0 not in rnd

    for spec in FIXED_TEMPLATE_VERIFY_IMAGE_SPECS:
        codes = resolve_codes(spec)
        assert len(codes) == N_TRITS
        assert extension_digest(spec) == extension_digest(spec)


def test_spec_by_id_resolves_extension_images() -> None:
    for spec in FIXED_TEMPLATE_VERIFY_IMAGE_SPECS:
        assert spec_by_id(spec.image_id).image_id == spec.image_id