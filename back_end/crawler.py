import requests
from bs4 import BeautifulSoup
import chardet

def get_text_from_url(url):
    response = requests.get(url, timeout=10)

    # Tự động detect encoding
    detected_encoding = chardet.detect(response.content)['encoding']
    if not detected_encoding:
        detected_encoding = 'utf-8'  # fallback

    # Giải mã nội dung về UTF-8
    text = response.content.decode(detected_encoding, errors='replace')

    # Phân tích HTML
    soup = BeautifulSoup(text, 'lxml')
    return soup.get_text(separator="\n", strip=True)
#lấy dữ liệu  từ url 