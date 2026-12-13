"""Generate original procedural audio placeholders for ASHEN VEIL.

No external dependencies. Outputs mono 16-bit WAV files at 22.05 kHz.
Run from the project root:
    python tools/generate_audio.py
"""

from __future__ import annotations

import math
import os
import random
import struct
import wave

SAMPLE_RATE = 22050
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SFX_DIR = os.path.join(ROOT, "assets", "audio", "sfx")
AMB_DIR = os.path.join(ROOT, "assets", "audio", "ambience")
MUS_DIR = os.path.join(ROOT, "assets", "audio", "music")


def write_wav(path: str, samples: list[float]) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with wave.open(path, "w") as handle:
        handle.setnchannels(1)
        handle.setsampwidth(2)
        handle.setframerate(SAMPLE_RATE)
        frames = bytearray()
        for sample in samples:
            value = max(-1.0, min(1.0, sample))
            frames += struct.pack("<h", int(value * 32767))
        handle.writeframes(bytes(frames))


def seconds(duration: float) -> int:
    return int(duration * SAMPLE_RATE)


def lowpass(samples: list[float], alpha: float) -> list[float]:
    out: list[float] = []
    previous = 0.0
    for sample in samples:
        previous += alpha * (sample - previous)
        out.append(previous)
    return out


def highpass(samples: list[float], alpha: float) -> list[float]:
    low = lowpass(samples, alpha)
    return [samples[i] - low[i] for i in range(len(samples))]


def noise(duration: float, seed: int = 1) -> list[float]:
    rng = random.Random(seed)
    return [rng.uniform(-1.0, 1.0) for _ in range(seconds(duration))]


def env_exp(length: int, decay: float, attack: float = 0.005) -> list[float]:
    attack_samples = max(1, int(attack * SAMPLE_RATE))
    out: list[float] = []
    for i in range(length):
        t = i / SAMPLE_RATE
        attack_gain = min(1.0, i / attack_samples)
        out.append(attack_gain * math.exp(-t / decay))
    return out


def sine(freq: float, length: int, amp: float = 1.0) -> list[float]:
    return [amp * math.sin(2.0 * math.pi * freq * i / SAMPLE_RATE) for i in range(length)]


def sweep(freq_start: float, freq_end: float, length: int, amp: float = 1.0) -> list[float]:
    out: list[float] = []
    phase = 0.0
    for i in range(length):
        t = i / max(1, length - 1)
        freq = freq_start + (freq_end - freq_start) * t
        phase += 2.0 * math.pi * freq / SAMPLE_RATE
        out.append(amp * math.sin(phase))
    return out


def bell(freq: float, duration: float, amp: float = 1.0) -> list[float]:
    length = seconds(duration)
    partials = [(1.0, 1.0), (2.01, 0.5), (2.71, 0.3), (4.07, 0.2), (5.43, 0.12)]
    out = [0.0] * length
    for ratio, gain in partials:
        tone = sine(freq * ratio, length, gain)
        decay = env_exp(length, duration * 0.35, 0.002)
        for i in range(length):
            out[i] += tone[i] * decay[i]
    return [s * amp for s in out]


def mix(*tracks: list[float]) -> list[float]:
    length = max(len(track) for track in tracks)
    out = [0.0] * length
    for track in tracks:
        for i, sample in enumerate(track):
            out[i] += sample
    return out


def pad(length: int, freqs: list[float], amp: float, lfo: float = 0.1) -> list[float]:
    out = [0.0] * length
    for freq in freqs:
        for i in range(length):
            t = i / SAMPLE_RATE
            modulation = 0.75 + 0.25 * math.sin(2.0 * math.pi * lfo * t + freq * 0.1)
            out[i] += amp * modulation * math.sin(2.0 * math.pi * freq * t)
    return out


def loop_crossfade(raw: list[float], loop_seconds: float, fade_seconds: float = 1.0) -> list[float]:
    loop_len = seconds(loop_seconds)
    fade_len = seconds(fade_seconds)
    out = raw[:loop_len]
    for i in range(fade_len):
        blend = i / fade_len
        out[i] = raw[i] * blend + raw[loop_len + i] * (1.0 - blend)
    return out


def normalize(samples: list[float], peak: float = 0.85) -> list[float]:
    maximum = max(1e-6, max(abs(sample) for sample in samples))
    scale = peak / maximum
    return [sample * scale for sample in samples]


def generate_sfx() -> None:
    # Weapon swings.
    n = seconds(0.14)
    raw = lowpass(noise(0.14, 11), 0.22)
    write_wav(os.path.join(SFX_DIR, "sfx_swing_light.wav"), normalize([raw[i] * env_exp(n, 0.05)[i] for i in range(n)], 0.55))

    n = seconds(0.26)
    raw = lowpass(noise(0.26, 12), 0.12)
    write_wav(os.path.join(SFX_DIR, "sfx_swing_heavy.wav"), normalize([raw[i] * env_exp(n, 0.09)[i] for i in range(n)], 0.7))

    # Impacts.
    n = seconds(0.18)
    body = sweep(120, 55, n, 0.8)
    grit = lowpass(noise(0.18, 21), 0.3)
    write_wav(os.path.join(SFX_DIR, "sfx_hit_flesh.wav"), normalize(mix([body[i] * env_exp(n, 0.045)[i] for i in range(n)], [grit[i] * env_exp(n, 0.03)[i] * 0.5 for i in range(n)]), 0.8))

    metal = bell(880, 0.22, 0.5)
    grit = lowpass(noise(0.22, 31), 0.4)
    write_wav(os.path.join(SFX_DIR, "sfx_hit_metal.wav"), normalize(mix(metal, [grit[i] * env_exp(len(grit), 0.04)[i] * 0.35 for i in range(len(grit))]), 0.75))

    # Defensive feedback.
    write_wav(os.path.join(SFX_DIR, "sfx_parry.wav"), normalize(bell(1240, 0.42, 0.8), 0.8))
    block = mix(bell(280, 0.18, 0.4), [s * 0.25 for s in lowpass(noise(0.18, 41), 0.5)])
    write_wav(os.path.join(SFX_DIR, "sfx_block.wav"), normalize(block, 0.7))

    # Movement.
    n = seconds(0.2)
    cloth = highpass(lowpass(noise(0.2, 51), 0.25), 0.02)
    write_wav(os.path.join(SFX_DIR, "sfx_dodge.wav"), normalize([cloth[i] * env_exp(n, 0.06)[i] for i in range(n)], 0.5))

    n = seconds(0.07)
    step = lowpass(noise(0.07, 61), 0.18)
    write_wav(os.path.join(SFX_DIR, "sfx_footstep.wav"), normalize([step[i] * env_exp(n, 0.02)[i] for i in range(n)], 0.4))

    n = seconds(0.16)
    jump = sweep(230, 420, n, 0.4)
    write_wav(os.path.join(SFX_DIR, "sfx_jump.wav"), normalize([jump[i] * env_exp(n, 0.05)[i] for i in range(n)], 0.45))

    n = seconds(0.14)
    land = sweep(110, 50, n, 0.7)
    write_wav(os.path.join(SFX_DIR, "sfx_land.wav"), normalize([land[i] * env_exp(n, 0.04)[i] for i in range(n)], 0.6))

    # World feedback.
    checkpoint = mix(bell(440, 1.4, 0.7), pad(seconds(1.4), [110.0, 165.0], 0.12, 0.2))
    write_wav(os.path.join(SFX_DIR, "sfx_checkpoint.wav"), normalize(checkpoint, 0.75))

    pickup = mix(bell(660, 0.3, 0.4), bell(990, 0.35, 0.3))
    write_wav(os.path.join(SFX_DIR, "sfx_pickup.wav"), normalize(pickup, 0.65))

    n = seconds(1.8)
    death = mix(bell(110, 1.8, 0.8), [s * 0.3 for s in lowpass(noise(1.8, 71), 0.05)])
    write_wav(os.path.join(SFX_DIR, "sfx_death.wav"), normalize(death, 0.8))

    n = seconds(0.22)
    wave_sound = mix(sweep(720, 280, n, 0.4), [s * 0.2 for s in lowpass(noise(0.22, 81), 0.3)])
    write_wav(os.path.join(SFX_DIR, "sfx_projectile.wav"), normalize(wave_sound, 0.55))

    n = seconds(0.05)
    click = [math.sin(2.0 * math.pi * 1800 * i / SAMPLE_RATE) * env_exp(n, 0.008)[i] for i in range(n)]
    write_wav(os.path.join(SFX_DIR, "sfx_ui_click.wav"), normalize(click, 0.35))


def ambient_track(seed: int, drone_freqs: list[float], noise_alpha: float, noise_amp: float, lfo: float) -> list[float]:
    duration = 13.0
    length = seconds(duration)
    raw_noise = lowpass(noise(duration, seed), noise_alpha)
    wind = [0.0] * length
    for i in range(length):
        t = i / SAMPLE_RATE
        wind[i] = raw_noise[i] * noise_amp * (0.6 + 0.4 * math.sin(2.0 * math.pi * lfo * t))
    drone = pad(length, drone_freqs, 0.12, lfo * 0.5)
    return normalize(loop_crossfade(mix(wind, drone), 12.0, 1.0), 0.55)


def generate_ambience() -> None:
    tracks = {
        "amb_hub.wav": ambient_track(101, [82.4, 123.5, 164.8], 0.03, 0.12, 0.07),
        "amb_marchitas.wav": ambient_track(102, [73.4, 110.0], 0.02, 0.22, 0.05),
        "amb_catedral.wav": ambient_track(103, [130.8, 196.0, 261.6], 0.04, 0.10, 0.04),
        "amb_catacumbas.wav": ambient_track(104, [55.0, 82.4], 0.015, 0.18, 0.03),
        "amb_bosque.wav": ambient_track(105, [98.0, 146.8], 0.025, 0.26, 0.09),
        "amb_fortaleza.wav": ambient_track(106, [65.4, 98.0], 0.05, 0.24, 0.06),
        "amb_reino.wav": ambient_track(107, [87.3, 130.8], 0.01, 0.16, 0.035),
        "amb_santuario.wav": ambient_track(108, [164.8, 246.9, 329.6], 0.06, 0.08, 0.025),
    }
    for name, samples in tracks.items():
        write_wav(os.path.join(AMB_DIR, name), samples)


def generate_music() -> None:
    duration = 17.0
    length = seconds(duration)
    track = [0.0] * length
    bpm = 84.0
    beat = 60.0 / bpm
    rng = random.Random(201)

    # Low drone.
    drone = pad(length, [55.0, 82.4, 110.0], 0.09, 0.05)
    for i in range(length):
        track[i] += drone[i]

    # Slow percussion and a minor motif.
    motif = [220.0, 261.6, 293.7, 220.0, 196.0, 246.9, 293.7, 329.6]
    step = 0
    t = 0.0
    while t < duration - 0.5:
        index = seconds(t)
        if step % 4 == 0:
            kick_len = seconds(0.25)
            kick = sweep(90, 42, kick_len, 0.5)
            kenv = env_exp(kick_len, 0.07)
            for i in range(kick_len):
                if index + i < length:
                    track[index + i] += kick[i] * kenv[i]
        if step % 4 == 2:
            snare_len = seconds(0.16)
            snare = lowpass(noise(0.16, rng.randint(1, 9999)), 0.35)
            senv = env_exp(snare_len, 0.05)
            for i in range(snare_len):
                if index + i < length:
                    track[index + i] += snare[i] * senv[i] * 0.35
        if step % 8 == 0:
            note = motif[(step // 8) % len(motif)]
            tone_len = seconds(1.2)
            tone = bell(note, 1.2, 0.22)
            for i in range(min(tone_len, length - index)):
                track[index + i] += tone[i]
        t += beat / 2.0
        step += 1

    looped = normalize(loop_crossfade(track, 16.0, 1.0), 0.65)
    write_wav(os.path.join(MUS_DIR, "mus_boss.wav"), looped)


def main() -> None:
    generate_sfx()
    generate_ambience()
    generate_music()
    print("Procedural audio generated.")


if __name__ == "__main__":
    main()
