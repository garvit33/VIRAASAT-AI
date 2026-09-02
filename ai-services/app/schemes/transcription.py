from pydantic import BaseModel, Field


class Transcription_input(BaseModel):
    # validation for the STT input and output
    audio_url: str

class Transcription_output(BaseModel):
    transcription: str
