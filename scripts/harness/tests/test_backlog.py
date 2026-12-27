"""Exercise backlog transitions against temporary copies, including without Git."""
from pathlib import Path
from shutil import copytree
import subprocess
import sys
import tempfile
import unittest


class BacklogTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        copytree(Path(__file__).resolve().parents[2], self.root / "scripts")
        self.task = "TASK-001-dictation.md"

    def write(self, name, body):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(body, encoding="utf-8")
        return path

    def check(self, expected_error=None):
        result = subprocess.run(
            [sys.executable, "-B", "scripts/validate_requirements.py"],
            cwd=self.root, capture_output=True, text=True,
        )
        if expected_error is None:
            self.assertEqual(result.returncode, 0, result.stderr)
        else:
            self.assertEqual(result.returncode, 1)
            self.assertIn(expected_error, result.stderr)

    def test_empty_registry_and_unresolved_input(self):
        self.check()
        path = self.write("backlog/needs-clarification/" + self.task,
                          "## Status\nneeds-clarification\n## Requirements\n"
                          "- pending — Уточнить судьбу черновика при смене чата.\n")
        self.check()
        self.write("backlog/tasks-ready/" + self.task,
                   path.read_text().replace("needs-clarification", "tasks-ready"))
        path.unlink()
        self.check("pending is allowed only")

    def test_only_approved_requirements_can_enter_ready(self):
        self.write("backlog/tasks-ready/" + self.task,
                   "## Status\ntasks-ready\n## Requirements\n- REQ-KBD-001 — implements\n")
        self.check("unknown REQ-KBD-001")
        req = self.write("docs/requirements/01-клавиатура.md", f"""### REQ-KBD-001. Ввод
**Решение:** предложено
**Реализация:** не начато
**Границы и ограничения:** Диктовка на русском языке.
**Связанные требования:** Нет.
**Изменения:**
- 01.01.2026 — [Постановка](../../backlog/tasks-ready/{self.task})
""")
        self.check("expected 'принято'")
        req.write_text(req.read_text().replace("предложено", "принято"))
        self.check()

    def test_status_id_and_archive_date(self):
        task = self.write("backlog/tasks-ready/" + self.task,
                          "## Status\nrisky\n## Requirements\n"
                          "- none — Обновление инструкции без изменения поведения.\n")
        self.check("expected ## Status tasks-ready")
        task.write_text(task.read_text().replace("risky", "tasks-ready"))
        self.check()
        archive = "backlog/done/2026-12-01/"
        done = self.write(archive + self.task, "## Status\ndone\n## Completion\n"
                          "- completed_at: 2026-12-02\n- completion_date_evidence: test\n")
        self.check("duplicate TASK-001")
        task.unlink()
        self.check("completion evidence")
        done.write_text(done.read_text().replace("2026-12-02", "2026-12-01"))
        self.write(archive + "TASK-001-dictation.plan.md", "Completed plan")
        self.check()
        done.unlink()
        self.check("missing archived task")
