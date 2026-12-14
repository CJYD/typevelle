from pathlib import Path
from tempfile import TemporaryDirectory
from unittest import TestCase
from unittest.mock import Mock
from typevelle.jobs import allocate, remove, guard, Owned, Journal


class Jobs(TestCase):
    def test_lanes(self):
        self.assertEqual(allocate([(9,12),(1,5),(4,10),(5,9)]), [0,0,1,0])
        self.assertEqual(allocate([(1,2)]*4), [0,1,2,3])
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
