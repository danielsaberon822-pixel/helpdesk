import os
import re
import pymysql
from flask import Flask, jsonify, request, send_from_directory

DB_HOST = os.getenv("DB_HOST", "localhost")
DB_USER = os.getenv("DB_USER", "helpdesk")
DB_PASS = os.getenv("DB_PASS", "gwapoko")
DB_NAME = os.getenv("DB_NAME", "helpdesk")

MIN_SCORE = 0.35

IGNORED_WORDS = ["a", "an", "the", "is", "are", "am", "do", "does", "i", "my", "me",
                 "to", "of", "in", "on", "for", "and", "or", "can", "how", "what",
                 "when", "where", "who", "which", "there", "any", "it", "be", "at",
                 "if", "should", "will", "you", "we", "your", "our", "about", "get",
                 "have", "has"]

app = Flask(__name__)

def connect_db():
  
    return pymysql.connect(
        host=DB_HOST,
        user=DB_USER,
        password=DB_PASS,
        database=DB_NAME,
        charset="utf8mb4",
        cursorclass=pymysql.cursors.DictCursor,  
        autocommit=True,                         
    )


def get_words(text):
    words = []
    for word in re.findall(r"[a-z0-9]+", text.lower()):
        if word in IGNORED_WORDS:
            continue                      
        if len(word) > 3:
            word = word.rstrip("s")       
        if word not in words:
            words.append(word)
    return words


def get_common_questions(cursor):
    cursor.execute("SELECT id, question FROM faqs WHERE active = 1 ORDER BY id LIMIT 10")
    return cursor.fetchall()


def find_best_answer(cursor, message):
    student_words = get_words(message)
    if len(student_words) == 0:
        return None, 0.0

    cursor.execute("SELECT id, question, answer, keywords FROM faqs WHERE active = 1")
    faqs = cursor.fetchall()

    cursor.execute("SELECT faq_id, question FROM faq_variants")
    variants = {}
    for row in cursor.fetchall():
        if row["faq_id"] not in variants:
            variants[row["faq_id"]] = []
        variants[row["faq_id"]].append(row["question"])

    best_faq = None
    best_score = 0.0

    for faq in faqs:
        texts = [faq["question"]] + variants.get(faq["id"], [])
        faq_score = 0.0
        for text in texts:
            saved_words = get_words(text)
            if len(saved_words) == 0:
                continue
            shared = len(set(student_words) & set(saved_words))
            score = shared / len(student_words) * 0.6 + shared / len(saved_words) * 0.4
            if score > faq_score:
                faq_score = score

        keyword_hits = len(set(student_words) & set(get_words(faq["keywords"])))
        faq_score = min(1.0, faq_score + 0.15 * keyword_hits)

        if faq_score > best_score:
            best_faq = faq
            best_score = faq_score

    return best_faq, best_score


def answer_message(cursor, message):
    if message == "":
        return {"reply": "Please type your question.",
                "suggestions": get_common_questions(cursor)}

    if re.match(r"\s*(hi|hello|hey|good (morning|afternoon|evening)|kumusta)\b", message, re.I):
        return {"reply": "Hello! I can help with registration, payments, grades and school rules. "
                         "Pick a topic below or type your question.",
                "suggestions": get_common_questions(cursor)}

    if re.match(r"\s*(thanks|thank you|salamat|ok|okay)\b", message, re.I):
        return {"reply": "You're welcome! Ask me anything else about school matters.",
                "suggestions": []}

    faq, score = find_best_answer(cursor, message)

    if faq is not None and score >= MIN_SCORE:
        cursor.execute("UPDATE faqs SET hits = hits + 1 WHERE id = %s", (faq["id"],))
        cursor.execute("INSERT INTO chat_logs (message, faq_id, score) VALUES (%s, %s, %s)",
                       (message, faq["id"], score))
        return {"reply": faq["answer"], "matched": faq["question"], "suggestions": []}

    cursor.execute("INSERT INTO chat_logs (message, faq_id, score) VALUES (%s, NULL, %s)",
                   (message, score))
    return {"reply": "I couldn't find an answer to that. Try rephrasing, pick one of these "
                     "common questions, or visit the Registrar's or Student Affairs Office for help.",
            "suggestions": get_common_questions(cursor)}


@app.get("/")
def home():
    return send_from_directory(app.root_path, "index.html")


@app.post("/chat")
def chat():
    data = request.get_json(silent=True)
    if data is None:
        data = {}
    message = (data.get("message") or "").strip()[:500]

    try:
        connection = connect_db()
    except pymysql.MySQLError:
        return jsonify(reply="The help desk database is not reachable. Please try again later."), 500

    cursor = connection.cursor()
    result = answer_message(cursor, message)
    cursor.close()
    connection.close()
    return jsonify(result)

if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000, debug=True)
