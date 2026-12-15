"""Native Text+ animation. Only called on titles Typevelle just created."""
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


def compile_motion(clip, title, node=None):
    """Compile validated motion into native numeric splines on Text+."""
    from .animation import keyframes
    comp = clip.GetFusionCompByIndex(1)
    if node is None:
        node = comp.GetToolList(False, "TextPlus")[1]
    require(comp.GetAttrs()["COMPN_RenderEnd"] == title.stop-title.start-1, "Composition length")
    aspect = node.Width[0]/node.Height[0]
    keys = keyframes(title, aspect)
    comp.Lock()
    try:
        node.StyledText = title.text
        if title.count:
            first = title.entrance.first
            span = title.entrance.last-first
            # Only bounded integers enter this fixed expression.
            node.StyledText.SetExpression(
                f"Text(math.floor(({int(title.text)}*min({span},max(0,time-{first}))+{span}/2)/{span}))")
        node.MotionBlur = int(title.quality=="Cinematic")
        if title.quality=="Cinematic":
            node.Quality=4
            node.ShutterAngle=120
        node.Font = title.style.font
        node.Style = title.style.face
        style=title.style
        node.Red1, node.Green1, node.Blue1 = style.color
        node.LineSpacing=style.line
        node.WordSpacing=style.spacing
        for i,amount in ((2,style.outline),(3,style.shadow),(4,style.background)):
            if not amount:
                continue
            node.SetInput("Enabled"+str(i),1)
            color=style.color if i==2 and style.hollow else (0.,0.,0.) if i==3 else style.ink
            for base,value in zip(("Red","Green","Blue"),color):
                node.SetInput(base+str(i),value)
            if i==2:
                node.Thickness2=style.outline
        if len(keys["X"]) == len(keys["Y"]) == 1:
            node.Center = {1: keys["X"][0], 2: keys["Y"][0]}
        else:
            require(node.AddModifier("Center", "XYPath"), "XYPath unavailable")
            path = node.Center.GetConnectedOutput().GetTool()
            for axis in ("X", "Y"):
                for f, value in keys[axis].items():
                    getattr(path, axis)[f] = value
        for name, points in keys.items():
            if name in ("X", "Y"):
                continue
            if len(points) == 1:
                setattr(node, name, points[0])
            else:
                setattr(node, name, comp.BezierSpline())
                for f, value in points.items():
                    getattr(node, name)[f] = value
    finally:
        comp.Unlock()
    require(abs(node.LineSpacing[0]-style.line)<.00001 and abs(node.WordSpacing[0]-style.spacing)<.00001,
            "Unsupported line or word spacing")
    for i,amount in ((2,style.outline),(3,style.shadow),(4,style.background)):
        if amount:
            require(node.GetInput("Enabled"+str(i),0)==1, "Unsupported text shading")
    require(node.MotionBlur[0]==int(title.quality=="Cinematic"), "Motion blur unavailable")
    require(node.StyledText[0] == title.label(0) and node.Font[0] == title.style.font and
            node.Style[0] == title.style.face, "Unsupported typeface or text")
    return node


def verify_motion(clip, title, full=False, node=None):
    if node is None:
        node = clip.GetFusionCompByIndex(1).GetToolList(False, "TextPlus")[1]
    aspect = node.Width[0]/node.Height[0]
    frames = range(title.stop-title.start) if full else {
        0, title.entrance.first, title.entrance.last, title.exit.first, title.exit.last, title.stop-title.start-1}
    if title.accent and not full:
        frames.update(title.accent.edges(title.stop-title.start))
    for f in frames:
        if title.count:
            require(node.StyledText[f] == title.label(f), "Number animation mismatch")
        point = node.Center[f]
        for key, expected in title.sample(f, aspect).items():
            actual = point[1 if key == "X" else 2] if key in ("X", "Y") else node.GetInput(key, f)
            require(actual is not None and abs(actual-expected) < .00001, f"Motion mismatch {key} at {f}")


def compile_stack(clip, layers, full=False):
    """Merge transparent native text elements into a single title output."""
    comp = clip.GetFusionCompByIndex(1)
    current = comp.GetToolList(False, "TextPlus")[1]
    output = comp.GetToolList(False, "MediaOut")[1]
    nodes = []
    for index, piece in enumerate(layers):
        if index:
            node = comp.AddTool("TextPlus", index*2, -2)
            require(node, "Unable to create text layer")
            node.UseFrameFormatSettings = 1
        else:
            node = current
        compile_motion(clip, piece, node)
        verify_motion(clip, piece, full, node)
        nodes.append(node)
        if index:
            merge = comp.AddTool("Merge", index*2, 0)
            require(merge, "Unable to merge text layers")
            merge.Background = current.Output
            merge.Foreground = node.Output
            current = merge
    if len(nodes)>1:
        output.Input = current.Output
        require(output.Input.GetConnectedOutput().GetTool().Name == current.Name, "Output unavailable")
    return nodes
