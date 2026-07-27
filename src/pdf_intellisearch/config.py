"""Central settings, loaded from environment / .env (see .env.example)."""

from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    app_env: str = "dev"
    log_level: str = "INFO"

    # Azure Blob Storage
    azure_storage_connection_string: str | None = None
    azure_storage_container: str = "pdf-intellisearch"

    # Azure OpenAI (primary vision-LLM)
    azure_openai_api_key: str | None = None
    azure_openai_endpoint: str | None = None
    azure_openai_deployment: str = "gpt-4o"
    azure_openai_api_version: str = "2024-10-21"

    # Qwen2.5-VL (fallback vision-LLM)
    qwen_vl_endpoint: str | None = None
    qwen_vl_api_key: str | None = None

    # HuggingFace (ColQwen2.5 model download)
    huggingface_token: str | None = None

    # Qdrant
    qdrant_url: str = "http://localhost:6333"
    qdrant_api_key: str | None = None

    # Redis (semantic cache)
    redis_url: str = "redis://localhost:6379/0"

    # LangFuse
    langfuse_public_key: str | None = None
    langfuse_secret_key: str | None = None
    langfuse_host: str = "https://cloud.langfuse.com"

    # Azure Key Vault (production secret refs)
    azure_key_vault_url: str | None = None


@lru_cache
def get_settings() -> Settings:
    return Settings()
