"""An opt-in short editorial stack. Each independently timed run remains editable."""
from dataclasses import replace

from .animation import Composition, Style


def pieces(group: Composition, rows: list) -> list[Composition]:
    if not isinstance(rows, list) or len(rows)>12:
        raise ValueError("Use up to twelve elements per stack")
    if rows and group.count or len(rows)>1 and group.quality=="Performance":
        raise ValueError("Select a single title for this mode")
    result = []
    for row in rows:
        first = row["onset"]
        if type(first) is not int or first < 0 or first >= group.exit.first:
            raise ValueError("Word onset must precede exit")
        start = max(first, group.entrance.first)
        end = min(group.exit.first, start+group.entrance.last-group.entrance.first)
        stage = replace(group.entrance, first=start, last=end)
        if stage.kind in ("none", "slide") and first:
            stage = replace(stage, kind="drift" if stage.kind=="slide" else "fade")
        result.append(replace(group, text=row["text"], style=Style(**row["style"]),
                              x=group.x+row["dx"], y=group.y-row["dy"], entrance=stage))
    return result or [group]
