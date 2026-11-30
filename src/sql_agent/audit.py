"""Log técnico de auditoria em JSON Lines. Registra SQL e metadados, nunca linhas de dados.

Atenção: o SQL é gravado como recebido, então literais escritos nele (um e-mail num `WHERE`,
por exemplo) ficam no arquivo. Ele é criado com permissão restrita e não deve ser versionado.
"""

from __future__ import annotations

import json
import os
from collections.abc import Mapping
from datetime import UTC, datetime
from pathlib import Path
from typing import Any


class AuditError(Exception):
    """Não foi possível gravar o log de auditoria."""


class AuditLog:
    def __init__(self, path: Path) -> None:
        self._path = path

    def write(self, event: str, payload: Mapping[str, Any]) -> None:
        record = {
            **payload,
            "event": event,
            "timestamp": datetime.now(UTC).isoformat(timespec="milliseconds"),
        }
        line = json.dumps(record, ensure_ascii=False, sort_keys=True, default=str) + "\n"
        try:
            self._path.parent.mkdir(parents=True, exist_ok=True)
            descriptor = os.open(self._path, os.O_WRONLY | os.O_APPEND | os.O_CREAT, 0o600)
            with os.fdopen(descriptor, "a", encoding="utf-8") as handle:
                handle.write(line)
        except OSError as exc:
            raise AuditError("Não foi possível gravar o log de auditoria.") from exc
