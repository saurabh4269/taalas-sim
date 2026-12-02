"""Shape shared by training, the integer reference, and the Ankhdjet compile.

The projection fan-ins are 128 (attention and the SwiGLU up/gate) and 256
(the down projection). Signed int8 activations are split into two unsigned
passes before they reach ``cirom_grid_ctrl``, whose accumulators are 16-bit.
Each pass is at most ``fan_in * 127``. ``256 * 127 = 32512``, which fits in
signed 16-bit (max 32767). The same bound holds up to fan-in 258.
"""

N_LAYERS = 4
D_MODEL = 128
N_HEADS = 4
HEAD_DIM = D_MODEL // N_HEADS
INTERMEDIATE = 256
MAX_POS = 128
RMS_EPS = 1e-5
ROPE_THETA = 10_000.0

MACRO_ROWS = 64
MACRO_COLS = 32
ACT_W = 8
ACC_W = 16
ACT_MAX = 127
FANIN_LIMIT = 258

# (ir suffix, HF module path under model.layers.N, input dim, output dim)
PROJECTIONS = (
    ("q", "self_attn.q_proj", D_MODEL, D_MODEL),
    ("k", "self_attn.k_proj", D_MODEL, D_MODEL),
    ("v", "self_attn.v_proj", D_MODEL, D_MODEL),
    ("o", "self_attn.o_proj", D_MODEL, D_MODEL),
    ("gate", "mlp.gate_proj", D_MODEL, INTERMEDIATE),
    ("up", "mlp.up_proj", D_MODEL, INTERMEDIATE),
    ("down", "mlp.down_proj", INTERMEDIATE, D_MODEL),
)


def ir_name(block: int, suffix: str) -> str:
    return f"b{block}_{suffix}"


def hf_weight_key(block: int, module_path: str) -> str:
    return f"model.layers.{block}.{module_path}.weight"


def ternary_weight_count() -> int:
    per_layer = sum(n * m for _, _, n, m in PROJECTIONS)
    return N_LAYERS * per_layer
