from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import sys


def main() -> int:
    parser = argparse.ArgumentParser(description="Transcribe an authorized local video with Faster-Whisper.")
    parser.add_argument("video", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--model", default="small", choices=("base", "small", "medium"))
    parser.add_argument("--language", default="auto", choices=("auto", "es", "en", "fr", "de", "it", "pt"))
    parser.add_argument("--model-cache", type=Path, required=True)
    args = parser.parse_args()
    if not args.video.is_file():
        parser.error("input video does not exist")

    from faster_whisper import WhisperModel

    args.model_cache.mkdir(parents=True, exist_ok=True)
    model = WhisperModel(
        args.model,
        device="cpu",
        compute_type="int8",
        cpu_threads=max(1, min(os.cpu_count() or 8, 8)),
        num_workers=1,
        download_root=str(args.model_cache),
    )
    language = None if args.language == "auto" else args.language
    segments, info = model.transcribe(
        str(args.video),
        language=language,
        beam_size=5,
        vad_filter=True,
        word_timestamps=True,
        condition_on_previous_text=False,
    )
    transcript = []
    for segment in segments:
        words = [
            {"start": word.start, "end": word.end, "text": word.word, "probability": word.probability}
            for word in (segment.words or [])
        ]
        transcript.append({"start": segment.start, "end": segment.end, "text": segment.text.strip(), "words": words})
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(
        json.dumps({"language": info.language, "language_probability": info.language_probability, "segments": transcript}, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    print(json.dumps({"language": info.language, "segments": len(transcript), "output": str(args.output)}, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"transcription failed: {exc}", file=sys.stderr)
        raise
