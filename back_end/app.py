# app.py
from flask import Flask, request, jsonify, make_response
from flask_cors import CORS
from pymongo import MongoClient
from pymongo.errors import PyMongoError
from werkzeug.security import check_password_hash, generate_password_hash
import re
from functools import wraps

from crawler import get_text_from_url
from embeddings import create_vector_store, load_vector_store, strip_html_tags
from llm import generate_answer, MAX_TOKENS, tokenizer

app = Flask(__name__)
CORS(app, resources={r"/*": {"origins": "*"}})
app.config['JSON_AS_ASCII'] = False

def json_utf8(data, status=200):
    resp = make_response(jsonify(data), status)
    resp.headers["Content-Type"] = "application/json; charset=utf-8"
    return resp

# MongoDB
try:
    client = MongoClient("mongodb+srv://lp177529:12345678chin@agriducloi.lg253n8.mongodb.net/?retryWrites=true&w=majority")
    db = client["testdb"]
    collection = db["lp177529"]
    print("✅ Kết nối MongoDB thành công!")
except PyMongoError as e:
    print(f"❌ Lỗi kết nối MongoDB: {e}")
    raise

SOURCE_URLS = [
    "https://agridrone.vn/cac-loai-benh-tren-cay-ca-phe/",
    "https://accdaklak.vn/",
]

db_vector = None

def load_sources_on_start():
    global db_vector
    try:
        texts = []
        for url in SOURCE_URLS:
            text = get_text_from_url(url)
            if text:
                texts.append(strip_html_tags(text))
        if texts:
            create_vector_store(texts, SOURCE_URLS)
            db_vector = load_vector_store()
            print(f"✅ Đã tải {len(SOURCE_URLS)} nguồn dữ liệu thành công!")
        else:
            print("⚠ Không lấy được dữ liệu mặc định (texts empty)")
            db_vector = None
    except Exception as e:
        print(f"❌ Lỗi khi load sources: {e}")
        db_vector = None

load_sources_on_start()

# Kiểm tra username hợp lệ: >=2 ký tự và có ít nhất 1 dấu cách
def is_user(username):
    if not username:
        return False
    username = username.strip()
    if len(username) < 2:
        return False
    if " " not in username:
        return False
    return True

# Kiểm tra email
def is_valid_email(email):
    pattern = r"^[\w\.-]+@[\w\.-]+\.\w+$"
    return bool(re.match(pattern, email))

# Kiểm tra mật khẩu mạnh
def is_strong_password(password):
    if len(password) < 8:
        return False
    if not re.search(r"[A-Z]", password):
        return False
    if not re.search(r"[a-z]", password):
        return False
    if not re.search(r"\d", password):
        return False
    if not re.search(r"[!@#$%^&*(),.?\":{}|<>]", password):
        return False
    return True

# decorator login_required
def login_required(f):
    @wraps(f)
    def decorated(*args, **kwargs):
        user_id = request.json.get("user_id") if request.is_json else None
        if not user_id:
            return json_utf8({"error": "Chưa đăng nhập"}, 401)
        return f(*args, **kwargs)
    return decorated

# ROUTES
@app.route("/", methods=["GET"])
def home():
    return json_utf8({"status": "Server is running"})

@app.route("/register", methods=["POST"])
def register():
    data = request.get_json(silent=True) or {}
    username = data.get("username")
    password = data.get("password")
    email = data.get("email")

    # Kiểm tra dữ liệu bắt buộc
    if not username or not password or not email:
        return json_utf8({"error": "Thiếu username, email hoặc password"}, 400)

    # Kiểm tra username hợp lệ
    if not is_user(username):
        return json_utf8({"error": "Username phải có ít nhất 2 ký tự và 1 dấu cách"}, 400)

    # Kiểm tra email hợp lệ
    if not is_valid_email(email):
        return json_utf8({"error": "Email không hợp lệ"}, 400)

    # Kiểm tra mật khẩu mạnh
    if not is_strong_password(password):
        return json_utf8({"error": "Mật khẩu yếu. Phải ít nhất 8 ký tự, gồm chữ hoa, chữ thường, số và ký tự đặc biệt."}, 400)

    # Kiểm tra trùng username
    if collection.find_one({"username": username}):
        return json_utf8({"error": "Username đã tồn tại"}, 400)

    # Hash mật khẩu và lưu
    hashed = generate_password_hash(password)
    user_id = collection.insert_one({"username": username, "email": email, "password": hashed}).inserted_id

    return json_utf8({"message": "Đăng ký thành công", "user_id": str(user_id)}, 201)

@app.route("/login", methods=["POST"])
def login():
    data = request.get_json(silent=True) or {}
    username = data.get("username")
    password = data.get("password")

    if not username or not password:
        return json_utf8({"error": "Thiếu username hoặc password"}, 400)

    user = collection.find_one({"username": username})
    if not user:
        return json_utf8({"error": "Tài khoản không tồn tại"}, 404)

    if check_password_hash(user["password"], password):
        return json_utf8({"message": "Đăng nhập thành công", "user_id": str(user["_id"])})

    return json_utf8({"error": "Sai mật khẩu"}, 401)

@app.route("/update-sources", methods=["POST"])
@login_required
def update_sources():
    global db_vector
    payload = request.get_json(silent=True) or {}
    urls = payload.get("urls", [])
    if not urls or not isinstance(urls, list):
        return json_utf8({"error": "Danh sách URL trống hoặc không hợp lệ"}, 400)
    texts = []
    for url in urls:
        text = get_text_from_url(url)
        if text:
            texts.append(strip_html_tags(text))
    if not texts:
        return json_utf8({"error": "Không crawl được dữ liệu từ các URL"}, 400)
    create_vector_store(texts, urls)
    db_vector = load_vector_store()
    return json_utf8({"message": "Cập nhật nguồn thành công", "total_urls": len(urls)})

@app.route("/ask", methods=["POST"])
@login_required
def ask():
    payload = request.get_json(silent=True) or {}
    question = payload.get("question")
    if not question:
        return json_utf8({"error": "Câu hỏi trống"}, 400)
    if not db_vector:
        return json_utf8({"error": "Chưa có dữ liệu"}, 400)
    results = db_vector.similarity_search(question, k=5)
    context = "\n".join([strip_html_tags(r.page_content) for r in results])
    try:
        tokens = tokenizer.encode(context, truncation=True, max_length=MAX_TOKENS)
        context_truncated = tokenizer.decode(tokens, skip_special_tokens=True)
    except Exception:
        context_truncated = context[:20000]
    answer = generate_answer(context_truncated, question)
    return json_utf8({
        "answer": answer,
        "sources": list({(r.metadata or {}).get("source", "") for r in results})
    })

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
