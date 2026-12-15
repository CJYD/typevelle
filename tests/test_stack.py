from unittest import TestCase
from dataclasses import asdict
from typevelle.animation import Composition, Style, Stage
from typevelle.stack import pieces


class WordTest(TestCase):
    title = Composition("Clean light", 10, 60, .35, .68, Stage("drift", 0, 6), Stage("drift", 40, 49))
    word = dict(text="LIGHT", style=asdict(Style(size=.15)), onset=9, dx=.04, dy=.1)

    def test_group(self):
        item, = pieces(self.title,[self.word])
        self.assertEqual(item.entrance.first,9)
        self.assertEqual(item.entrance.last,15)
        self.assertEqual(item.exit,self.title.exit)
        self.assertAlmostEqual(item.y,.58)
        self.assertEqual(item.sample(8,1)["Opacity1"],0)
        self.assertEqual(item.sample(15,1)["Opacity1"],1)

    def test_limit(self):
        for words in ([self.word]*13,[dict(self.word,onset=40)],[dict(self.word,dy=-.6)]):
            with self.assertRaises(ValueError):
                pieces(self.title,words)

    def test_independent(self):
        hero=dict(self.word,motion=asdict(Stage("pop",0,8,curve="back")))
        a,b=pieces(self.title,[hero,self.word])
        self.assertEqual(a.entrance,Stage("pop",9,17,curve="back"))
        self.assertEqual(b.entrance.kind,"drift")
        self.assertEqual(a.exit,b.exit)
        with self.assertRaises(ValueError):
            pieces(self.title,[dict(hero,motion=asdict(Stage("fade",2,7)))])

    def test_accent_bounds(self):
        from typevelle.animation import keyframes
        accent=dict(first=10,last=19,color=[1,.5,0])
        layer,=pieces(self.title,[dict(self.word,accent=accent)])
        self.assertEqual([layer.sample(f,1)["Green1"] for f in [9,10,18,19]],[1,.5,.5,1])
        self.assertEqual(set(keyframes(layer,1)["Green1"]),{0,9,10,18,19,49})
        for change in (dict(first=-1),dict(last=51),dict(color=[2,1,1])):
            with self.assertRaises(ValueError):
                pieces(self.title,[dict(self.word,accent=dict(accent,**change))])
