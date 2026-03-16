from pdf_editor.orchestrator import PdfOrchestrator


def test_get_visual_context_uses_mock():
    orchestrator = PdfOrchestrator()
    result = orchestrator.get_visual_context(1, "/tmp/page_1.png")
    assert result == "Mocked visual description"

