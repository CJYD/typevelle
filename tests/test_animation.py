from unittest import TestCase
from typevelle.animation import *


class Motion(TestCase):
    title = Composition("Study", 10, 70, .5, .5, Stage("drift", 3, 15), Stage("fade", 44, 59))

    def test_directions(self):
        for angle in range(0,360,45):
            a = replace(self.title, entrance=Stage("slide", 0, 10, angle, .1),
                        exit=Stage("slide", 45, 59, angle, .1))
            start, end = a.sample(0,2), a.sample(59,2)
            self.assertAlmostEqual(end["X"]-start["X"], .1*cos(radians(angle)))
            self.assertAlmostEqual(end["Y"]-start["Y"], .2*sin(radians(angle)))

    def test_curves(self):
        for curve in CURVES:
            self.assertEqual(ease(curve, 0), 0)
            self.assertEqual(ease(curve, 1), 1)
        for kind in KINDS:
            a = replace(self.title, entrance=Stage(kind,0,10))
            self.assertEqual(a.sample(10,1), a.sample(30,1))

    def test_sparse(self):
        a = replace(self.title, entrance=Stage("drift",3,15, curve="linear"))
        self.assertEqual(list(keyframes(a,1)["Opacity1"]), [0,3,15,44,59])
        self.assertEqual(keyframes(a,1)["X"], {0:.5})

    def test_overlap(self):
        a,b = crossfade(self.title,replace(self.title,start=60,stop=120),12)
        for f in range(12):
            self.assertAlmostEqual(a.sample(f+50,1)["Opacity1"]+b.sample(f,1)["Opacity1"],1)
        with self.assertRaises(ValueError):
            crossfade(a,b,1)

    def test_conflict(self):
        with self.assertRaises(ValueError):
            replace(self.title,exit=Stage("fade",10,20))

    def test_keyframes(self):
        d=replace(self.title,keys=(Key("X",5,0),Key("X",25,.2),Key("Y",4,-.08),
                                  Key("Opacity1",10,.5),Key("AngleZ",20,4)))
        self.assertAlmostEqual(d.sample(15,1)["X"],.6)
        self.assertAlmostEqual(d.sample(20,1)["Y"],.58)
        self.assertEqual(d.sample(20,1)["Opacity1"],.5)
        self.assertEqual(d.sample(20,1)["AngleZ"],4)
        with self.assertRaises(ValueError):
            replace(d,keys=(Key("X",1,0),Key("X",1,1)))

    def test_counter(self):
        d=replace(self.title,text="123",count=True)
        self.assertEqual([d.label(i) for i in (0,3,9,15,59)],["0","0","62","123","123"])
        for bad in ["01","-1","3.2","10000000","9)","Ⅲ"]:
            with self.assertRaises(ValueError):
                replace(d,text=bad)

    def test_shading_tracks_alpha(self):
        style=Style(outline=.03,shadow=.5,background=.7,hollow=True,spacing=1.2,line=1.4)
        d=replace(self.title,style=style)
        for i in range(60):
            v=d.sample(i,1)
            alpha=self.title.sample(i,1)["Opacity1"]
            self.assertEqual(v["Opacity1"],0)
            self.assertEqual(v["Opacity2"],alpha)
            self.assertEqual(v["Opacity3"],alpha*.5)
            self.assertEqual(v["Opacity4"],alpha*.7)
        for invalid in (dict(outline=-1),dict(hollow=True),dict(ink=[1]),dict(background=1.1)):
            with self.assertRaises(ValueError):
                Style(**invalid)

    def test_reveal(self):
        q=replace(self.title,keys=(Key("End",0,0),Key("End",20,1)))
        self.assertEqual(q.sample(10,1)["End"],.5)
        self.assertEqual(keyframes(q,1)["End"],{0:0,20:1,59:1})

    def test_mirrored_curves(self):
        from typevelle.animation import ease
        for name, mirror in (("cubic", "in-cubic"), ("exponential", "in-exponential")):
            for u in (0, .1, .25, .5, .75, .9, 1):
                self.assertAlmostEqual(ease(mirror, u), 1-ease(name, 1-u), places=9)
        self.assertLess(ease("in-exponential", .5), .05)
        self.assertGreater(ease("exponential", .5), .95)
