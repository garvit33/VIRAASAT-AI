from sarvamai import SarvamAI
from app.config import settings
from pathlib import Path


class STTService:

    def __init__(self):
        self.client = SarvamAI(
            api_subscription_key=settings.Sarvam_API_KEY
        )

    def speechToText(self, audioPath: str) -> str:

        # Open audio file in binary mode
        with open(audioPath, "rb") as audiofile:

            # Send audio to Sarvam STT
            response = self.client.speech_to_text.transcribe(
                file=audiofile,
                model=settings.Sarvam_STT_MODEL,
                mode="transcribe"
            )

        return response.transcript


stt_service = STTService()

audio_file = Path(__file__).parent
audio = audio_file / "harvard.wav"

print("Audio exists:", audio.exists())

print(
    stt_service.speechToText(str(audio))
)