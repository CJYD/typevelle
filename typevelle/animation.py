"""Frame-local motion. Direction specifies travel in display space, up = 90°."""
from dataclasses import dataclass, replace
from math import cos, sin, radians, exp, isfinite, pi

KINDS = ("none", "fade", "slide", "drift", "scale", "pop", "tracking", "write", "turn")
CURVES = ("linear", "in", "out", "in-out", "cubic", "quartic", "exponential",
          "smoothstep", "overshoot", "back", "spring", "in-cubic", "in-exponential")


def ease(curve: str, u: float) -> float:
    if u <= 0 or u >= 1:
        return min(1., max(0., u))
    return {
        "linear": u, "in": u*u, "out": 1-(1-u)**2,
        "in-out": 2*u*u if u < .5 else 1-2*(1-u)**2,
        "cubic": 1-(1-u)**3, "quartic": 1-(1-u)**4,
        "exponential": (1-2**(-10*u))/(1-2**-10),
        "smoothstep": u*u*(3-2*u),
        "overshoot": 1+(u-1)**2*(2.5*u-1),
        "back": u*u*(2.5*u-1),
        "spring": 1-exp(-7*u)*cos(3*pi*u),
        # Mirrors of "cubic" and "exponential": slow start, accelerating.
        # An exit using these hands off to an entrance using the originals.
        "in-cubic": u**3,
        "in-exponential": (2**(10*u)-1)/(2**10-1),
    }[curve]


@dataclass(frozen=True)
class Stage:
    kind: str
    first: int
    last: int
    angle: float = 90
    distance: float = .06
    curve: str = "smoothstep"
    opacity_curve: str = "linear"

    def __post_init__(self):
        if (self.kind not in KINDS or self.curve not in CURVES or self.opacity_curve not in CURVES
                or type(self.first) is not int or type(self.last) is not int
                or not 0 <= self.first < self.last or not isfinite(self.angle)
                or not 0 <= self.distance <= 2):
            raise ValueError("Invalid stage")


@dataclass(frozen=True)
class Style:
    font: str = "Open Sans"
    face: str = "Semibold"
    size: float = .05
    color: tuple[float, float, float] = (1., 1., 1.)
    tracking: float = 1.
    line: float = 1.
    spacing: float = 1.
    outline: float = 0.
    shadow: float = 0.
    background: float = 0.
    ink: tuple[float,float,float] = (0.,0.,0.)
    hollow: bool = False

    def __post_init__(self):
        if (not self.font.strip() or not self.face.strip() or not .001 <= self.size <= 1
                or not .3<=self.line<=3 or not .2<=self.spacing<=3
                or not 0<=self.outline<=.2 or not 0<=self.shadow<=1 or not 0<=self.background<=1
                or type(self.hollow) is not bool or (self.hollow and not self.outline)
                or len(self.ink)!=3 or any(not 0<=v<=1 for v in self.ink)
                or not .1 <= self.tracking <= 3 or len(self.color) != 3
                or any(not 0 <= v <= 1 for v in self.color)):
            raise ValueError("Invalid typography")


CHANNELS = {"X":(-1.,1.), "Y":(-1.,1.), "Size":(.1,4.), "AngleZ":(-360.,360.),
            "Opacity1":(0.,1.), "End":(0.,1.), "CharacterSpacing":(.1,3.)}


@dataclass(frozen=True)
class Key:
    channel: str
    frame: int
    value: float
    curve: str = "linear"

    def __post_init__(self):
        lo, hi = CHANNELS[self.channel]
        if type(self.frame) is not int or not lo<=self.value<=hi or self.curve not in CURVES:
            raise ValueError("Invalid key")


def interpolate(keys, frame):
    if frame<=keys[0].frame:
        return keys[0].value
    for left,right in zip(keys,keys[1:]):
        if frame<=right.frame:
            u=(frame-left.frame)/(right.frame-left.frame)
            return left.value+(right.value-left.value)*ease(left.curve,u)
    return keys[-1].value


@dataclass(frozen=True)
class Accent:
    first: int
    last: int
    color: tuple[float,float,float]

    def edges(self, duration: int) -> set[int]:
        return {i for i in (self.first-1,self.first,self.last-1,self.last) if 0<=i<duration}


@dataclass(frozen=True)
class Composition:
    text: str
    start: int
    stop: int
    x: float
    y: float
    entrance: Stage
    exit: Stage
    style: Style = Style()
    keys: tuple[Key, ...] = ()
    count: bool = False
    quality: str = "Balanced"
    accent: Accent | None = None

    def label(self, frame):
        if not self.count:
            return self.text
        stage = self.entrance
        span = stage.last-stage.first
        n = min(span, max(0, frame-stage.first))
        return str((2*int(self.text)*n+span)//(2*span))

    def __post_init__(self):
        if self.accent:
            a=self.accent
            if (type(a.first) is not int or type(a.last) is not int or not 0<=a.first<a.last<=self.stop-self.start
                    or len(a.color)!=3 or any(not 0<=v<=1 for v in a.color)):
                raise ValueError("Invalid accent timing or color")
        if self.quality not in ("Performance","Balanced","Cinematic"):
            raise ValueError("Unsupported profile")
        if type(self.count) is not bool or self.count and not (
                1<=len(self.text)<=7 and self.text.isascii() and self.text.isdigit()
                and self.text==str(int(self.text))):
            raise ValueError("Use a whole number from 0 to 9999999")
        if (len(self.keys)>128 or len({(k.frame,k.channel) for k in self.keys})!=len(self.keys)
                or any(not 0<=k.frame<self.stop-self.start for k in self.keys)):
            raise ValueError("Duplicate or out-of-range keyframe")
        if (not self.text.strip() or len(self.text) > 2000 or type(self.start) is not int
                or type(self.stop) is not int or self.start < 0
                or not 0 <= self.x <= 1 or not 0 <= self.y <= 1
                or not self.entrance.last <= self.exit.first < self.exit.last < self.stop-self.start):
            raise ValueError("Check text, position and stage boundaries")

    def sample(self, frame: int, aspect: float) -> dict[str, float]:
        if not 0 <= frame < self.stop-self.start or not isfinite(aspect) or aspect <= 0:
            raise ValueError("Frame or canvas outside composition")
        incoming = frame <= self.entrance.last
        stage = self.entrance if incoming else self.exit
        kind = stage.kind
        u = (frame-stage.first)/(stage.last-stage.first)
        progress = ease(stage.curve, u)
        amount = 1-progress if incoming else progress
        alpha = ease(stage.opacity_curve, u)
        if not incoming:
            alpha = 1-alpha
        distance = amount*stage.distance*(-1 if incoming else 1) if kind in ("slide", "drift") else 0
        scale = {"scale": .32, "pop": .16}.get(kind, 0)
        pop = .065*sin(pi*amount) if kind == "pop" else 0.
        values = dict(X=self.x+distance*cos(radians(stage.angle))/aspect,
                    Y=self.y+distance*sin(radians(stage.angle)),
                    Opacity1=1. if kind in ("none","slide","write") else max(0., min(1., alpha)),
                    Size=self.style.size*(1-scale*amount+pop),
                    CharacterSpacing=self.style.tracking+(.32*amount if kind == "tracking" else 0),
                    End=max(0., min(1., 1-amount)) if kind == "write" else 1.,
                    AngleZ=amount*(-8 if incoming else 8) if kind == "turn" else 0.)
        for channel in {key.channel for key in self.keys}:
            keys=sorted((k for k in self.keys if k.channel==channel),key=lambda k:k.frame)
            v=interpolate(keys,frame)
            if channel in ("X","AngleZ"):
                values[channel]+=v
            elif channel=="Y":
                values[channel]-=v
            else:
                values[channel]*=v
            if channel in ("Opacity1","End"):
                values[channel]=min(1.,max(0.,values[channel]))
        opacity=values["Opacity1"]
        if self.style.outline:
            values["Opacity2"]=opacity
        if self.style.hollow:
            values["Opacity1"]=0.
        if self.style.shadow:
            values["Opacity3"]=opacity*self.style.shadow
        if self.style.background:
            values["Opacity4"]=opacity*self.style.background
        if self.accent:
            color=self.accent.color if self.accent.first<=frame<self.accent.last else self.style.color
            channel="2" if self.style.hollow else "1"
            values.update(zip((base+channel for base in ("Red","Green","Blue")),color))
        return values


def crossfade(a: Composition, b: Composition, length: int) -> tuple[Composition, Composition]:
    if length < 2 or a.start >= b.start or b.start+length >= b.stop:
        raise ValueError("Invalid overlap")
    offset = b.start-a.start
    return (replace(a, stop=b.start+length, exit=Stage("fade", offset, offset+length-1)),
            replace(b, entrance=Stage("fade", 0, length-1)))


def keyframes(title: Composition, aspect: float) -> dict[str, dict[int, float]]:
    """Remove collinear samples. Hold intervals require only boundary keys."""
    a, b = title.entrance, title.exit
    times = sorted({0, *range(a.first, a.last+1), *range(b.first, b.last+1), title.stop-title.start-1})
    extra=set(times)
    if title.accent:
        extra.update(title.accent.edges(title.stop-title.start))
    for channel in {k.channel for k in title.keys}:
        group=sorted((k for k in title.keys if k.channel==channel),key=lambda k:k.frame)
        extra.update(k.frame for k in group)
        for left,right in zip(group,group[1:]):
            if left.curve!="linear":
                extra.update(range(left.frame,right.frame))
    samples = [(f, title.sample(f, aspect)) for f in sorted(extra)]
    result = {}
    for key in samples[0][1]:
        points = []
        for f, values in samples:
            v = values[key]
            while len(points) >= 2:
                i, x = points[-2]
                j, y = points[-1]
                if abs(y-(x+(v-x)*(j-i)/(f-i))) > 1e-10:
                    break
                points.pop()
            points.append((f, v))
        if len(points) == 2 and abs(points[0][1]-points[1][1]) < 1e-10:
            points.pop()
        result[key] = dict(points)
    return result
