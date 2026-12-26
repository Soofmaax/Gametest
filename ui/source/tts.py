"""eSpeak NG in synchronous mode. No run-time dependency."""
import ctypes as c
import espeakng_loader
import numpy as np

tts = espeakng_loader.load_library()
rate = tts.espeak_Initialize(2, 0, espeakng_loader.get_data_path().encode(), 0)
assert rate == 22050
assert tts.espeak_SetVoiceByName(b'fr') == 0


def synth(text, pitch=37, pace=163):
    tts.espeak_SetParameter(1, pace, 0)
    tts.espeak_SetParameter(3, pitch, 0)
    blocks = []

    @c.CFUNCTYPE(c.c_int, c.c_void_p, c.c_int, c.c_void_p)
    def feed(buffer, length, _):
        if length > 0:
            blocks.append(c.string_at(buffer, length*2))
        return 0

    tts.espeak_SetSynthCallback(feed)
    s = text.encode('utf8')
    assert tts.espeak_Synth(s, len(s)+1, 0, 1, 0, 1, None, None) == 0
    return np.frombuffer(b''.join(blocks), '<i2') / 32768
