import os
import subprocess
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).with_name("netlify-readonly.sh")


def run(*args, env_file=None):
    """Run the wrapper with a throwaway env file. None of these cases reach npx."""
    env = {"PATH": os.environ["PATH"], "HOME": "/nonexistent"}
    if env_file is not None:
        env["NETLIFY_ENV_FILE"] = str(env_file)
    return subprocess.run(["bash", str(SCRIPT), *args], env=env, capture_output=True, text=True)


class NetlifyReadonlyTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.addCleanup(self.dir.cleanup)
        self.env_file = Path(self.dir.name) / "netlify.env"
        self.env_file.write_text("NETLIFY_AUTH_TOKEN=t\nNETLIFY_SITE_ID=s\n")
        self.env_file.chmod(0o600)

    def test_refuses_an_operation_outside_the_allowlist(self):
        result = run("deleteSite", env_file=self.env_file)
        self.assertEqual(result.returncode, 2)
        self.assertIn("listSiteDeploys", result.stderr)

    def test_refuses_when_the_env_file_is_missing(self):
        result = run("getSite", env_file=Path(self.dir.name) / "missing.env")
        self.assertEqual(result.returncode, 1)
        self.assertIn("Missing", result.stderr)

    def test_refuses_an_env_file_that_is_not_mode_600(self):
        self.env_file.chmod(0o644)
        result = run("getSite", env_file=self.env_file)
        self.assertEqual(result.returncode, 1)
        self.assertIn("mode 600", result.stderr)

    def test_a_deploy_operation_needs_a_deploy_id(self):
        result = run("getDeploy", env_file=self.env_file)
        self.assertEqual(result.returncode, 2)
        self.assertIn("deploy_id", result.stderr)

    def test_refuses_a_deploy_id_with_unsafe_characters(self):
        result = run("getDeploy", "abc;rm", env_file=self.env_file)
        self.assertEqual(result.returncode, 2)
        self.assertIn("Invalid deploy_id", result.stderr)

    def test_never_prints_the_token(self):
        result = run("deleteSite", env_file=self.env_file)
        self.assertNotIn("NETLIFY_AUTH_TOKEN=t", result.stdout + result.stderr)


if __name__ == "__main__":
    unittest.main()
