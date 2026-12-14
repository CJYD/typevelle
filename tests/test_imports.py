from unittest import TestCase
from typevelle.imports import parse
from typevelle.motion import rate


class Imports(TestCase):
    def read(self, data, kind):
        return parse(data, kind, rate("23.976"), 86400, 86520)

    def test_srt(self):
        cue, = self.read("\ufeff1\r\n00:00:01,000 --> 00:00:02,500\r\nTwo\r\nlines", "srt")
        self.assertEqual((cue.start, cue.stop, cue.text, cue.precision), (86424,86460,"Two\nlines","segment"))

    def test_vtt(self):
        cue, = self.read("WEBVTT\n\nNOTE a comment\n\n1\n00:03.000 --> 00:05.000 align:start\n<b>Test</b>", "vtt")
        self.assertEqual((cue.start, cue.stop, cue.text), (86472,86520,"Test"))

    def test_words(self):
        cue, = self.read('{"words":[{"text":"Lens","start":1.5,"end":2}]}', "json")
        self.assertEqual((cue.start, cue.stop, cue.precision), (86436,86448,"word"))

    def test_invalid(self):
        for body, kind in [('{}','json'), ('{"words":[{"text":"x","start":0,"end":9}]}','json'),
                           ('bad','srt'), ('WEBVTT\n\n00:00.010 --> 00:00.011\nTiny','vtt')]:
            with self.assertRaises(ValueError):
                self.read(body, kind)
