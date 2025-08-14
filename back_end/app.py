from flask import Flask, request, jsonify
from flask_cors import CORS
from pymongo import MongoClient
from pymongo.errors import PyMongoError
from werkzeug.security import check_password_hash, generate_password_hash
from bson.objectid import ObjectId

app = Flask(__name__)
CORS(app, resources={r"/*": {"origins": "*"}})

# Kết nối MongoDB
try:
    client = MongoClient(
        "mongodb+srv://lp177529:12345678chin@agriducloi.lg253n8.mongodb.net/"
        "?retryWrites=true&w=majority&appName=Agriducloi"
    )
    db = client["testdb"]
    collection = db["lp177529"]
    print("✅ Kết nối MongoDB thành công!")
except PyMongoError as e:
    print(f"❌ Lỗi kết nối MongoDB: {e}")
    exit(1)

# Route mặc định
@app.route("/", methods=["GET"])
def home():
    return jsonify({"status": "Server is running"}), 200

# Test API
@app.route("/hello", methods=["GET"])
def hello():
    return jsonify({"message": "Hello from Flask!"}), 200

# Đăng ký người dùng
@app.route("/register", methods=["POST"])
def register():
    try:
        data = request.get_json()
        print("Received register request:", data)  # Log debug
        username = data.get("username")
        email = data.get("email")  # Thêm email
        password = data.get("password")

        if not username or not password:
            return jsonify({"error": "Thiếu username hoặc password"}), 400

        if collection.find_one({"username": username}):
            return jsonify({"error": "Username đã tồn tại"}), 400

        hashed_password = generate_password_hash(password)
        print("Generated password hash:", hashed_password)  # Log hash
        user_id = collection.insert_one({
            "username": username,
            "email": email,  # Lưu email
            "password": hashed_password
        }).inserted_id

        return jsonify({"message": "Đăng ký thành công", "user_id": str(user_id)}), 201
    except PyMongoError as e:
        print(f"Error in register: {str(e)}")
        return jsonify({"error": str(e)}), 500
    except Exception as e:
        print(f"Unexpected error in register: {str(e)}")
        return jsonify({"error": f"Lỗi server: {str(e)}"}), 500

# Đăng nhập
@app.route("/login", methods=["POST"])
def login():
    try:
        data = request.get_json()
        print("Received login request:", data)
        username = data.get("username")
        password = data.get("password")

        if not username or not password:
            return jsonify({"error": "Thiếu username hoặc password"}), 400

        user = collection.find_one({"username": username})
        print("User found:", user)
        if not user:
            return jsonify({"error": "Tài khoản không tồn tại"}), 404

        print("Stored password hash:", user["password"])
        print("Provided password:", password)
        print("Password match:", check_password_hash(user["password"], password))
        if check_password_hash(user["password"], password):
            return jsonify({"message": "Đăng nhập thành công", "user_id": str(user["_id"])}), 200
        else:
            return jsonify({"error": "Sai mật khẩu"}), 401
    except PyMongoError as e:
        print(f"Error in login: {str(e)}")
        return jsonify({"error": str(e)}), 500
    except Exception as e:
        print(f"Unexpected error in login: {str(e)}")
        return jsonify({"error": f"Lỗi server: {str(e)}"}), 500

# Lấy danh sách users
@app.route("/get_users", methods=["GET"])
def get_users():
    try:
        users = list(collection.find({}, {"_id": 0}))
        return jsonify(users), 200
    except PyMongoError as e:
        print(f"Error in get_users: {str(e)}")
        return jsonify({"error": str(e)}), 500

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)