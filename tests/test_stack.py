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
