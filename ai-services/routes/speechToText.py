import os
import tempfile

from fastapi import APIRouter, HTTPException
from app.schemes.transcription import Transcription_input, Transcription_output

from services.stt_service import stt_service

router = APIRouter(prefix="/api/v1/stt", tags=["Speech To Text"])


@router.post("/transcribe", response_model=Transcription_output)
async def transcribe_audio(data: Transcription_input):

    temp_path: None

    try:
        # load and input for ai service -> audio form the supabase bucket

        # code the send the input audio to the servam service

        transcribe = stt_service.speechToText(temp_path)

        return Transcription_output(Transcription_output=transcribe)

    except HTTPException:
        raise

    except Exception as e:

        raise HTTPException(status_code=500, detail=f"Transcription failed: {str(e)}")

    finally:

        # delate the temp file path

        if temp_path and os.path.exists(temp_path):

            os.remove(temp_path)
