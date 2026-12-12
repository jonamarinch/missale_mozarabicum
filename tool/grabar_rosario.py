"""Graba el rosario con una voz neuronal libre (Kokoro, licencia Apache 2.0) en este ordenador: no se envía nada fuera.

Dirige (C) una voz de hombre y responde (P) una de mujer. Deja en assets/rosario/ un MP3 por trozo y el
índice. Solo graba lo que falta; con --todo, lo graba todo otra vez.

Uso, desde la carpeta de la app, en un entorno con `pip install kokoro-onnx av numpy`:
  python tool/grabar_rosario.py CARPETA_DEL_MODELO [--todo]
La carpeta del modelo lleva kokoro-v1.0.onnx y voices-v1.0.bin
(https://github.com/thewh1teagle/kokoro-onnx/releases/tag/model-files-v1.0).
"""
import hashlib
import json
import subprocess
import sys
from pathlib import Path

import av
import numpy as np
from kokoro_onnx import Kokoro

SALIDA = Path(__file__).resolve().parent.parent / "assets" / "rosario"
VOCES = {"c": "em_alex", "p": "ef_dora"}
VELOCIDAD = 0.88
# Frases que se entienden mejor algo más deprisa (comprobado transcribiendo las grabaciones)
MAS_DEPRISA = {"Por tu gloriosa resurrección y ascensión.": 0.94}
VERSION = "1"  # al cambiar de voz o de velocidad, se sube: cambian los nombres y nadie oye la copia antigua


def limpiar(s, hz):
    """Quita el silencio de los extremos, iguala el volumen y deja una respiración al final"""
    fuerte = np.flatnonzero(np.abs(s) > 0.01)
    s = s[max(0, fuerte[0] - int(0.06 * hz)):fuerte[-1] + int(0.12 * hz)]
    rms = np.sqrt(np.mean(s[np.abs(s) > 0.01] ** 2))
    s = s * (0.11 / rms)
    s = np.where(np.abs(s) > 0.8, np.sign(s) * (0.8 + 0.19 * np.tanh((np.abs(s) - 0.8) / 0.19)), s)
    n = int(0.03 * hz)
    s[:n] *= np.linspace(0, 1, n)
    s[-n:] *= np.linspace(1, 0, n)
    return np.concatenate([s, np.zeros(int(0.12 * hz))]).astype(np.float32)


def a_mp3(ruta, s, hz):
    with av.open(str(ruta), "w") as salida:
        pista = salida.add_stream("libmp3lame", rate=hz)
        pista.codec_context.layout, pista.codec_context.bit_rate = "mono", 64000
        cuadro = av.AudioFrame.from_ndarray((s * 32767).astype(np.int16)[None, :], format="s16", layout="mono")
        cuadro.sample_rate = hz
        for c in av.AudioResampler(format="s16p", layout="mono", rate=hz).resample(cuadro):
            for paquete in pista.encode(c):
                salida.mux(paquete)
        for paquete in pista.encode(None):
            salida.mux(paquete)


def main():
    modelo = Path(sys.argv[1])
    claves = json.loads(subprocess.run("dart run tool/textos_del_rosario.dart", shell=True, check=True,
                                       capture_output=True).stdout.decode("utf-8"))
    SALIDA.mkdir(parents=True, exist_ok=True)
    k = Kokoro(str(modelo / "kokoro-v1.0.onnx"), str(modelo / "voices-v1.0.bin"))
    indice = {}
    for clave in claves:
        voz, texto = clave.split("|", 1)
        velocidad = MAS_DEPRISA.get(texto, VELOCIDAD)
        # Con el punto final, la voz deja un siseo tras el «Amén»
        dicho = texto[:-1] if texto.endswith("Amén.") else texto
        nombre = hashlib.sha1(f"{VERSION}|{VOCES[voz]}|{velocidad}|{dicho}".encode()).hexdigest()[:12] + ".mp3"
        indice[clave] = nombre
        if not (SALIDA / nombre).exists() or "--todo" in sys.argv:
            s, hz = k.create(dicho, voice=VOCES[voz], speed=velocidad, lang="es")
            a_mp3(SALIDA / nombre, limpiar(s, hz), hz)
    for f in SALIDA.glob("*.mp3"):
        if f.name not in indice.values():
            f.unlink()
    (SALIDA / "indice.json").write_text(json.dumps(indice, ensure_ascii=False, indent=0), encoding="utf-8")
    print(len(indice), "grabaciones,", round(sum(f.stat().st_size for f in SALIDA.iterdir()) / 1e6, 1), "MB")


if __name__ == "__main__":
    main()
