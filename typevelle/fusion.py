"""Native Text+ animation. Only called on newly created lab titles."""
from .motion import Title


def require(condition, reason):
    if not condition:
        raise RuntimeError(reason)


def animate(clip, title: Title):
    comp = clip.GetFusionCompByIndex(1)
    require(comp.GetAttrs()["COMPN_RenderEnd"] == title.stop-title.start-1, "Unexpected comp extent")
    comp.Lock()
    try:
        node = comp.GetToolList(False, "TextPlus")[1]
        node.StyledText = title.text
        node.Size = .042
        if not comp.GetToolList(False, "XYPath"):
            require(node.AddModifier("Center", "XYPath"), "Cannot attach path")
        path = comp.GetToolList(False, "XYPath")[1]
        path.X[0] = title.x
        path.Y[0] = title.y-.05
        path.Y[title.rise[0]] = title.y-.05
        path.Y[title.rise[1]] = title.y
        node.Opacity1 = comp.BezierSpline()
        node.Opacity1[title.fade[0]] = float(not title.incoming)
        node.Opacity1[title.fade[1]] = float(title.incoming)
    finally:
        comp.Unlock()
    return node
