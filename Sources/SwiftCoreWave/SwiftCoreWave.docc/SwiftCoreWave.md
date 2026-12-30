# ``SwiftCoreWave``

Read audio samples and turn them into waveforms.

## Overview

``WAVCodec`` and ``WaveformDecimator`` are plain Swift. ``WaveAudioSession``
decodes the formats AVFoundation supports, so it exists on Apple platforms only.

## Topics

### Files

- ``WaveAudioSession``
- ``WaveAudioSessionDelegate``
- ``WaveAudioSessionError``
- ``AudioProcessingConfig``

### Formats

- ``WAVCodec``
- ``WAVHeader``
- ``WAVCodecError``
- ``AudioFormat``
- ``AudioHeaderValidator``
- ``AudioHeaderValidationError``

### Waveforms

- ``WaveformDecimator``
- ``WaveformEnvelopeBucket``
- ``WaveformBucketMode``
- ``WaveformStreamAccumulator``
- ``AudioMeterSnapshot``
- ``WaveformView``

### Pitch and rate

- ``PCM16Resampler``
- ``PitchScale``
