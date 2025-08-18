# embeddings.py
from langchain_community.embeddings import HuggingFaceEmbeddings
from langchain_community.vectorstores import FAISS
from langchain.schema import Document
from bs4 import BeautifulSoup, FeatureNotFound
import unicodedata
import os
import shutil
import html

VECTOR_STORE_PATH = "vector_store"

def strip_html_tags(text: str) -> str:
    if not text:
        return ""
    # decode HTML entities, dùng lxml nếu có
    text = html.unescape(text)
    try:
        soup = BeautifulSoup(text, "lxml")
    except FeatureNotFound:
        soup = BeautifulSoup(text, "html.parser")
    clean_text = soup.get_text(separator="\n", strip=True)
    return unicodedata.normalize("NFC", clean_text)

def create_vector_store(texts, sources):
    if os.path.exists(VECTOR_STORE_PATH):
        shutil.rmtree(VECTOR_STORE_PATH)

    embeddings = HuggingFaceEmbeddings(
        model_name="sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2"
    )
    docs = []
    for text, source in zip(texts, sources):
        clean_text = strip_html_tags(text)
        docs.append(Document(page_content=clean_text, metadata={"source": source}))

    vector_store = FAISS.from_documents(docs, embeddings)
    vector_store.save_local(VECTOR_STORE_PATH)

def load_vector_store():
    embeddings = HuggingFaceEmbeddings(
        model_name="sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2"
    )
    if os.path.exists(VECTOR_STORE_PATH):
        return FAISS.load_local(
            VECTOR_STORE_PATH,
            embeddings,
            allow_dangerous_deserialization=True
        )
    return None
# tạo vector tìm 5 đoạn gần vector nhẩt 