import types
from unittest.mock import patch

import pytest


@pytest.fixture(autouse=True)
def mock_gemini_generate_content():
    with patch(
        "google.generativeai.GenerativeModel.generate_content"
    ) as mock_generate_content:
        mock_response = types.SimpleNamespace(text="Mocked visual description")
        mock_generate_content.return_value = mock_response
        yield

