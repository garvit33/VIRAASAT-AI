from fastapi import FastAPI

from routes.speechToText import router as stt_router

app = FastAPI(title="Viraasat-AI Service", version="1.0.0")


app.include_router(stt_router)


@app.get("/health")
def health_check():

    return {"status": "healthy"}
