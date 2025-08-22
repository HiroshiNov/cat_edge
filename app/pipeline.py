import time, cv2, json, os
from contracts_python.client import InferClient  # 自パッケージ名に合わせて
from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    REMOTE_INFER_URL:str; API_KEY:str; FPS:int=30; UPLOAD_FPS:int=2
    CLIP_SECONDS_BEFORE:int=6; CLIP_SECONDS_AFTER:int=12; DEVICE_ID:str="pi"
settings=Settings()

client = InferClient(settings.REMOTE_INFER_URL, settings.API_KEY)
buf=[]; max_buf = (settings.FPS)*(settings.CLIP_SECONDS_BEFORE+settings.CLIP_SECONDS_AFTER)

def push(frame):
    buf.append(frame); 
    if len(buf)>max_buf: buf.pop(0)

def encode_frames(frames, step):
    out=[]
    for f in frames[::step]:
        ok, jpg=cv2.imencode(".jpg", f, [int(cv2.IMWRITE_JPEG_QUALITY),80])
        if ok: out.append(jpg.tobytes())
    return out

def maybe_infer():
    if int(time.time())%7: return None
    step=max(1, settings.FPS//settings.UPLOAD_FPS)
    frames=encode_frames(buf, step)
    meta={"ts":int(time.time()),"device_id":settings.DEVICE_ID}
    try: return client.infer_frames(frames, meta)
    except Exception: return None
