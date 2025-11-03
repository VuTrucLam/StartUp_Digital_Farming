# populate_data.py
from pymongo import MongoClient
from pymongo.errors import PyMongoError
from datetime import datetime
from bson.objectid import ObjectId  # Để dùng ObjectId nếu cần

# Kết nối MongoDB (copy từ app.py)
try:
    client = MongoClient("mongodb+srv://vutruclam1202:756a4OVWcotKDvr4@agriducloi.lg253n8.mongodb.net/")
    db = client["testdb"]
    print("✅ Kết nối MongoDB thành công!")
except PyMongoError as e:
    print(f"❌ Lỗi kết nối MongoDB: {e}")
    raise

# Collection cho users (đã có, chỉ để tham chiếu user_id)
users_collection = db["lp177529"]

# Tạo collection mới nếu chưa tồn tại (MongoDB tự tạo khi insert)
plots_collection = db["plots"]
care_logs_collection = db["care_logs"]
collection_collection = db["Collection"]  # Tên collection bạn muốn, có thể đổi thành "harvests" nếu phù hợp

# Lấy user_id mẫu từ users (giả sử bạn đã tạo users ở bước 2)
# Nếu chưa, chạy script này sau khi register users
user_ids = [
    users_collection.find_one({"username": "Nguyen Van A"})["_id"],
    users_collection.find_one({"username": "Tran Thi B"})["_id"],
    users_collection.find_one({"username": "Le Van C"})["_id"]
]

# Insert dữ liệu mẫu cho plots
plots_data = [
    {
        "user_id": user_ids[0],  # Liên kết với user
        "name": "Vườn cà phê 1",
        "date_planted": datetime(2023, 5, 15),  # Ngày trồng
        "expected_harvest": datetime(2025, 10, 1),  # Ngày thu hoạch dự kiến
        "tree_count": 500,
        "variety": "Arabica",
        "status": "Đang phát triển"
    },
    {
        "user_id": user_ids[1],
        "name": "Vườn cà phê 2",
        "date_planted": datetime(2024, 1, 10),
        "expected_harvest": datetime(2026, 3, 15),
        "tree_count": 300,
        "variety": "Robusta",
        "status": "Mới trồng"
    },
    {
        "user_id": user_ids[2],
        "name": "Vườn cà phê 3",
        "date_planted": datetime(2022, 8, 20),
        "expected_harvest": datetime(2024, 12, 5),
        "tree_count": 1000,
        "variety": "Liberica",
        "status": "Sắp thu hoạch"
    }
]

plots_collection.insert_many(plots_data)
print("✅ Đã insert 3 plots!")

# Insert dữ liệu mẫu cho care_logs (liên kết với plot_id)
# Lấy plot_id từ plots vừa insert
plot_ids = [plot["_id"] for plot in plots_collection.find({})]

care_logs_data = [
    {
        "plot_id": plot_ids[0],
        "date": datetime(2024, 6, 10),
        "activity": "Tưới nước",
        "details": "Tưới 500 lít nước cho vườn, kiểm tra độ ẩm đất."
    },
    {
        "plot_id": plot_ids[1],
        "date": datetime(2024, 7, 5),
        "activity": "Phun thuốc trừ sâu",
        "details": "Phun thuốc cho bệnh rỉ sắt trên lá."
    },
    {
        "plot_id": plot_ids[2],
        "date": datetime(2024, 8, 1),
        "activity": "Bón phân",
        "details": "Bón 200kg phân hữu cơ, theo dõi tăng trưởng."
    }
]

care_logs_collection.insert_many(care_logs_data)
print("✅ Đã insert 3 care_logs!")

# Insert dữ liệu mẫu cho Collection (giả sử là harvests hoặc notifications)
collection_data = [
    {
        "plot_id": plot_ids[0],
        "date": datetime(2025, 10, 1),
        "type": "Thu hoạch",
        "message": "Thu hoạch lô đầu tiên, dự kiến 200kg hạt."
    },
    {
        "plot_id": plot_ids[1],
        "date": datetime(2026, 3, 15),
        "type": "Cảnh báo",
        "message": "Cảnh báo sâu bệnh, cần kiểm tra ngay."
    },
    {
        "plot_id": plot_ids[2],
        "date": datetime(2024, 12, 5),
        "type": "Thu hoạch",
        "message": "Thu hoạch hoàn tất, tổng 500kg."
    }
]

collection_collection.insert_many(collection_data)
print("✅ Đã insert 3 records vào Collection!")