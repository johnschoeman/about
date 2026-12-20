import unittest

import pr_checks

PR = {"number": 7, "title": "Fix", "state": "open", "html_url": "https://x/7", "head": {"sha": "abcdef1234567"}}
RUNS = {
    "check_runs": [
        {"id": 11, "name": "check", "status": "completed", "conclusion": "success", "app": {"slug": "github-actions"}},
        {"id": 12, "name": "netlify", "status": "queued", "conclusion": None, "app": {"slug": "netlify"}},
    ]
}


class PrChecksTest(unittest.TestCase):
    def test_first_pr_is_empty_when_no_pull_request_is_open(self):
        self.assertEqual(pr_checks.first_pr([]), "")

    def test_first_pr_returns_the_first_pull_request_as_json(self):
        self.assertIn('"number": 7', pr_checks.first_pr([PR]))

    def test_summary_shows_number_title_and_short_sha(self):
        self.assertEqual(pr_checks.summary(PR), "PR #7: Fix (open)\nhead abcdef12  https://x/7")

    def test_check_runs_list_a_job_line_only_for_github_actions(self):
        lines = pr_checks.check_runs(RUNS).splitlines()
        self.assertIn("    job 11", lines)
        self.assertNotIn("    job 12", lines)

    def test_check_runs_show_a_dash_for_a_missing_conclusion(self):
        self.assertTrue(pr_checks.check_runs(RUNS).splitlines()[2].endswith(" -"))

    def test_job_ids_list_only_github_actions_runs(self):
        self.assertEqual(pr_checks.job_ids(RUNS), "11")

    def test_statuses_show_context_state_and_url(self):
        out = pr_checks.statuses({"statuses": [{"context": "deploy", "state": "success", "target_url": "https://p"}]})
        self.assertIn("deploy", out)
        self.assertTrue(out.endswith("https://p"))

    def test_steps_skip_setup_post_and_complete_steps(self):
        data = {"steps": [
            {"name": "Set up job", "conclusion": "success", "status": "completed"},
            {"name": "Run tests", "conclusion": "failure", "status": "completed"},
            {"name": "Post Checkout", "conclusion": "success", "status": "completed"},
        ]}
        out = pr_checks.steps(data)
        self.assertIn("Run tests", out)
        self.assertNotIn("Set up", out)
        self.assertNotIn("Post ", out)


if __name__ == "__main__":
    unittest.main()
