// Lightweight client for the fixed official PaddleOCR.js 0.4.2 worker.
// Keeping OpenCV's Emscripten runtime in the worker avoids unsafe-eval in
// the document CSP and avoids loading two copies of the 10 MB runtime.
export async function createPaddle(name) {
 if(!['PP-OCRv6_small','PP-OCRv6_tiny','PP-OCRv5_mobile'].includes(name))throw Error('Unknown OCR model');
 const base=new URL('.',import.meta.url);
 const worker=new Worker(new URL('assets/worker-entry-C9UNuyOJ.js',base),{type:'module'});
 let next=1,disposed=false;const jobs=new Map();
 const failAll=e=>{for(const j of jobs.values()){clearTimeout(j.timer);j.reject(e)}jobs.clear()};
 worker.onerror=e=>failAll(new Error(e.message||'OCR worker 無法執行'));
 worker.onmessage=e=>{const m=e.data;if(m?.kind!=='worker-transport-response')return;let j=jobs.get(m.requestId);if(!j)return;jobs.delete(m.requestId);clearTimeout(j.timer);if(m.status==='success')j.resolve(m.payload);else j.reject(new Error(m.error?.message||'OCR worker 失敗'))};
 const request=(type,payload,transfer=[],limit=240000)=>new Promise((resolve,reject)=>{
  if(disposed){reject(Error('辨識已取消'));return}const id=next++;
  const timer=setTimeout(()=>{jobs.delete(id);reject(Error('模型處理逾時'));worker.terminate();disposed=true;failAll(Error('模型處理逾時'))},limit);
  jobs.set(id,{resolve,reject,timer});try{worker.postMessage({kind:'worker-transport-request',type,payload,requestId:id},transfer)}catch(e){clearTimeout(timer);jobs.delete(id);reject(e)}
 });
 const dispose=async()=>{if(disposed)return;disposed=true;worker.terminate();failAll(Error('辨識已取消'))};
 const options={pipelineConfig:{modelSelection:{textDetectionModelName:name+'_det',textRecognitionModelName:name+'_rec'},
  assets:{det:{url:new URL('models/'+name+'_det_onnx_infer.tar',base).href},rec:{url:new URL('models/'+name+'_rec_onnx_infer.tar',base).href}},
  runtimeDefaults:{text_det_limit_side_len:64,text_det_limit_type:'min',text_det_max_side_limit:4000,text_det_thresh:.3,text_det_box_thresh:.6,text_det_unclip_ratio:1.5,text_rec_score_thresh:0},
  warnings:[],pipelineBatchSize:1,textDetectionBatchSize:1,textRecognitionBatchSize:4},
  ortOptions:{backend:'wasm',wasmPaths:new URL('wasm/',base).href,numThreads:1,simd:true,disableWasmProxy:true}};
 try{
  let initial=await request('init',{options},[],180000);
  return {getInitializationSummary:()=>initial.summary,
   predict:async (canvas,params)=>{if(!globalThis.createImageBitmap)throw Error('本機瀏覽器未支援圖片 Worker，請切換舊模型');let bitmap=await createImageBitmap(canvas);return request('predict',{sources:[{kind:'imageBitmap',imageBitmap:bitmap}],params},[bitmap],300000)},
   dispose};
 }catch(e){await dispose();throw e}
}
