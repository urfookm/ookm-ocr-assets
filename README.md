# OOKM OCR Assets

Static model/runtime assets for the OOKM InBody on-device OCR page,
served via GitHub Pages at `v1/vendor/...`.

All binaries are unmodified open-source upstream releases, assembled by
GitHub Actions (`assemble.sh`) from pinned versions and SHA-256 verified:

- PaddleOCR.js 0.4.2 (Apache-2.0) — worker entry + PP-OCRv5/v6 ONNX model tars
- ONNX Runtime Web 1.24.3 (MIT) — WASM runtime
- Tesseract.js 7.0.0 / tesseract.js-core 7.0.0 (Apache-2.0)
- tessdata_fast `eng.traineddata` (Apache-2.0)

No photos, student data, credentials or private material are stored here.
OCR runs entirely on the user's phone; this site only serves model files.
Licenses and notices are included under `v1/vendor/` in the deployed site
and in `src/` in this repository.
