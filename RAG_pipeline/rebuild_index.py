import os
import shutil
import sys

RAG_DIR = os.path.dirname(os.path.abspath(__file__))
if RAG_DIR not in sys.path:
    sys.path.insert(0, RAG_DIR)

DOCS_PATH = os.getenv("RAG_DOCS_PATH") or os.path.join(RAG_DIR, "Regulations")
INDEX_PATH = os.getenv("RAG_INDEX_PATH") or os.path.join(RAG_DIR, "faiss_index")


def main():
    os.makedirs(DOCS_PATH, exist_ok=True)
    pdfs = [f for f in os.listdir(DOCS_PATH) if f.lower().endswith(".pdf")]
    if not pdfs:
        print(f"[WARNING] No PDF files found in {DOCS_PATH}. الكوربس محتاج ملفات لائحة.")
        return

    if os.path.isdir(INDEX_PATH):
        shutil.rmtree(INDEX_PATH)

    from Data_Indexing.pipeline_DataLoad import DataPipeline

    pipeline = DataPipeline(pdf_path=DOCS_PATH, verbose=True)
    count = getattr(pipeline, "chunk_count", 0)
    print(f"[OK] Rebuilt FAISS index at {INDEX_PATH} with {count} chunks.")


if __name__ == "__main__":
    main()
