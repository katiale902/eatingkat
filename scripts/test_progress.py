import unittest
from unittest.mock import patch
import progress

class ProgressTests(unittest.TestCase):
    def test_missing_evidence_preserves_report(self):
        with patch.object(progress, "evidence_paths", return_value=None), patch.object(progress, "OUTPUT") as output:
            with self.assertRaises(SystemExit):
                progress.main()
            output.write_text.assert_not_called()

    def test_required_check(self):
        config = {"milestones": [{"title": "Test", "weight": 10, "evidence": ["a"], "requiredCheck": "unit-tests"}]}
        with patch.object(progress, "CONFIG", config):
            self.assertEqual(progress.compute({"a"}, {})[0], 0)
            self.assertEqual(progress.compute({"a"}, {"unit-tests": True})[0], 10)

    def test_stale_run_rejected(self):
        with patch.object(progress.subprocess, "check_output", return_value="new"), patch.object(progress, "api_json", return_value={"workflow_runs": [{"head_branch": progress.BRANCH, "head_sha": "old", "id": 1}]}):
            self.assertEqual(progress.checks(), {})

if __name__ == "__main__":
    unittest.main()
