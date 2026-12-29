# B2 Goethe Training

Independent Goethe B2-style practice for iPhone and Mac, built with Swift and SwiftUI. Not an official Goethe-Institut exam or certificate.

## Status
Current foundation: portable exam metadata and its unit tests. The native UI, complete original exam, audio, persistence and UI tests are planned; do not treat this as an installable app yet.

## Development

```sh
swift --version
bash scripts/verify.sh
```

Requires Swift 6 or later. For the future app target, use Xcode on macOS. The Linux checks do not certify the Apple UI. CI verifies only, never signs, installs or deploys. See [development guide](docs/development.md) and [agent rules](AGENTS.md).

## Exam reference
[Official adult practice](https://www.goethe.de/de/m/spr/prf/ueb/pb2.html). Our practice content will be original and answer keys reviewed. Feedback is unofficial.

[Exam blueprint and validation plan](docs/exam-blueprint.md). Exam content remains in German; UI and explanations are designed for multiple learner languages.
