#!/usr/bin/env bash
# Assemble OOKM InBody OCR vendor assets from pinned public upstreams.
# Output: site/  (Pages root) containing .nojekyll, index.html, v1/vendor/...
# Every binary is SHA-256 verified against the exact files shipped in
# InBody V0.9 (see EXPECTED below). eng.traineddata.gz is verified by
# decompressed content (gzip wrapper bytes may differ).
set -euo pipefail
cd "$(dirname "$0")"
rm -rf site .dl && mkdir -p site/v1/vendor/paddle/{assets,models,wasm} site/v1/vendor/core site/v1/vendor/lang .dl
V=site/v1/vendor

# --- pinned upstreams (exact versions verified against V0.9 hashes) ---
# @paddleocr/paddleocr-js 0.4.2  -> worker-entry
# onnxruntime-web 1.24.3         -> ort wasm/mjs
# tesseract.js 7.0.0             -> tesseract.min.js, worker.min.js
# tesseract.js-core 7.0.0        -> core/*
# Paddle model tars              -> paddle-model-ecology.bj.bcebos.com (official PaddleOCR.js 0.4.2 asset URLs)
# eng.traineddata                -> tesseract-ocr/tessdata_fast
( cd .dl && npm pack --silent \
  @paddleocr/paddleocr-js@0.4.2 onnxruntime-web@1.24.3 \
  tesseract.js@7.0.0 tesseract.js-core@7.0.0 >/dev/null )
for t in .dl/*.tgz; do d=".dl/$(basename "$t" .tgz)"; mkdir -p "$d"; tar xzf "$t" -C "$d"; done

cp .dl/paddleocr-paddleocr-js-0.4.2/package/dist/assets/worker-entry-C9UNuyOJ.js "$V/paddle/assets/"
cp .dl/onnxruntime-web-1.24.3/package/dist/ort-wasm-simd-threaded.wasm \
   .dl/onnxruntime-web-1.24.3/package/dist/ort-wasm-simd-threaded.jsep.wasm \
   .dl/onnxruntime-web-1.24.3/package/dist/ort-wasm-simd-threaded.mjs \
   .dl/onnxruntime-web-1.24.3/package/dist/ort-wasm-simd-threaded.jsep.mjs "$V/paddle/wasm/"
cp .dl/tesseract.js-7.0.0/package/dist/tesseract.min.js .dl/tesseract.js-7.0.0/package/dist/worker.min.js "$V/"
for f in LICENSE tesseract-core-lstm.js tesseract-core-lstm.wasm tesseract-core-lstm.wasm.js \
         tesseract-core-relaxedsimd-lstm.js tesseract-core-relaxedsimd-lstm.wasm tesseract-core-relaxedsimd-lstm.wasm.js \
         tesseract-core-simd-lstm.js tesseract-core-simd-lstm.wasm tesseract-core-simd-lstm.wasm.js; do
  cp ".dl/tesseract.js-core-7.0.0/package/$f" "$V/core/"
done

BASE=https://paddle-model-ecology.bj.bcebos.com/paddlex/official_inference_model/paddle3.0.0
for m in PP-OCRv5_mobile_det PP-OCRv5_mobile_rec PP-OCRv6_small_det PP-OCRv6_small_rec PP-OCRv6_tiny_det PP-OCRv6_tiny_rec; do
  curl -fsSL -o "$V/paddle/models/${m}_onnx_infer.tar" "$BASE/${m}_onnx_infer.tar"
done
curl -fsSL -o .dl/eng.traineddata https://raw.githubusercontent.com/tesseract-ocr/tessdata_fast/main/eng.traineddata
echo "7d4322bd2a7749724879683fc3912cb542f19906c83bcc1a52132556427170b2  .dl/eng.traineddata" | sha256sum -c -
gzip -n -c .dl/eng.traineddata > "$V/lang/eng.traineddata.gz"

# --- text assets kept in this repo ---
cp src/client.mjs "$V/paddle/client.mjs"
cp src/NOTICE.txt src/SHA256SUMS.txt src/LICENSE-OpenCV.txt src/LICENSE-PaddleOCR.txt src/LICENSE-js-yaml.txt "$V/paddle/"
cp src/TESSERACT-JS-LICENSE.md src/tesseract.min.js.LICENSE.txt src/worker.min.js.LICENSE.txt "$V/"
cp src/lang-LICENSE.txt "$V/lang/LICENSE.txt"
cp src/LICENSE-ONNXRuntime.txt src/ThirdPartyNotices-ONNXRuntime.txt "$V/paddle/wasm/"
cp .nojekyll site/.nojekyll
cp index.html site/index.html

# --- verify every file against V0.9 hashes (eng.gz wrapper excluded, content checked above) ---
cat > .dl/EXPECTED <<'EOF'
b40930bbcf80744c86c46a12bc9da056641d722716c378f5659b9e555ef833e1  vendor/TESSERACT-JS-LICENSE.md
c6596eb7be8581c18be736c846fb9173b69eccf6ef94c5135893ec56bd92ba08  vendor/core/LICENSE
6510efc4e8b45c5465df30679b9911ffe0071cd2ee982fa064e6f5136ef2de85  vendor/core/tesseract-core-lstm.js
66b17df6e20c5329a17ffa9c202a47eaa3e32500b253d4c7f38e7f2bc01457c3  vendor/core/tesseract-core-lstm.wasm
eef5f8b2f8e20e150680b20adaec4a60babafee3adbe8a94583c81fee46e8680  vendor/core/tesseract-core-lstm.wasm.js
a37ac78b707e8d5d3d2e532cc3c4e69b04d127ea44a608f1e7de17640402aa5c  vendor/core/tesseract-core-relaxedsimd-lstm.js
7985c92d4c64e7267d24cadffe1b2a1da6bf8aa55fdcaf953fe94fe122a24545  vendor/core/tesseract-core-relaxedsimd-lstm.wasm
861a536cf9ef8e63cb644d57bab39c388f37f7d6b6f60024b741c5f6b39a59b3  vendor/core/tesseract-core-relaxedsimd-lstm.wasm.js
e48e2f02ddae3716c8dd24bf41cd290d4efa96892d689cdc4013c2545d63f469  vendor/core/tesseract-core-simd-lstm.js
34e8d50cac216427d86bf397d610fdd9f49492539bbcdfbfccc4eda20c810bea  vendor/core/tesseract-core-simd-lstm.wasm
c58b46a4c796c0b8afccf77591d5b875b6896b45d402bbce8caa6f5362447b38  vendor/core/tesseract-core-simd-lstm.wasm.js
33fb8161898e34fcf5c6b8585d6be97642d7e8f34a922e783c6c5c970d0b09ad  vendor/lang/LICENSE.txt
c71d239df91726fc519c6eb72d318ec65820627232b2f796219e87dcf35d0ab4  vendor/paddle/LICENSE-OpenCV.txt
cfc7749b96f63bd31c3c42b5c471bf756814053e847c10f3eb003417bc523d30  vendor/paddle/LICENSE-PaddleOCR.txt
a07bc24468b9654ce76a547d47a2db282d07733b715db4c73a98bd63961f9550  vendor/paddle/LICENSE-js-yaml.txt
3353f089acd9320c79f7b7bfc3fa347a14d415ff9212d539078d04cd792c6161  vendor/paddle/NOTICE.txt
8064a75ab0a8de85e318ef2e325c5819933b9771696fd48540708642f605f288  vendor/paddle/SHA256SUMS.txt
477db3f009c118823a5f9ebe15f1e96c1c464165715ba28a9884290f61addf52  vendor/paddle/assets/worker-entry-C9UNuyOJ.js
4a70527e100307b3bb23a34bfa958d4797612bb88e6bdf0a351bbf8595f3fcbf  vendor/paddle/client.mjs
781056046c9ed77a15c94681605db6a0f62317c2e9cce6931c71da2478d4bc30  vendor/paddle/models/PP-OCRv5_mobile_det_onnx_infer.tar
f7e792bc836f36e7ef895ad47c426d75b0b75b1650caa6d63fe9418441ffba8c  vendor/paddle/models/PP-OCRv5_mobile_rec_onnx_infer.tar
d218f6fbf0f1c23d2161bd6ac7f5eaa6104fa89955c09290497e31008e2618e4  vendor/paddle/models/PP-OCRv6_small_det_onnx_infer.tar
d267ab077a44a0eedb1ea8f8c542d263f211de8e9d7a029bf9fcfff7e5a88fb1  vendor/paddle/models/PP-OCRv6_small_rec_onnx_infer.tar
ff6ab415b0a6e0c488550f2fb5d5046f1719848df220b2dc21b56402a65bc05d  vendor/paddle/models/PP-OCRv6_tiny_det_onnx_infer.tar
1e13b22717b1edd89d4cde4fda272b6c17d5b505c97c2baea99da1a3a2d54b29  vendor/paddle/models/PP-OCRv6_tiny_rec_onnx_infer.tar
9a99acd12acc495184c9ea4d458ac9424f8180aacfbc7b8371ed64f9351e4a81  vendor/paddle/wasm/ort-wasm-simd-threaded.jsep.mjs
2e0a3d0e3f6b7c13ecfaba38c13691fd19c9ed470e72f9d7d8416ca59ab6dbcd  vendor/paddle/wasm/ort-wasm-simd-threaded.jsep.wasm
5687566b1bc1c8cf628d76c2ddb16b2a3b81a7997273d4666564880495088e57  vendor/paddle/wasm/ort-wasm-simd-threaded.mjs
be0e129949062ad50290ef94683fac8be5bb6156f709e030b7a5f1661a2f6c17  vendor/paddle/wasm/ort-wasm-simd-threaded.wasm
000c27d9cd0def655f77b36c72a389c0ab13793aa31cb4d7aab56d09c0afbc7e  vendor/tesseract.min.js
cdf963ced7d25a0f98901a547647b4d6e2dbe0197fd78c87a059a87b0e542fe2  vendor/tesseract.min.js.LICENSE.txt
576b7df7e3393e137e51849357c9adb53fe7ac1bb69bfa06cf3d61520f182c6d  vendor/worker.min.js
45f54171aeaa1d10c0c1a66f374b7bba1f02472b1487fbe892eec04f840002ac  vendor/worker.min.js.LICENSE.txt
2f07c72751aed99790b8a4869cf2311df85a860b22ded05fa22803587a48922c  vendor/paddle/wasm/LICENSE-ONNXRuntime.txt
0e07b95f3a8d6230037707c5c4a2b554d12c4cb67369669ac255635528ffcee2  vendor/paddle/wasm/ThirdPartyNotices-ONNXRuntime.txt
EOF
( cd site/v1 && sha256sum -c ../../.dl/EXPECTED )
test "$(gzip -dc "$V/lang/eng.traineddata.gz" | sha256sum | cut -d' ' -f1)" = "7d4322bd2a7749724879683fc3912cb542f19906c83bcc1a52132556427170b2"
find site -type f | wc -l; du -sh site; rm -rf .dl
echo ASSEMBLE_OK