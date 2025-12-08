# app.py
from functools import wraps
import re
from flask import Flask, request, jsonify, make_response
from flask_cors import CORS
from pymongo import MongoClient
from pymongo.errors import PyMongoError
from werkzeug.security import check_password_hash, generate_password_hash
import unicodedata
import random
from crawler import get_text_from_url
from embeddings import create_vector_store, load_vector_store, strip_html_tags
from llm import generate_answer, MAX_TOKENS, tokenizer
from bson.objectid import ObjectId
from datetime import datetime, timedelta
from dateutil.relativedelta import relativedelta
import os
from werkzeug.utils import secure_filename

app = Flask(__name__)
CORS(app, resources={r"/*": {"origins": "*"}})
app.config['JSON_AS_ASCII'] = False  # giữ tiếng Việt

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

# Nguồn mặc định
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

# ================== ROUTES ==================
@app.route("/", methods=["GET"])
def home():
    return json_utf8({"status": "Server is running"})

@app.route("/hello", methods=["GET"])
def hello():
    return json_utf8({"message": "Xin chào — API trả tiếng Việt chuẩn."})

# ================== VALIDATION ==================
def is_user(username):
    if not username:
        return False
    username = username.strip()
    if len(username) < 2:
        return False
    if " " not in username:
        return False
    return True

def is_valid_email(email):
    pattern = r"^[\w\.-]+@[\w\.-]+\.\w+$"
    return bool(re.match(pattern, email))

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

def login_required(f):
    @wraps(f)
    def decorated(*args, **kwargs):
        user_id = request.json.get("user_id") if request.is_json else None
        if not user_id:
            return json_utf8({"error": "Chưa đăng nhập"}, 401)
        return f(*args, **kwargs)
    return decorated

# ================== AUTH ==================
@app.route("/register", methods=["POST"])
def register():
    data = request.get_json(silent=True) or {}
    username = data.get("username")
    password = data.get("password")
    email = data.get("email")

    if not username or not password or not email:
        return json_utf8({"error": "Thiếu username, email hoặc password"}, 400)
    if not is_user(username):
        return json_utf8({"error": "Username phải có ít nhất 2 ký tự và 1 dấu cách"}, 400)
    if not is_valid_email(email):
        return json_utf8({"error": "Email không hợp lệ"}, 400)
    if not is_strong_password(password):
        return json_utf8({"error": "Mật khẩu yếu. Phải ít nhất 8 ký tự, gồm chữ hoa, chữ thường, số và ký tự đặc biệt."}, 400)
    if collection.find_one({"username": username}):
        return json_utf8({"error": "Username đã tồn tại"}, 400)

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

@app.route("/user/<user_id>", methods=["GET"])
def get_user_info(user_id):
    try:
        user = collection.find_one({"_id": ObjectId(user_id)})
    except Exception:
        return json_utf8({"error": "user_id không hợp lệ"}, 400)

    if not user:
        return json_utf8({"error": "Không tìm thấy người dùng"}, 404)

    return json_utf8({
        "username": user.get("username"),
        "email": user.get("email")
    }, 200)


# ================== SOURCES ==================
@app.route("/update-sources", methods=["POST"])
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

# ================== COLLECTIONS ==================
users_col = db["lp177529"]
beds_col = db["beds"]
plots_col = db["plots"]
growth_height_logs = db["growth_height_logs"]
growth_leaf_logs = db["growth_leaf_logs"]
growth_health_logs = db["growth_health_logs"]
care_logs_col = db["care_logs"]
collection_col = db["collections"]
suggestions = db["suggestions"]
harvest_exports = db["harvest_exports"]

# ================== BEDS ==================
@app.route("/beds", methods=["POST"])
def create_bed():
    data = request.get_json(silent=True) or {}
    user_id = data.get("user_id")
    name = data.get("name")
    area = data.get("area")

    if not user_id or not name or not area:
        return jsonify({"error": "Thiếu user_id, name hoặc area"}), 400

    if not users_col.find_one({"_id": ObjectId(user_id)}):
        return jsonify({"error": "User không tồn tại"}), 404

    bed = {
        "user_id": ObjectId(user_id),
        "name": name,
        "area": area,
        "created_at": datetime.now().strftime("%d/%m/%Y")
    }

    inserted = beds_col.insert_one(bed)

    return jsonify({
        "message": "Thêm luống thành công",
        "bed_id": str(inserted.inserted_id),
        "name": name,
        "area": area,
        "created_at": bed["created_at"]
    }), 201

@app.route("/beds/<user_id>", methods=["GET"])
def get_beds_by_user(user_id):
    try:
        if not users_col.find_one({"_id": ObjectId(user_id)}):
            return jsonify({"error": "User không tồn tại"}), 404

        beds = list(beds_col.find({"user_id": ObjectId(user_id)}))

        for bed in beds:
            bed["_id"] = str(bed["_id"])
            bed["user_id"] = str(bed["user_id"])

        return jsonify({
            "user_id": user_id,
            "total_beds": len(beds),
            "beds": beds
        }), 200

    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ================== PLOTS ==================
@app.route("/plots", methods=["POST"])
def create_plot():
    data = request.get_json(silent=True) or {}
    bed_id = data.get("bed_id")
    name = data.get("name")
    date_planted = data.get("date_planted")
    tree_count = data.get("tree_count")
    variety = data.get("variety")
    status = data.get("status", "active")

    if not bed_id or not name or not date_planted:
        return jsonify({"error": "Thiếu bed_id, name hoặc date_planted"}), 400
    bed = beds_col.find_one({"_id": ObjectId(bed_id)})
    if not bed:
        return jsonify({"error": "Luống không tồn tại"}), 404

    try:
        planted_dt = datetime.strptime(date_planted, "%d/%m/%Y")
        expected_harvest = (planted_dt + relativedelta(months=6)).strftime("%d/%m/%Y")
    except Exception:
        return json_utf8({"error": "Sai định dạng ngày (dùng dd/mm/yyyy)"}, 400)

    plot = {
        "bed_id": ObjectId(bed_id),
        "name": name,
        "date_planted": date_planted,
        "expected_harvest": expected_harvest,
        "tree_count": tree_count,
        "variety": variety,
        "status": status
    }
    inserted = plots_col.insert_one(plot)
    return json_utf8({
        "message": "Thêm lô thành công",
        "plot_id": str(inserted.inserted_id),
        "expected_harvest": expected_harvest
    }, 201)

@app.route("/plot/<plot_id>", methods=["GET"])
def get_plot_detail(plot_id):
    try:
        plot = plots_col.find_one({"_id": ObjectId(plot_id)})
        if not plot:
            return json_utf8({"error": "Plot không tồn tại"}, 404)
        plot["_id"] = str(plot["_id"])
        plot["bed_id"] = str(plot["bed_id"])
        return json_utf8({"plot": plot}, 200)
    except Exception as e:
        return json_utf8({"error": str(e)}, 500)

@app.route("/plots/<bed_id>", methods=["GET"])
def get_plots_by_bed(bed_id):
    try:
        bed = beds_col.find_one({"_id": ObjectId(bed_id)})
        if not bed:
            return jsonify({"error": "Luống không tồn tại"}), 404
        
        plots = list(plots_col.find({"bed_id": ObjectId(bed_id)}))

        for plot in plots:
            plot["_id"] = str(plot["_id"])
            plot["bed_id"] = str(plot["bed_id"])

        return jsonify({
            "bed_id": bed_id,
            "bed_name": bed["name"],
            "plots": plots
        }), 200

    except Exception as e:
        return jsonify({"error": str(e)}), 500


@app.route("/plots/<plot_id>", methods=["DELETE"])
def delete_plot(plot_id):
    try:
        result = plots_col.delete_one({"_id": ObjectId(plot_id)})
        if result.deleted_count == 0:
            return json_utf8({"error": "Không tìm thấy lô để xóa"}, 404)
        care_logs_col.delete_many({"plot_id": ObjectId(plot_id)})
        collection_col.delete_many({"plot_id": ObjectId(plot_id)})
        return json_utf8({"message": "Xóa lô thành công"})
    except Exception as e:
        return json_utf8({"error": f"Lỗi khi xóa lô: {str(e)}"}, 500)

# ================== GROWTH LOGS ==================

@app.route("/growth/height", methods=["POST"])
def add_height_log():
    data = request.get_json(silent=True) or {}
    plot_id = data.get("plot_id")
    date = data.get("date")
    height = data.get("height")

    if not plot_id or not date or height is None:
        return json_utf8({"error": "Thiếu plot_id, date hoặc height"}, 400)

    prev = growth_height_logs.find_one({"plot_id": ObjectId(plot_id)}, sort=[("date", -1)])

    def calc_growth(cur, prev):
        if prev is None or prev == 0:
            return None
        return round(((cur - prev) / prev) * 100, 2)

    growth_rate = calc_growth(height, prev.get("height")) if prev else None

    doc = {
        "plot_id": ObjectId(plot_id),
        "date": date,
        "height": height,
        "growth_rate": growth_rate
    }
    inserted = growth_height_logs.insert_one(doc)

    return json_utf8({
        "message": "Đã thêm nhật ký chiều cao",
        "log_id": str(inserted.inserted_id),
        "growth_rate": growth_rate
    }, 201)

@app.route("/growth/height-rate/<plot_id>", methods=["GET"])
def get_height_growth_rate(plot_id):
    logs = list(growth_height_logs.find(
        {"plot_id": ObjectId(plot_id)},
        {"_id": 0, "date": 1, "growth_rate": 1, "height": 1}
    ).sort("date", 1))

    if not logs:
        return json_utf8({"message": "Chưa có dữ liệu chiều cao cho lô này"}, 404)

    return json_utf8({
        "plot_id": plot_id,
        "growth_height_rate": logs
    }, 200)

@app.route("/growth/leaf", methods=["POST"])
def add_leaf_log():
    data = request.get_json(silent=True) or {}
    plot_id = data.get("plot_id")
    date = data.get("date")
    leaf_pairs = data.get("leaf_pairs")

    if not plot_id or not date or leaf_pairs is None:
        return json_utf8({"error": "Thiếu plot_id, date hoặc leaf_pairs"}, 400)

    prev = growth_leaf_logs.find_one({"plot_id": ObjectId(plot_id)}, sort=[("date", -1)])

    def calc_growth(cur, prev):
        if prev is None or prev == 0:
            return None
        return round(((cur - prev) / prev) * 100, 2)

    growth_rate = calc_growth(leaf_pairs, prev.get("leaf_pairs")) if prev else None

    doc = {
        "plot_id": ObjectId(plot_id),
        "date": date,
        "leaf_pairs": leaf_pairs,
        "growth_rate": growth_rate
    }
    inserted = growth_leaf_logs.insert_one(doc)

    return json_utf8({
        "message": "Đã thêm nhật ký số cặp lá",
        "log_id": str(inserted.inserted_id),
        "growth_rate": growth_rate
    }, 201)

@app.route("/growth/leaf-rate/<plot_id>", methods=["GET"])
def get_leaf_growth_rate(plot_id):
    logs = list(growth_leaf_logs.find(
        {"plot_id": ObjectId(plot_id)},
        {"_id": 0, "date": 1, "growth_rate": 1, "leaf_pairs": 1}
    ).sort("date", 1))

    if not logs:
        return json_utf8({"message": "Chưa có dữ liệu lá cho lô này"}, 404)

    return json_utf8({
        "plot_id": plot_id,
        "growth_leaf_rate": logs
    }, 200)

@app.route("/growth/health", methods=["POST"])
def add_health_log():
    data = request.get_json(silent=True) or {}
    plot_id = data.get("plot_id")
    date = data.get("date")
    healthy_trees = data.get("healthy_trees")

    if not plot_id or not date or healthy_trees is None:
        return json_utf8({"error": "Thiếu plot_id, date hoặc healthy_trees"}, 400)

    prev = growth_health_logs.find_one({"plot_id": ObjectId(plot_id)}, sort=[("date", -1)])

    def calc_growth(cur, prev):
        if prev is None or prev == 0:
            return None
        return round(((cur - prev) / prev) * 100, 2)

    growth_rate = calc_growth(healthy_trees, prev.get("healthy_trees")) if prev else None

    doc = {
        "plot_id": ObjectId(plot_id),
        "date": date,
        "healthy_trees": healthy_trees,
        "growth_rate": growth_rate
    }
    inserted = growth_health_logs.insert_one(doc)

    return json_utf8({
        "message": "Đã thêm nhật ký số cây khỏe",
        "log_id": str(inserted.inserted_id),
        "growth_rate": growth_rate
    }, 201)

@app.route("/growth/health-rate/<plot_id>", methods=["GET"])
def get_health_growth_rate(plot_id):
    logs = list(growth_health_logs.find(
        {"plot_id": ObjectId(plot_id)},
        {"_id": 0, "date": 1, "growth_rate": 1, "healthy_trees": 1}
    ).sort("date", 1))

    if not logs:
        return json_utf8({"message": "Chưa có dữ liệu cây khỏe cho lô này"}, 404)

    return json_utf8({
        "plot_id": plot_id,
        "growth_health_rate": logs
    }, 200)


# ================== CARE LOGS ==================
@app.route("/care_logs", methods=["POST"])
def add_care_log():
    data = request.get_json(silent=True) or {}
    plot_id = data.get("plot_id")
    date = data.get("date")
    activity = data.get("activity")
    detail = data.get("detail")

    if not plot_id or not activity:
        return json_utf8({"error": "Thiếu plot_id hoặc activity"}, 400)
    if not plots_col.find_one({"_id": ObjectId(plot_id)}):
        return json_utf8({"error": "Plot không tồn tại"}, 404)

    log = {
        "plot_id": ObjectId(plot_id),
        "date": date,
        "activity": activity,
        "detail": detail
    }
    inserted = care_logs_col.insert_one(log)
    return json_utf8({"message": "Thêm care log thành công", "log_id": str(inserted.inserted_id)}, 201)

@app.route("/care_logs/<log_id>", methods=["DELETE"])
def delete_care_log(log_id):
    try:
        result = care_logs_col.delete_one({"_id": ObjectId(log_id)})
        if result.deleted_count == 0:
            return json_utf8({"error": "Care log không tồn tại"}, 404)
        return json_utf8({"message": "Xóa care log thành công"}, 200)
    except Exception as e:
        return json_utf8({"error": str(e)}, 500)

@app.route("/care_logs/<log_id>", methods=["PUT"])
def update_care_log(log_id):
    data = request.get_json(silent=True) or {}
    try:
        existing_log = care_logs_col.find_one({"_id": ObjectId(log_id)})
        if not existing_log:
            return json_utf8({"error": "Care log không tồn tại"}, 404)
        update_data = {}
        for field in ["plot_id", "date", "activity", "detail"]:
            if field in data and data[field] is not None:
                if field == "plot_id":
                    update_data[field] = ObjectId(data[field])
                else:
                    update_data[field] = data[field]
        if not update_data:
            return json_utf8({"message": "Không có dữ liệu để cập nhật"}, 400)
        care_logs_col.update_one({"_id": ObjectId(log_id)}, {"$set": update_data})
        return json_utf8({"message": "Cập nhật care log thành công"}, 200)
    except Exception as e:
        return json_utf8({"error": str(e)}, 500)

@app.route("/care_logs/<plot_id>", methods=["GET"])
def get_care_logs(plot_id):
    try:
        logs = care_logs_col.find({"plot_id": ObjectId(plot_id)})
        result = []
        for log in logs:
            result.append({
                "id": str(log["_id"]),
                "plot_id": str(log["plot_id"]),
                "date": log.get("date"),
                "activity": log.get("activity"),
                "detail": log.get("detail")
            })
        return json_utf8({"care_logs": result}, 200)
    except Exception as e:
        return json_utf8({"error": str(e)}, 500)

@app.route("/care_logs/<plot_id>/by_date", methods=["GET"])
def get_care_logs_by_date(plot_id):
    try:
        log_date = request.args.get("date")
        if not log_date:
            return json_utf8({"error": "Missing date"}, 400)
        logs = care_logs_col.find({"plot_id": ObjectId(plot_id), "date": log_date})
        result = []
        for log in logs:
            result.append({
                "id": str(log["_id"]),
                "plot_id": str(log["plot_id"]),
                "date": log.get("date"),
                "activity": log.get("activity"),
                "detail": log.get("detail")
            })
        return json_utf8({"care_logs": result}, 200)
    except Exception as e:
        return json_utf8({"error": str(e)}, 500)

@app.route("/care_logs/<plot_id>/search", methods=["GET"])
def search_care_logs(plot_id):
    try:
        keyword = request.args.get("keyword")
        if not keyword:
            return json_utf8({"error": "Missing keyword"}, 400)
        logs = care_logs_col.find({
            "plot_id": ObjectId(plot_id),
            "activity": {"$regex": keyword, "$options": "i"}
        })
        result = []
        for log in logs:
            result.append({
                "id": str(log["_id"]),
                "plot_id": str(log["plot_id"]),
                "date": log.get("date"),
                "activity": log.get("activity"),
                "detail": log.get("detail")
            })
        return json_utf8({"care_logs": result}, 200)
    except Exception as e:
        return json_utf8({"error": str(e)}, 500)

# ================== SUGGESTIONS ==================
@app.route("/suggestions/plot/<plot_id>", methods=["GET"])
def get_suggestions_by_plot(plot_id):
    try:
        plot_obj_id = ObjectId(plot_id)
        docs = list(suggestions.find({"plot_id": plot_obj_id}))
        result = []
        for doc in docs:
            result.append({
                "id": str(doc["_id"]),
                "rule_key": doc.get("rule_key"),
                "message": doc.get("message"),
                "action": doc.get("action"),
                "priority": doc.get("priority"),
                "created_at": doc.get("created_at").isoformat() if doc.get("created_at") else None,
                "created_at_str": doc.get("created_at_str")
            })
        return jsonify({"plot_id": plot_id, "suggestions": result}), 200
    except Exception as e:
        return jsonify({"error": str(e)}), 400

@app.route("/suggestions/plot/<plot_id>/date/<date_str>", methods=["GET"])
def get_suggestions_by_plot_and_date(plot_id, date_str):
    try:
        plot_obj_id = ObjectId(plot_id)
        query_date = datetime.strptime(date_str, "%Y-%m-%d")
        start = query_date
        end = query_date + timedelta(days=1)
        docs = list(suggestions.find({"plot_id": plot_obj_id, "created_at": {"$gte": start, "$lt": end}}))
        result = []
        for doc in docs:
            result.append({
                "id": str(doc["_id"]),
                "rule_key": doc.get("rule_key"),
                "message": doc.get("message"),
                "action": doc.get("action"),
                "priority": doc.get("priority"),
                "created_at": doc.get("created_at").isoformat() if doc.get("created_at") else None,
                "created_at_str": doc.get("created_at_str")
            })
        return jsonify({"plot_id": plot_id, "date": date_str, "suggestions": result}), 200
    except Exception as e:
        return jsonify({"error": str(e)}), 400

# ================== HARVEST EXPORTS ==================
db = client["testdb"]
harvest_exports = db["harvest_exports"]

def json_utf8(data, status=200):
    return jsonify(data), status

#Hàm đánh giá năng suất dựa trên tỷ lệ xuất và ngày chênh lệch
def evaluate_yield(yield_ratio, days_diff):

    if yield_ratio >= 0.9 and abs(days_diff) <= 7:
        return "Năng suất tốt"
    elif yield_ratio >= 0.7:
        return "Năng suất trung bình"
    else:
        return "Năng suất kém"

@app.route("/harvest_exports", methods=["POST"])
def create_export():
    data = request.get_json(silent=True) or {}

    plot_id = data.get("plot_id")
    export_date_str = data.get("export_date")
    export_quantity = int(data.get("export_quantity", 0))

    if not plot_id or not export_date_str or not export_quantity:
        return json_utf8({"error": "Thiếu dữ liệu đầu vào"}, 400)

    try:
        export_date = datetime.strptime(export_date_str, "%Y-%m-%d")
    except ValueError:
        return json_utf8({"error": "Định dạng ngày không hợp lệ, yêu cầu YYYY-MM-DD"}, 400)

    # Lấy thông tin lô
    plot = plots_col.find_one({"_id": ObjectId(plot_id)})
    if not plot:
        return json_utf8({"error": "Không tìm thấy lô"}, 404)

    tree_count = plot.get("tree_count", 0)
    if export_quantity > tree_count:
        return json_utf8({"error": "Số lượng xuất vượt quá số cây trong lô"}, 400)

    # Tính tỷ lệ %
    yield_ratio = (export_quantity / tree_count * 100) if tree_count > 0 else 0

    # Tính chênh lệch ngày so với expected_harvest
    expected_harvest = plot.get("expected_harvest")
    days_diff = None
    if expected_harvest:
        try:
            expected_date = datetime.strptime(expected_harvest, "%Y-%m-%d")
            days_diff = (export_date - expected_date).days
        except Exception:
            pass

    # Đánh giá năng suất (dùng tỷ lệ % nhưng so với số thập phân)
    evaluation = evaluate_yield(yield_ratio / 100, days_diff if days_diff is not None else 0)

    # Lưu vào harvest_exports
    doc = {
        "plot_id": ObjectId(plot_id),
        "export_date": export_date,
        "export_quantity": export_quantity,
        "yield_ratio": yield_ratio,  # Lưu dạng %
        "days_diff": days_diff,
        "evaluation": evaluation
    }

    inserted = harvest_exports.insert_one(doc)

    plots_col.update_one(
        {"_id": ObjectId(plot_id)},
        {
            "$set": {
                "status": "Đã xuất",    
                "exported_at": export_date_str 
            }
        }
    )

    # Trả về thông tin chi tiết
    return json_utf8({
        "message": "Thêm xuất thành công",
        "export_id": str(inserted.inserted_id),
        "export_date": export_date.strftime("%d/%m/%Y"),
        "export_quantity": export_quantity,
        "yield_ratio": f"{round(yield_ratio, 2)}%",
        "evaluation": evaluation
    }, 201)

# lấy thông tin xuất của 1 lô
@app.route("/harvest_exports/<plot_id>", methods=["GET"])
def get_exports_by_plot(plot_id):
    try:
        exports = list(harvest_exports.find({"plot_id": ObjectId(plot_id)}))
    except Exception:
        return json_utf8({"error": "plot_id không hợp lệ"}, 400)

    if not exports:
        return json_utf8({"message": "Không có dữ liệu xuất cho lô này"}, 404)

    result = []
    for e in exports:
        result.append({
            "export_date": e["export_date"].strftime("%d/%m/%Y") if isinstance(e["export_date"], datetime) else e["export_date"],
            "export_quantity": e.get("export_quantity", 0),
            "yield_ratio": f"{round(e.get('yield_ratio', 0), 2)}%",
            "evaluation": e.get("evaluation", "Không xác định")
        })

    return json_utf8(result, 200)




#lấy lịch sử xuất tất cả các lô của người dùng
@app.route("/user/<user_id>/exported_plots", methods=["GET"])
def get_user_exported_plots(user_id):
    try:
        # kiểm tra user tồn tại
        user = users_col.find_one({"_id": ObjectId(user_id)})
        if not user:
            return json_utf8({"error": "User không tồn tại"}, 404)

        # 1. Lấy tất cả luống thuộc user
        beds = list(beds_col.find({"user_id": ObjectId(user_id)}))
        bed_ids = [b["_id"] for b in beds]

        if not bed_ids:
            return json_utf8({"message": "User chưa có luống"}, 404)

        # 2. Lấy tất cả lô thuộc các luống này
        plots = list(plots_col.find({"bed_id": {"$in": bed_ids}}))

        if not plots:
            return json_utf8({"message": "User chưa có lô nào"}, 404)

        result = []

        # 3. Lấy bản ghi xuất mới nhất theo từng lô
        for plot in plots:
            export = harvest_exports.find_one(
                {"plot_id": plot["_id"]},
                sort=[("export_date", -1)]
            )

            if not export:
                continue  # lô chưa xuất thì bỏ qua

            result.append({
                "plot_name": plot["name"],
                "bed_id": str(plot["bed_id"]),
                "date_planted": plot.get("date_planted"),
                "export_date": export["export_date"].strftime("%d/%m/%Y"),
                "yield_ratio": export.get("yield_ratio"),
                "evaluation": export.get("evaluation")
            })

        return json_utf8(result)

    except Exception as e:
        return json_utf8({"error": str(e)}, 500)


# ================== NOTIFICATIONS (CHUẨN HÓA) ==================
import threading
import time
from datetime import datetime
import random

notifications_col = db["notifications"]

# Dữ liệu mẫu dùng để sinh
RULE_KEYS = ["soil_moisture_low", "fertilization_time", "weather_good"]
MESSAGES = [
    "Độ ẩm đất giảm xuống 35%, cần tưới nước",
    "Đã đến chu kỳ bón phân NPK (15 ngày)",
    "Thời tiết ổn định, nhiệt độ và độ ẩm lý tưởng"
]
ACTIONS = [
    "Tưới nước ngay lập tức, tăng tần suất tưới lên 2 lần/ngày",
    "Bón phân NPK 16-16-8 với liều lượng 2kg/100m²",
    "Duy trì chế độ chăm sóc hiện tại"
]
PRIORITIES = ["Cao", "Trung bình", "Thấp"]

def _make_notification_doc(idx=None):
    if idx is None:
        idx = random.randint(0, len(RULE_KEYS) - 1)
    now = datetime.utcnow()
    return {
        "rule_key": RULE_KEYS[idx],
        "message": MESSAGES[idx],
        "action": ACTIONS[idx],
        "priority": PRIORITIES[idx],
        "created_at": now,
        "created_at_str": now.strftime("%d/%m/%Y %H:%M:%S"),
        "read": False
    }

def _insert_random_notification():
    doc = _make_notification_doc()
    res = notifications_col.insert_one(doc)
    doc["_id"] = str(res.inserted_id)
    return doc

# Endpoint để dev / test tạo 1 notification ngay lập tức
@app.route("/notifications/generate", methods=["POST"])
def api_generate_notification():
    try:
        doc = _insert_random_notification()
        return json_utf8({"message": "Tạo notification thành công", "notification": doc}, 201)
    except Exception as e:
        return json_utf8({"error": str(e)}, 500)

# Lấy danh sách notifications (trả về object có key "notifications" để khớp ApiService)
@app.route("/notifications", methods=["GET"])
def api_get_notifications():
    try:
        docs = list(notifications_col.find().sort("created_at", -1).limit(50))
        result = []
        for d in docs:
            result.append({
                "id": str(d.get("_id")),
                "rule_key": d.get("rule_key"),
                "message": d.get("message"),
                "action": d.get("action"),
                "priority": d.get("priority"),
                "created_at": d.get("created_at").isoformat() if isinstance(d.get("created_at"), datetime) else d.get("created_at"),
                "created_at_str": d.get("created_at_str"),
                "read": bool(d.get("read", False))
            })
        return json_utf8({"notifications": result}, 200)
    except Exception as e:
        return json_utf8({"error": str(e)}, 500)

# Đánh dấu tất cả đã đọc (ApiService gọi POST /notifications/mark-read)
@app.route("/notifications/mark-read", methods=["POST"])
def api_mark_all_read():
    try:
        res = notifications_col.update_many({}, {"$set": {"read": True}})
        return json_utf8({"message": "Đã đánh dấu tất cả là đã đọc", "modified_count": res.modified_count}, 200)
    except Exception as e:
        return json_utf8({"error": str(e)}, 500)

# Xóa tất cả notifications (ApiService gọi DELETE /notifications)
@app.route("/notifications", methods=["DELETE"])
def api_delete_all_notifications():
    try:
        res = notifications_col.delete_many({})
        return json_utf8({"message": "Đã xóa tất cả thông báo", "deleted_count": res.deleted_count}, 200)
    except Exception as e:
        return json_utf8({"error": str(e)}, 500)

# Background task tự động sinh notification mỗi 5 phút
def _background_notifications_task():
    while True:
        try:
            _insert_random_notification()
        except Exception as e:
            print("❌ Lỗi khi sinh notification tự động:", e)
        time.sleep(300)  # 300s = 5 phút

#================= profile =================
@app.route("/profile/<user_id>", methods=["GET"])
def profile(user_id):
    try:
        user = collection.find_one({"_id": ObjectId(user_id)})
        if not user:
            return json_utf8({"error": "Không tìm thấy user"}, 404)

        return json_utf8({
            "username": user["username"],
            "email": user["email"]
        })
    except Exception as e:
        return json_utf8({"error": str(e)}, 500)
    


# ================== FORUM ROUTES ==================
db = client["testdb"]
posts_col = db["forum_posts"]

@app.route("/forum/posts", methods=["GET"])
def forum_get_posts():
    try:
        limit = int(request.args.get("limit", 50))
        skip = int(request.args.get("skip", 0))
        docs = list(posts_col.find().sort("created_at", -1).skip(skip).limit(limit))
        for d in docs:
            d["_id"] = str(d["_id"])
            d["comments"] = d.get("comments", [])
            # If image/video is stored as relative path, normalize to full URL for client convenience
            if d.get("image") and d["image"].startswith("/uploads/"):
                d["image"] = request.host_url.rstrip("/") + d["image"]
            if d.get("video") and d["video"].startswith("/uploads/"):
                d["video"] = request.host_url.rstrip("/") + d["video"]
        return json_utf8({"posts": docs}, 200)
    except Exception as e:
        print("Forum GET posts error:", e)
        return json_utf8({"error": str(e)}, 500)

# ------------------------ GET /forum/post/<id> ------------------------
@app.route("/forum/post/<post_id>", methods=["GET"])
def forum_get_post(post_id):
    try:
        if not ObjectId.is_valid(post_id):
            return json_utf8({"error": "Invalid post_id"}, 400)
        post = posts_col.find_one({"_id": ObjectId(post_id)})
        if not post:
            return json_utf8({"error": "Post not found"}, 404)
        post["_id"] = str(post["_id"])
        post["comments"] = post.get("comments", [])
        if post.get("image") and post["image"].startswith("/uploads/"):
            post["image"] = request.host_url.rstrip("/") + post["image"]
        if post.get("video") and post["video"].startswith("/uploads/"):
            post["video"] = request.host_url.rstrip("/") + post["video"]
        return json_utf8({"post": post}, 200)
    except Exception as e:
        print("Forum GET post error:", e)
        return json_utf8({"error": str(e)}, 500)

# ------------------------ POST /forum/upload ------------------------
UPLOAD_FOLDER = "uploads/forum"
ALLOWED_IMAGE_EXT = {"png", "jpg", "jpeg"}
ALLOWED_VIDEO_EXT = {"mp4", "mov"}
@app.route("/forum/upload", methods=["POST", "OPTIONS"])
def forum_upload():
    if request.method == "OPTIONS":
        return '', 200
    try:
        # ensure folder exists
        if not os.path.exists(UPLOAD_FOLDER):
            os.makedirs(UPLOAD_FOLDER)

        file = (
            request.files.get("file")
            or request.files.get("image")
            or request.files.get("video")
            or request.files.get("media")
        )
        if not file or (not getattr(file, "filename", None)) or file.filename.strip() == "":
            return json_utf8({"error": "Missing file or empty filename"}, 400)

        filename = secure_filename(file.filename)
        if "." not in filename:
            return json_utf8({"error": "Invalid filename (no extension)"}, 400)

        ext = filename.rsplit(".", 1)[-1].lower()
        if ext not in ALLOWED_IMAGE_EXT.union(ALLOWED_VIDEO_EXT):
            return json_utf8({"error": "File type not allowed"}, 400)

        save_name = f"{datetime.utcnow().strftime('%Y%m%d%H%M%S%f')}_{filename}"
        save_path = os.path.join(UPLOAD_FOLDER, save_name)
        file.save(save_path)

        # Construct a full URL so client can directly use Image.network(...)
        file_url = request.host_url.rstrip("/") + f"/uploads/forum/{save_name}"

        return json_utf8({"message": "Upload success", "path": file_url, "url": file_url}, 201)
    except Exception as e:
        print("Forum upload error:", e)
        return json_utf8({"error": str(e)}, 500)

# ------------------------ POST /forum/create ------------------------
@app.route("/forum/create", methods=["POST", "OPTIONS"])
def forum_create_post():
    if request.method == "OPTIONS":
        return '', 200
    try:
        data = request.get_json(silent=True) or {}
        if not data.get("content"):
            return json_utf8({"error": "Missing content"}, 400)

        # If client sent relative path, keep it; here we accept full URL as well
        image_field = data.get("image") or None
        video_field = data.get("video") or None

        post = {
            "user_name": data.get("user_name", "Người dùng"),
            "user_avatar": data.get("user_avatar"),
            "content": data.get("content", ""),
            "image": image_field,
            "video": video_field,
            "category": data.get("category"),
            "created_at": datetime.utcnow(),
            "likes": 0,
            "liked_by": [],
            "comments": []
        }
        res = posts_col.insert_one(post)
        return json_utf8({"message": "Post created", "post_id": str(res.inserted_id)}, 201)
    except Exception as e:
        print("Forum create post error:", e)
        return json_utf8({"error": str(e)}, 500)

# ------------------------ POST /forum/comment ------------------------
@app.route("/forum/comment", methods=["POST", "OPTIONS"])
def forum_comment():
    if request.method == "OPTIONS":
        return '', 200
    try:
        data = request.get_json(silent=True) or {}
        post_id = data.get("post_id")
        text = data.get("text")
        if not post_id or not text:
            return json_utf8({"error": "Missing post_id or text"}, 400)
        if not ObjectId.is_valid(post_id):
            return json_utf8({"error": "Invalid post_id"}, 400)
        comment = {
            "_id": ObjectId(),
            "user_name": data.get("user_name", "Người dùng"),
            "user_avatar": data.get("user_avatar"),
            "text": text,
            "created_at": datetime.utcnow()
        }
        res = posts_col.update_one({"_id": ObjectId(post_id)}, {"$push": {"comments": comment}})
        if res.matched_count == 0:
            return json_utf8({"error": "Post not found"}, 404)
        comment["_id"] = str(comment["_id"])
        return json_utf8({"message": "Comment added", "comment": comment}, 201)
    except Exception as e:
        print("Forum comment error:", e)
        return json_utf8({"error": str(e)}, 500)

# ------------------------ POST /forum/like ------------------------
@app.route("/forum/like", methods=["POST", "OPTIONS"])
def forum_like():
    if request.method == "OPTIONS":
        return '', 200
    try:
        data = request.get_json(silent=True) or {}
        post_id = data.get("post_id")
        user_id = data.get("user_id")
        if not post_id:
            return json_utf8({"error": "Missing post_id"}, 400)
        if not ObjectId.is_valid(post_id):
            return json_utf8({"error": "Invalid post_id"}, 400)
        post = posts_col.find_one({"_id": ObjectId(post_id)})
        if not post:
            return json_utf8({"error": "Post not found"}, 404)
        liked_by = post.get("liked_by", [])
        if user_id and user_id in liked_by:
            posts_col.update_one({"_id": ObjectId(post_id)}, {"$pull": {"liked_by": user_id}, "$inc": {"likes": -1}})
            return json_utf8({"message": "Unliked"}, 200)
        else:
            update = {"$inc": {"likes": 1}}
            if user_id:
                update["$push"] = {"liked_by": user_id}
            posts_col.update_one({"_id": ObjectId(post_id)}, update)
            return json_utf8({"message": "Liked"}, 200)
    except Exception as e:
        print("Forum like error:", e)
        return json_utf8({"error": str(e)}, 500)
# ================== MAIN ==================
if __name__ == "__main__":
    t = threading.Thread(target=_background_notifications_task, daemon=True)
    t.start()
    app.run(host="0.0.0.0", port=5000, debug=True)
