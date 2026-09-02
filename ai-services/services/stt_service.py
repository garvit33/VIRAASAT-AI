# importing official SDK of the Sarvam -> indus.sarvam.ai
from sarvamai import SarvamAI

from dotenv import load_dotenv
import os
from app.config import settings


class STTService:

    def __init__(self):
        self.client = SarvamAI(api_subscription_key=settings.Sarvam_API_KEY)

    def speechToText(self, audioPath: str) -> str:
        # function that can convert speech audio to text using -> indian STT LLM by sarvam

        with open(audioPath, "rb") as audiofile:
            # sarvam official SDK for the Speech to Text models
            response = self.client.speech_to_text.transcribe(
                file=audioPath, model=settings.Sarvam_STT_MODEL, mode="transcribe"
            )

        # response from a audio file to text -> STT
        return response.transcript()


stt_service = STTService()
