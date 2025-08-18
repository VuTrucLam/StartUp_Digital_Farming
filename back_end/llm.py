from transformers import pipeline, AutoTokenizer, AutoModelForSeq2SeqLM

MODEL_NAME = "VietAI/vit5-base"

# Load tokenizer và model
tokenizer = AutoTokenizer.from_pretrained(MODEL_NAME)
# Gỡ giới hạn max_length mặc định (đề phòng lỗi cắt văn bản)
tokenizer.model_max_length = int(1e30)

model = AutoModelForSeq2SeqLM.from_pretrained(MODEL_NAME)

# Khởi tạo pipeline
generator = pipeline(
    "text2text-generation",
    model=model,
    tokenizer=tokenizer
)

MAX_TOKENS = 512  # số token tối đa muốn sinh

def generate_answer(context, question):
    """
    Sinh câu trả lời dựa trên ngữ cảnh và câu hỏi.
    """
    prompt = f"Ngữ cảnh:\n{context}\n\nCâu hỏi: {question}\nTrả lời:"

    result = generator(
        prompt,
        max_new_tokens=MAX_TOKENS,
        do_sample=True,
        temperature=0.7
        # ❌ Không dùng return_full_text vì model này không hỗ trợ
    )

    return result[0]['generated_text']
# sinh ra câu trả lời 