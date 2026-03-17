import types
from unittest.mock import MagicMock, patch

import pytest


@pytest.fixture(autouse=True)
def mock_gemini_generate_content():
    mock_response = types.SimpleNamespace(text="Mocked visual description")
    mock_client = MagicMock()
    mock_client.models.generate_content.return_value = mock_response
    with patch("pdf_editor.orchestrator.genai.Client", return_value=mock_client):
        yield

