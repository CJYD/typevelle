from pathlib import Path
from tempfile import TemporaryDirectory
from unittest import TestCase
from unittest.mock import Mock
from typevelle.jobs import allocate, place, track_name, remove, guard, Owned, Journal


class Jobs(TestCase):
    def test_lanes(self):
        self.assertEqual(allocate([(9,12),(1,5),(4,10),(5,9)]), [0,0,1,0])
        self.assertEqual(allocate([(1,2)]*4), [0,1,2,3])
        # Reused tracks take titles that fit; the rest get new lanes.
        self.assertEqual(place([(10,20),(15,25),(30,40)], {4:[(0,12)]}),
                         [("new",0),("track",4),("track",4)])
        self.assertEqual(place([(1,5)], {}), [("new",0)])
        self.assertEqual(track_name({"TYPEVELLE — Titles","TYPEVELLE — Titles 02"}), "TYPEVELLE — Titles 03")
        self.assertEqual(track_name({"Video 1"}), "TYPEVELLE — Titles")
        with self.assertRaises(ValueError):
            allocate([(1,1)])

    def test_no_authority(self):
        manager = Mock()
        r = Owned("project","timeline","clip",3,"hash")
        with TemporaryDirectory() as d:
            journal = Journal(Path(d))
            for confirmed in (False,True):
                with self.assertRaises(RuntimeError):
                    remove(manager, r, journal, confirmed=confirmed)
            manager.GetCurrentProject.assert_not_called()

    def test_guard(self):
        manager = Mock()
        project = manager.GetCurrentProject.return_value
        project.GetUniqueId.return_value = "project"
        project.GetCurrentTimeline.return_value.GetUniqueId.return_value = "timeline"
        guard(manager, ("project","timeline"))
        with self.assertRaises(RuntimeError):
            guard(manager, ("project","other"))

    def test_readback_and_consumption(self):
        from typevelle.jobs import find_receipt
        from dataclasses import asdict
        with TemporaryDirectory() as d:
            folder = Path(d)
            receipt = Owned("p","t","a",2,"signature")
            journal = Journal(folder)
            journal.log("bound",project="p",timeline="t")
            journal.log("verified",**asdict(receipt))
            self.assertEqual(find_receipt(folder, ("p","t"), "a")[1],receipt)
            with self.assertRaises(RuntimeError):
                find_receipt(folder, ("p","wrong"), "a")
            journal.log("removing",clip="a")
            with self.assertRaises(RuntimeError):
                find_receipt(folder, ("p","t"), "a")

    def test_interrupted_lock_restoration(self):
        from typevelle.jobs import Batch
        from unittest.mock import patch
        app=Mock()
        manager=app.GetProjectManager.return_value
        project=manager.GetCurrentProject.return_value
        project.GetUniqueId.return_value="p"
        t=project.GetCurrentTimeline.return_value
        t.GetUniqueId.return_value="t"
        t.GetTrackCount.side_effect=lambda kind: int(kind=="audio")
        t.GetItemListInTrack.return_value=[]
        t.GetIsTrackLocked.side_effect=[False,True]
        def interrupted(*args):
            project.GetUniqueId.return_value="other"
            raise RuntimeError("original error")
        with TemporaryDirectory() as d:
            journal=Journal(Path(d))
            batch=Batch(app,("p","t"),journal)
            with patch.object(batch,"_run",side_effect=interrupted):
                with self.assertRaisesRegex(RuntimeError,"original error"):
                    batch.run([],None)
            t.SetTrackLock.assert_called_once_with("audio",1,True)
            self.assertEqual(batch.pending_locks,[("audio",1)])
            self.assertIn("restore_pending",journal.path.read_text())
