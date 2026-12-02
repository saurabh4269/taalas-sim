"""Point Ankhdjet's Hugging Face loader at a local checkpoint directory.

``load_weights`` only accepts a repo id and calls ``snapshot_download``
from inside the function. ``load_config`` (used by ``ankhdjet estimate``)
calls ``hf_hub_download`` the same way. Patching the attributes on the
``huggingface_hub`` module before those calls makes a local folder look
like a snapshot. The patch is process-local.
"""

from __future__ import annotations

from pathlib import Path


def patch_local_repo(folder: str | Path) -> Path:
    import huggingface_hub

    root = Path(folder).resolve()
    if not (root / "config.json").is_file():
        raise FileNotFoundError(f"{root} has no config.json")

    def snapshot_download(repo_id, *args, **kwargs):
        return str(root)

    def hf_hub_download(repo_id, filename, *args, **kwargs):
        path = root / filename
        if not path.is_file():
            raise FileNotFoundError(f"{repo_id}: {path} is not in the local snapshot")
        return str(path)

    huggingface_hub.snapshot_download = snapshot_download
    huggingface_hub.hf_hub_download = hf_hub_download
    return root
