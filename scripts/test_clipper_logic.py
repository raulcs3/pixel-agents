import unittest
import tempfile
from pathlib import Path
from unittest.mock import patch

import office
from office import clip_segments_for_window, validate_clip_count_capacity


class ClipperLogicTests(unittest.TestCase):
    def test_request_fits_exactly(self) -> None:
        validate_clip_count_capacity(45.0, 3, 15.0)

    def test_rejects_request_that_cannot_fit_complete_clips(self) -> None:
        with self.assertRaisesRegex(ValueError, "al menos 45 s"):
            validate_clip_count_capacity(44.0, 3, 15.0)

    def test_selects_only_segments_overlapping_clip(self) -> None:
        segments = [
            {"start": 0.0, "end": 2.0, "text": "antes"},
            {"start": 1.5, "end": 2.5, "text": "entra parcialmente"},
            {"start": 3.0, "end": 4.0, "text": "dentro"},
            {"start": 4.0, "end": 5.0, "text": "después"},
        ]

        selected = clip_segments_for_window(segments, 2.0, 4.0)

        self.assertEqual([item["text"] for item in selected], ["entra parcialmente", "dentro"])


class ClipperProgressionTests(unittest.TestCase):
    def test_talent_tree_reflects_real_xp_and_marks_future_skill_as_planned(self) -> None:
        fresh = office.clipper_talent_tree_payload(0)
        experienced = office.clipper_talent_tree_payload(200)
        self.assertEqual(fresh[0]["status"], "mastered")
        self.assertEqual(fresh[1]["status"], "in_progress")
        self.assertEqual(experienced[1]["status"], "mastered")
        self.assertEqual(experienced[2]["status"], "mastered")
        self.assertEqual(experienced[-1]["status"], "planned")
        self.assertIsNone(experienced[-1]["xp_required"])


class ClipperProfileTests(unittest.TestCase):
    def setUp(self) -> None:
        self.original_profiles = office.clipper_profiles
        self.original_path = office.CLIPPER_PROFILES_PATH
        self.original_error = office.clipper_profiles_load_error
        self.temp_directory = tempfile.TemporaryDirectory(prefix="clipper-profiles-test-")
        office.CLIPPER_PROFILES_PATH = Path(self.temp_directory.name) / "clipper_profiles.json"
        office.clipper_profiles = office.default_clipper_profiles(office.agent_settings["presenter"])
        office.clipper_profiles_load_error = ""

    def tearDown(self) -> None:
        office.clipper_profiles = self.original_profiles
        office.CLIPPER_PROFILES_PATH = self.original_path
        office.clipper_profiles_load_error = self.original_error
        self.temp_directory.cleanup()

    def test_builtin_profiles_are_available_with_independent_settings(self) -> None:
        profiles = office.clipper_profiles["profiles"]
        self.assertEqual([item["id"] for item in profiles], ["tiktok", "youtube_shorts", "instagram_reels"])
        self.assertEqual(profiles[0]["settings"]["edit_pace"], "fast")
        self.assertEqual(profiles[2]["settings"]["edit_pace"], "balanced")
        profiles[0]["settings"]["aspect_ratio"] = "1:1"
        self.assertEqual(profiles[1]["settings"]["aspect_ratio"], "9:16")

    def test_custom_profile_crud_and_default_survive_reload(self) -> None:
        original = office.clipper_profiles["profiles"][0]
        created = office.apply_clipper_profile_action({"action": "create", "name": "Podcast", "settings": original["settings"]})
        profile_id = created["selected_profile_id"]
        changed = dict(original["settings"])
        changed.update({"aspect_ratio": "1:1", "export_format": "mov"})
        office.apply_clipper_profile_action({"action": "save", "id": profile_id, "settings": changed})
        office.apply_clipper_profile_action({"action": "set_default", "id": profile_id})
        duplicate = office.apply_clipper_profile_action({"action": "duplicate", "id": "youtube_shorts", "name": "Shorts editado"})
        office.apply_clipper_profile_action({"action": "delete", "id": duplicate["selected_profile_id"]})
        office.load_clipper_profiles()
        saved = next(item for item in office.clipper_profiles["profiles"] if item["id"] == profile_id)
        self.assertEqual(saved["settings"]["aspect_ratio"], "1:1")
        self.assertEqual(saved["settings"]["export_format"], "mov")
        self.assertEqual(office.clipper_profiles["default_profile_id"], profile_id)

    def test_builtin_profile_cannot_be_deleted(self) -> None:
        with self.assertRaisesRegex(ValueError, "no se pueden eliminar"):
            office.apply_clipper_profile_action({"action": "delete", "id": "tiktok"})


class ClipperReferenceTests(unittest.TestCase):
    def setUp(self) -> None:
        self.original_references = office.clipper_references
        self.original_path = office.CLIPPER_REFERENCES_PATH
        self.original_profile_path = office.CLIPPER_PROFILES_PATH
        self.original_error = office.clipper_references_load_error
        self.original_profiles = office.clipper_profiles
        self.temp_directory = tempfile.TemporaryDirectory(prefix="clipper-references-test-")
        office.CLIPPER_REFERENCES_PATH = Path(self.temp_directory.name) / "clipper_references.json"
        office.CLIPPER_PROFILES_PATH = Path(self.temp_directory.name) / "clipper_profiles.json"
        office.clipper_references = []
        office.clipper_references_load_error = ""
        office.clipper_profiles = office.default_clipper_profiles(office.agent_settings["presenter"])

    def tearDown(self) -> None:
        office.clipper_references = self.original_references
        office.CLIPPER_REFERENCES_PATH = self.original_path
        office.CLIPPER_PROFILES_PATH = self.original_profile_path
        office.clipper_references_load_error = self.original_error
        office.clipper_profiles = self.original_profiles
        self.temp_directory.cleanup()


class ClipperAutomationTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temp_directory = tempfile.TemporaryDirectory(prefix="clipper-automations-test-")
        self.root = Path(self.temp_directory.name)
        self.source = self.root / "incoming"
        self.destination = self.root / "finished"
        self.source.mkdir()
        self.originals = {
            "path": office.CLIPPER_AUTOMATIONS_PATH,
            "profile_path": office.CLIPPER_PROFILES_PATH,
                        "items": office.clipper_automations,
            "error": office.clipper_automations_load_error,
            "profiles": office.clipper_profiles,
            "history": office.task_history,
            "state": dict(office.state),
        }
        office.CLIPPER_AUTOMATIONS_PATH = self.root / "automations.json"
        office.CLIPPER_PROFILES_PATH = self.root / "profiles.json"
        office.clipper_automations = []
        office.clipper_automations_load_error = ""
        office.clipper_profiles = office.default_clipper_profiles(office.agent_settings["presenter"])
        office.task_history = []
        office.state.update(status="idle", agent_id="", task_id="")

    def tearDown(self) -> None:
        office.CLIPPER_AUTOMATIONS_PATH = self.originals["path"]
        office.CLIPPER_PROFILES_PATH = self.originals["profile_path"]
        office.clipper_automations = self.originals["items"]
        office.clipper_automations_load_error = self.originals["error"]
        office.clipper_profiles = self.originals["profiles"]
        office.task_history = self.originals["history"]
        office.state.clear()
        office.state.update(self.originals["state"])
        self.temp_directory.cleanup()

    def _create(self) -> str:
        response = office.apply_clipper_automation_action({
            "action": "create", "name": "TikTok diario",
            "source_directory": str(self.source), "destination_directory": str(self.destination),
            "profile_id": "tiktok", "interval_minutes": 1440, "clip_count": 1,
            "minimum_age_minutes": 0, "mode": "supervised", "enabled": True,
        })
        return str(response["selected_automation_id"])

    def test_persists_automation_and_keeps_existing_files_out_of_first_scan(self) -> None:
        old_video = self.source / "old.mp4"
        old_video.write_bytes(b"old")
        automation_id = self._create()
        self.assertTrue(office.CLIPPER_AUTOMATIONS_PATH.is_file())
        self.assertIn("old.mp4", office.clipper_automations[0]["seen_files"][0])
        new_video = self.source / "new.mp4"
        new_video.write_bytes(b"new")
        candidates = office._automation_video_candidates(office.clipper_automations[0], office.datetime.now(office.timezone.utc))
        self.assertEqual([item[0].name for item in candidates], ["new.mp4"])
        office.apply_clipper_automation_action({"action": "pause", "id": automation_id})
        self.assertFalse(office.clipper_automations[0]["enabled"])

    def test_supervised_scan_creates_pending_approval_using_existing_engine_path(self) -> None:
        automation_id = self._create()
        video = self.source / "new.mp4"
        video.write_bytes(b"video")
        tool_dir = self.root / "tools"
        tool_dir.mkdir()
        (tool_dir / "ffmpeg.exe").write_bytes(b"")
        python = self.root / "python.exe"
        whisper = self.root / "whisper.py"
        python.write_bytes(b"")
        whisper.write_bytes(b"")
        with patch.object(office, "FFMPEG_BIN_DIR", tool_dir), patch.object(office, "CLIPPER_PYTHON", python), patch.object(office, "WHISPER_HELPER", whisper):
            result = office.run_clipper_automation_once(automation_id, now=office.datetime.now(office.timezone.utc))
        self.assertEqual(result["queued"], 1)
        pending = next(item for item in office.task_history if item.get("automation_id") == automation_id)
        self.assertEqual(pending["state"], "Pendiente de aprobación")
        self.assertEqual(pending["source_path"], str(video.resolve()))
        omitted = office.resolve_automation_approval(str(pending["id"]), "reject")
        self.assertFalse(omitted["approved"])
        self.assertEqual(pending["state"], "Omitida")

    def test_referenced_profile_cannot_be_deleted_while_automation_is_enabled(self) -> None:
        settings = dict(office.clipper_profiles["profiles"][0]["settings"])
        custom = office.apply_clipper_profile_action({"action": "create", "name": "Perfil de prueba", "settings": settings})
        office.apply_clipper_automation_action({
            "action": "create", "name": "Usa perfil de prueba",
            "source_directory": str(self.source), "destination_directory": str(self.destination),
            "profile_id": custom["selected_profile_id"], "interval_minutes": 1440, "clip_count": 1,
            "minimum_age_minutes": 0, "mode": "supervised", "enabled": True,
        })
        with self.assertRaisesRegex(ValueError, "Elimina primero"):
            office.apply_clipper_profile_action({"action": "delete", "id": custom["selected_profile_id"]})

class ClipperReferenceStyleTests(ClipperReferenceTests):
    def test_reference_binding_is_persisted_and_used_for_pace(self) -> None:
        reference = {
            "id": "ref-abcdef123456", "name": "Cortes ágiles", "filename": "sample.mp4", "instructions": "Mantén el tono.",
            "created_at": "2026-11-26T00:00:00+00:00",
            "analysis": {"schema_version": 1, "recommendations": {"edit_pace": "fast"}},
        }
        office.clipper_references = [reference]
        self.assertTrue(office.persist_clipper_references())
        office.clipper_references = []
        office.load_clipper_references()
        self.assertEqual(office.clipper_references[0]["id"], reference["id"])
        settings = dict(office.clipper_profiles["profiles"][0]["settings"])
        settings.update({"reference_style_id": reference["id"], "edit_pace": "reference"})
        office.apply_clipper_profile_action({"action": "save", "id": "tiktok", "settings": settings})
        office.validate_reference_style_binding(settings)
        self.assertEqual(office.clipper_profiles["profiles"][0]["settings"]["edit_pace"], "reference")

    def test_invalid_or_missing_reference_is_rejected(self) -> None:
        with self.assertRaisesRegex(ValueError, "no es válida"):
            office.validate_agent_settings("presenter", {"reference_style_id": "../outside"})
        with self.assertRaisesRegex(ValueError, "no existe"):
            office.validate_reference_style_binding({"reference_style_id": "ref-abcdef123456"})


class ClipperChatTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temp_directory = tempfile.TemporaryDirectory(prefix="clipper-chat-test-")
        self.temp = Path(self.temp_directory.name)
        self.original_profiles = office.clipper_profiles
        self.original_active = office.active_agent_ids
        self.original_state = dict(office.state)
        self.original_ffmpeg = office.FFMPEG_BIN_DIR
        self.original_python = office.CLIPPER_PYTHON
        self.original_helper = office.WHISPER_HELPER
        self.original_video_dir = office.AUTHORIZED_VIDEO_DIR
        self.original_output_dir = office.CLIP_OUTPUT_DIR
        office.clipper_profiles = office.default_clipper_profiles(office.agent_settings["presenter"])
        office.active_agent_ids = set(self.original_active) | {"presenter"}
        office.FFMPEG_BIN_DIR = self.temp / "bin"
        office.FFMPEG_BIN_DIR.mkdir()
        (office.FFMPEG_BIN_DIR / "ffmpeg.exe").touch()
        office.CLIPPER_PYTHON = self.temp / "python.exe"
        office.CLIPPER_PYTHON.touch()
        office.WHISPER_HELPER = self.temp / "whisper.py"
        office.WHISPER_HELPER.touch()
        with office.state_lock:
            office.state.update(status="idle", task_id="", result="", error="")

    def tearDown(self) -> None:
        office.clipper_profiles = self.original_profiles
        office.active_agent_ids = self.original_active
        office.FFMPEG_BIN_DIR = self.original_ffmpeg
        office.CLIPPER_PYTHON = self.original_python
        office.WHISPER_HELPER = self.original_helper
        office.AUTHORIZED_VIDEO_DIR = self.original_video_dir
        office.CLIP_OUTPUT_DIR = self.original_output_dir
        with office.state_lock:
            office.state.clear()
            office.state.update(self.original_state)
        self.temp_directory.cleanup()

    def test_chat_rejects_more_clips_than_the_engine_supports(self) -> None:
        answer = office.handle_clipper_chat("Genera 5 clips para TikTok")
        self.assertIn("hasta 3 clips", answer)

    def test_chat_uses_profile_and_overrides_for_local_clip_task(self) -> None:
        source_root = self.temp / "authorized"
        source_root.mkdir()
        source = source_root / "podcast.mp4"
        source.touch()
        output_root = self.temp / "exports"
        office.AUTHORIZED_VIDEO_DIR = source_root
        office.CLIP_OUTPUT_DIR = output_root
        captured = {}

        def fake_run(task_id, actual_source, languages, count, duration, output, settings, profile_id):
            captured.update(source=actual_source, languages=languages, count=count, duration=duration,
                            output=output, settings=settings, profile_id=profile_id)
            with office.state_lock:
                office.state.update(status="done", result="Clipper creó 2 clips.")

        def fake_estimate(*_args):
            acquired = office.state_lock.acquire(blocking=False)
            if not acquired:
                raise AssertionError("estimate_clipper_duration no debe ejecutarse con state_lock retenido")
            office.state_lock.release()
            return 42

        message = "Prepara 2 clips para TikTok de podcast.mp4 con subtítulos más grandes"
        with office.state_lock:
            office.state.update(status="working", agent_id="presenter", task=message, phase="Respondiendo en el chat")
        with patch.object(office, "create_task_record", return_value="test-task"), \
             patch.object(office, "estimate_clipper_duration", side_effect=fake_estimate), \
             patch.object(office, "run_clipper_task", side_effect=fake_run):
            answer = office.handle_clipper_chat(message)

        self.assertEqual(answer, "Clipper creó 2 clips.")
        self.assertEqual(captured["source"], source)
        self.assertEqual(captured["profile_id"], "tiktok")
        self.assertEqual(captured["count"], 2)
        self.assertEqual(captured["settings"]["subtitle_size"], "large")


if __name__ == "__main__":
    unittest.main(verbosity=2)
