# Box P-storage sweep. Source this from queue and storage-width scripts.
# A leftover P_SWEEP (e.g. P_SWEEP=1 from a smoke test) must not shrink the
# run. Override only with P_SWEEP_FORCE=1.
# shellcheck shell=sh
P_SWEEP_BOX_DEFAULT="1 8 32 64 128"
if [ -z "${P_SWEEP_FORCE:-}" ]; then
  unset P_SWEEP
fi
# P_SWEEP_BOX may be set to the same default; it does not override FORCE.
export P_SWEEP="${P_SWEEP:-${P_SWEEP_BOX:-$P_SWEEP_BOX_DEFAULT}}"
