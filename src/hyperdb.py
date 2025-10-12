import json, os, threading

class HyperDB:
    def __init__(self, path="data/memory.json"):
        self.path = path
        os.makedirs(os.path.dirname(self.path), exist_ok=True)
        self._lock = threading.RLock()
        try:
            with open(self.path, "r", encoding="utf-8") as f:
                self._data = json.load(f)
        except Exception:
            self._data = {}

    def _save(self):
        tmp = self.path + ".tmp"
        with open(tmp, "w", encoding="utf-8") as f:
            json.dump(self._data, f, ensure_ascii=False, indent=2)
        os.replace(tmp, self.path)

    def get(self, key, default=None):
        with self._lock:
            return self._data.get(key, default)

    def set(self, key, value):
        with self._lock:
            self._data[key] = value
            self._save()
            return value

    def delete(self, key):
        with self._lock:
            existed = key in self._data
            if existed:
                del self._data[key]
                self._save()
            return existed

    def all(self):
        with self._lock:
            return dict(self._data)

    def append(self, key, value):
        with self._lock:
            lst = self._data.get(key)
            if not isinstance(lst, list):
                lst = []
            lst.append(value)
            self._data[key] = lst
            self._save()
            return lst
