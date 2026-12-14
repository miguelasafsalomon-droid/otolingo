import ctypes, wave, struct, espeakng_loader
lib = ctypes.CDLL(espeakng_loader.get_library_path())
AUDIO_OUTPUT_SYNCHRONOUS = 2
rate = lib.espeak_Initialize(AUDIO_OUTPUT_SYNCHRONOUS, 0, espeakng_loader.get_data_path().encode(), 0)
assert rate > 0, rate
CB = ctypes.CFUNCTYPE(ctypes.c_int, ctypes.POINTER(ctypes.c_short), ctypes.c_int, ctypes.c_void_p)
_buf = []
def _cb(wav, n, ev):
    if wav and n > 0: _buf.append(ctypes.string_at(wav, n*2))
    return 0
_cbk = CB(_cb)
lib.espeak_SetSynthCallback(_cbk)
def sintetizar(texto, ruta_wav, voz="es-419", velocidad=120, tono=50):
    _buf.clear()
    lib.espeak_SetVoiceByName(voz.encode())
    lib.espeak_SetParameter(1, velocidad, 0)  # rate
    lib.espeak_SetParameter(3, tono, 0)       # pitch
    b = texto.encode("utf-8")
    lib.espeak_Synth(b, len(b)+1, 0, 0, 0, 1, None, None)  # espeakCHARS_UTF8=1
    lib.espeak_Synchronize()
    with wave.open(ruta_wav, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate); w.writeframes(b"".join(_buf))
    return sum(len(x) for x in _buf)
if __name__ == "__main__":
    print(sintetizar("Mixtu", "/tmp/t.wav"))
