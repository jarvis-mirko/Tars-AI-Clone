from __future__ import annotations
from dataclasses import dataclass
from typing import List, Tuple, Optional, Iterable, Union
from faster_whisper import WhisperModel

@dataclass
class Segment:
    start: float
    end: float
    text: str

class STTModel:
    def __init__(self, model_name: str = "small", device: str = "cpu", compute_type: str = "int8"):
        self.model = WhisperModel(model_name, device=device, compute_type=compute_type)

    def transcribe(self, source: Union[str, Iterable[float]], language: Optional[str] = None, **kwargs) -> Tuple[str, List[Segment]]:
        seg_iter, info = self.model.transcribe(source, language=language, vad_filter=True, **kwargs)
        segs: List[Segment] = []
        texts = []
        for s in seg_iter:
            segs.append(Segment(start=float(s.start), end=float(s.end), text=s.text))
            texts.append(s.text)
        return "".join(texts).strip(), segs

def get_stt_model(model_name: Optional[str] = None, device: str = "cpu", compute_type: Optional[str] = None) -> STTModel:
    if model_name is None:
        model_name = "small"      # Alternativen: "base", "small.en", "medium"
    if compute_type is None:
        compute_type = "int8"     # schnell & gut auf CPU/aarch64
    return STTModel(model_name=model_name, device=device, compute_type=compute_type)
