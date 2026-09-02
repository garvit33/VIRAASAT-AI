from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    Sarvam_API_KEY: str
    Sarvam_STT_MODEL: str

    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8")


settings = Settings()
