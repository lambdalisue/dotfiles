import os
from pathlib import Path
import subprocess
import tempfile
import unittest


HELPER = Path(__file__).resolve().parents[2] / "home/local/bin/git-credential-oauth-interactive"


class OAuthInteractiveTest(unittest.TestCase):
    def run_helper(self, operation="get", **overrides):
        with tempfile.TemporaryDirectory() as directory:
            git = Path(directory) / "git"
            git.write_text(
                '#!/bin/sh\n'
                'if [ "$1" = config ]; then\n'
                '  printf "%s" "$MOCK_INTERACTIVE"\n'
                '  exit 0\n'
                'fi\n'
                'printf "oauth-called:%s\\n" "$*"\n'
            )
            git.chmod(0o755)
            env = {**os.environ, "PATH": directory + ":/usr/bin:/bin"}
            for key in ("GIT_TERMINAL_PROMPT", "GCM_INTERACTIVE", "MOCK_INTERACTIVE"):
                env.pop(key, None)
            env.update(overrides)
            return subprocess.run(
                ["/bin/sh", str(HELPER), operation],
                input="protocol=https\nhost=forge.example.com\n\n",
                text=True,
                capture_output=True,
                env=env,
                timeout=5,
            )

    def test_interactive_get_delegates(self):
        result = self.run_helper()
        self.assertEqual(result.returncode, 0)
        self.assertEqual(result.stdout, "oauth-called:credential-oauth get\n")

    def test_disabled_prompt_does_not_delegate(self):
        for value in ("0", "false"):
            result = self.run_helper(GIT_TERMINAL_PROMPT=value)
            self.assertEqual((result.returncode, result.stdout), (0, ""))

    def test_disabled_gcm_interactivity_does_not_delegate(self):
        for value in ("never", "false", "0"):
            result = self.run_helper(GCM_INTERACTIVE=value)
            self.assertEqual((result.returncode, result.stdout), (0, ""))

    def test_storage_operations_do_not_launch_oauth(self):
        for operation in ("store", "erase", "capability"):
            result = self.run_helper(operation)
            self.assertEqual((result.returncode, result.stdout), (0, ""))

    def test_disabled_git_interactivity_does_not_delegate(self):
        for value in ("false", "0", "never"):
            result = self.run_helper(MOCK_INTERACTIVE=value)
            self.assertEqual((result.returncode, result.stdout), (0, ""))


if __name__ == "__main__":
    unittest.main()
