from dataclasses import replace
from unittest import TestCase
from typevelle.discovery import Clip, map_words
from typevelle.motion import frames, rate, timecode


class DiscoveryTests(TestCase):
    clip = Clip("test", 1800, 1920, True, "av", 40, 136, rate("23.976"), 100, ())
    data = {"language": "en", "segments": [{"speaker": "A", "words": [
        {"text": "(...)"},
        {"text": "trim", "start": "01:00:01:13", "end": "01:00:01:20"},
        {"text": " light", "start": "01:00:02:00", "end": "01:00:02:02"},
        {"text": "end", "start": "01:00:05:12", "end": "01:00:05:16"},
        {"text": "cut", "start": "01:00:05:16", "end": "01:00:05:20"}]}]}

    def test_offsets(self):
        cues, partial = map_words(self.clip, rate("29.97"), "01:00:00:00", self.data)
        self.assertEqual(partial, 1)
        self.assertEqual([(w.text, w.start, w.stop) for w in cues], [("light",1810,1812),("end",1915,1920)])
        self.assertEqual((cues[0].language, cues[0].speaker), ("en","A"))

    def test_reject_uncertain_mapping(self):
        for change in (dict(speed=-100), dict(speed=50), dict(speed=None), dict(stop=1917),
                       dict(source_in=None), dict(fps=None)):
            with self.assertRaises(ValueError):
                map_words(replace(self.clip, **change), rate("29.97"), "01:00:00:00", self.data)

    def test_subframe_words(self):
        # Resolve labels words shorter than a frame with equal start and end.
        data = {"segments": [{"words": [
            {"text": " so", "start": "01:00:02:00", "end": "01:00:02:00"},
            {"text": " fast", "start": "01:00:02:00", "end": "01:00:02:04"}]}]}
        cues, _ = map_words(self.clip, rate("29.97"), "01:00:00:00", data)
        self.assertEqual([(w.text, w.start, w.stop) for w in cues], [("so",1810,1811),("fast",1810,1815)])
        backwards = {"segments": [{"words": [{"text": "x", "start": "01:00:02:04", "end": "01:00:02:00"}]}]}
        with self.assertRaises(ValueError):
            map_words(self.clip, rate("29.97"), "01:00:00:00", backwards)

    def test_drop_roundtrip(self):
        for factor in (1,2):
            fps = rate("29.97" if factor == 1 else "59.94")
            for minute in range(1440):
                boundary = (minute*1800 - 2*(minute-minute//10))*factor
                for f in (max(0,boundary-1), boundary, boundary+4):
                    self.assertEqual(frames(timecode(f, fps, True), fps), f)
