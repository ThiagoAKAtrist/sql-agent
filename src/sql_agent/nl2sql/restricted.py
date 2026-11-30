"""Resposta parcial: retira colunas restritas pedidas na lista do `SELECT` externo.

Isto **não é uma barreira de segurança**: o SQL resultante continua passando pelo validador.
Só se retira uma coluna que é, sozinha, um item da lista de seleção. Restrita em filtro,
ordenação, junção, expressão, subconsulta ou `*`, a consulta fica como veio e é rejeitada.
"""

from __future__ import annotations

import sqlglot
from sqlglot import exp
from sqlglot.errors import SqlglotError

from sql_agent.schema.models import SchemaSnapshot
from sql_agent.validation import AccessPolicy
from sql_agent.validation.policy import SQLGLOT_DIALECTS


def _positional(select: exp.Select) -> bool:
    """`ORDER BY 2` ou `GROUP BY 1` mudariam de sentido ao retirar um item da lista."""
    group = select.args.get("group")
    order = select.args.get("order")
    keys = list(group.expressions) if group else []
    keys += [ordered.this for ordered in order.expressions] if order else []
    return any(isinstance(key, exp.Literal) for key in keys)


def drop_restricted_projections(
    sql: str, snapshot: SchemaSnapshot, dialect: str, access: AccessPolicy
) -> tuple[str, tuple[str, ...]]:
    """Devolve o SQL (igual ao recebido se nada mudou) e as colunas `tabela.coluna` retiradas."""
    unchanged: tuple[str, tuple[str, ...]] = (sql, ())
    read = SQLGLOT_DIALECTS.get(dialect.lower())
    if read is None or not access.blocked_columns:
        return unchanged
    try:
        statements = sqlglot.parse(sql, read=read)
    except SqlglotError:
        return unchanged
    if len(statements) != 1 or not isinstance(statements[0], exp.Select):
        return unchanged
    select = statements[0]
    # A regeneração descartaria comentários, que o validador precisa ver e rejeitar.
    if any(node.comments for node in select.walk()) or _positional(select):
        return unchanged

    sources = [select.args.get("from_") or select.args.get("from")]
    sources += select.args.get("joins") or []
    aliases = {
        source.this.alias_or_name.lower(): source.this.name
        for source in sources
        if source is not None and isinstance(source.this, exp.Table)
    }

    kept: list[exp.Expression] = []
    removed: set[str] = set()
    for projection in select.expressions:
        column = projection.unalias()
        found: set[str] = set()
        if isinstance(column, exp.Column) and not isinstance(column.this, exp.Star):
            qualifier = column.table.lower()
            names = [aliases.get(qualifier)] if qualifier else list(aliases.values())
            for name in names:
                table = snapshot.get_table(name) if name else None
                if table is None:
                    continue
                found.update(
                    f"{table.name}.{c.name}"
                    for c in table.columns
                    if c.name.lower() == column.name.lower()
                    and access.blocks_column(table.name, c.name)
                )
        if found:
            removed |= found
        else:
            kept.append(projection)

    # Sem nada permitido não há resposta parcial.
    if not removed or not kept:
        return unchanged
    select.set("expressions", kept)
    return select.sql(dialect=read), tuple(sorted(removed, key=str.lower))
