import unittest
from fractions import Fraction
from unittest.mock import Mock

from typevelle.motion import Edit, Title, frames, ndf, plan, rate
from typevelle.probe import inspect, dialogue_sources


class Timing(unittest.TestCase):
    def test_ndf(self):
        for key in ("23.976", 24, 25, 30, 50, 60, 48):
            fps = rate(key)
            for f in (0, 1, 86447, 500000):
                self.assertEqual(frames(ndf(f, fps), fps), f)

    def test_drop(self):
        for key, factor in (("29.97", 1), ("59.94", 2)):
            fps = rate(key)
            self.assertEqual(frames("01:00:00;00", fps), 107892*factor)
            self.assertEqual(frames("00:10:00;00", fps), 17982*factor)
            with self.assertRaises(ValueError):
                frames("00:01:00;01", fps)

    def test_invalid(self):
        for tc in ("00:00:00:24", "00:00:60:00", "01:00:00;00", "x"):
            with self.assertRaises(ValueError):
                frames(tc, rate(24))

    def test_trim(self):
        cut = Edit(12, 215, 86436, rate("23.976"), rate("23.976"))
        self.assertEqual(cut.map_start(23), 86447)
        for f in (11, 215):
            with self.assertRaises(ValueError):
                cut.map_start(f)

    def test_long_mixed(self):
        cut = Edit(0, 90000, 100, rate("23.976"), rate(25))
        self.assertEqual(cut.map_start(24000), 25125)
        self.assertEqual(cut.source_rate, Fraction(24000, 1001))

    def test_short(self):
        with self.assertRaises(ValueError):
            Title("A", 0, 4, .5, .5, (0, 4), (2, 3))

    def test_plan(self):
        fps = rate("23.976")
        words = [dict(text=word, start=ndf(f, fps), end=ndf(f+2, fps))
                 for word, f in zip("The light changes everything, every frame tells a story,".split(),
                                    [23, 25, 33, 47, 68, 75, 84, 92, 94])]
        data = dict(segments=[dict(words=[dict(text="(...)")]+words)])
        cut = Edit(12, 215, 86436, fps, fps)
        a, b = plan(data, cut)
        self.assertEqual((a.start, b.start, a.stop-b.start), (86447, 86492, 12))
        self.assertEqual(a.start+a.fade[1], b.start+b.fade[1])
        words[0]["text"] = "Different"
        with self.assertRaises(ValueError):
            plan(data, cut)


class Probe(unittest.TestCase):
    def test_offline_project(self):
        app = Mock()
        app.GetProjectManager.return_value.GetCurrentProject.return_value = None
        self.assertEqual(inspect(app)["state"], "no project")

    def test_repeat(self):
        t, clip = Mock(), Mock()
        t.GetTrackCount.return_value = 1
        t.GetItemListInTrack.return_value = [clip, clip]
        self.assertEqual(len(list(dialogue_sources(t))), 2)
        clip.GetMediaPoolItem.return_value.GetTranscription.assert_called_once()
