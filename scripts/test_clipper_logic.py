import unittest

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


if __name__ == "__main__":
    unittest.main(verbosity=2)
