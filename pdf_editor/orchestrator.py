from typing import Optional

from google import genai


class PdfOrchestrator:
    """
    Orchestrates operations related to PDFs using a generative AI model.
    """

    def __init__(self, model_name: str = "gemini-1.5-flash"):
        """
        Initializes the PdfOrchestrator with a specific model name.

        Args:
            model_name (str): The name of the generative AI model to use.
        """
        self.model_name = model_name
        self._client = genai.Client()

    def get_visual_context(self, page_num: int, image_path: str) -> Optional[str]:
        """
        Generates a brief visual description of the content on a specific page.

        Args:
            page_num (int): The page number to describe.
            image_path (str): The path to the image containing the page.

        Returns:
            Optional[str]: A brief visual description of the page's content, or None if an error occurs.
        """
        prompt = (
            "Provide a brief visual description of the content on page "
            f"{page_num} for image at path {image_path}."
        )
        try:
            response = self._client.models.generate_content(
                model=self.model_name,
                contents=prompt,
            )
            return response.text
        except Exception as e:
            print(f"Error generating visual context: {e}")
            return None
