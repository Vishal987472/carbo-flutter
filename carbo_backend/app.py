from flask import Flask, request, jsonify
from flask_cors import CORS
import google.generativeai as genai
import os
from dotenv import load_dotenv

load_dotenv()

app = Flask(__name__)
CORS(app)

# Configure Gemini API
genai.configure(api_key=os.getenv("GOOGLE_API_KEY"))

# Auto-select a valid model
AVAILABLE_MODELS = [m.name for m in genai.list_models()]
if "models/gemini-2.5-flash" in AVAILABLE_MODELS:
    MODEL_NAME = "gemini-2.5-flash"
elif "models/gemini-2.5-pro" in AVAILABLE_MODELS:
    MODEL_NAME = "gemini-2.5-pro"
else:
    MODEL_NAME = AVAILABLE_MODELS[0]

model = genai.GenerativeModel(MODEL_NAME)


@app.route("/chat", methods=["POST"])
def chat():
    try:
        data = request.get_json()
        user_message = data.get("message", "")
        if not user_message:
            return jsonify({"error": "Message is required"}), 400

        response = model.generate_content(
            f"You are Carbo, an eco-assistant. Give helpful, friendly insights about reducing carbon footprint. "
            f"User said: {user_message}"
        )

        ai_reply = getattr(response, "text", "").strip() or "Sorry, I didn’t understand that."
        return jsonify({"reply": ai_reply})

    except Exception as e:
        return jsonify({"error": str(e)}), 500


@app.route('/smart_insight', methods=['POST'])
def smart_insight():
    data = request.get_json()
    footprint = data.get('footprint', 0)

    prompt = f"""
    You are Carbo, an AI sustainability assistant.
    The user's monthly carbon footprint is {footprint} kg CO₂.
    Give one short, friendly, motivational insight on how they can improve or maintain their performance to reduce carbon footprint.
    Keep it under 2 sentences and use 1–2 emojis.
    """

    try:
        response = model.generate_content(prompt)
        ai_insight = response.text.strip()
        return jsonify({"insight": ai_insight})
    except Exception as e:
        return jsonify({"error": str(e)}), 500

@app.route('/eco_tip', methods=['GET'])
def eco_tip():
    prompt = """
    You are Carbo, an AI eco assistant.
    Give one short, motivational daily eco tip for reducing carbon footprint.
    Keep it under 2 sentences and use 1 emoji.
    """
    try:
        response = model.generate_content(prompt)
        return jsonify({"tip": response.text.strip()})
    except Exception as e:
        return jsonify({"error": str(e)}), 500

@app.route("/comparison_insight", methods=["POST"])
def comparison_insight():
    try:
        data = request.get_json()
        user_footprint = data.get("footprint", 0)
        community_avg = 65.0

        prompt = f"""
        You are Carbo, the eco assistant.
        The user's carbon footprint is {user_footprint} kg CO₂.
        The community average is {community_avg} kg CO₂.
        Write one short, friendly, personalized message comparing their usage,
        and include one emoji related to eco-lifestyle.
        """

        response = model.generate_content(prompt)
        return jsonify({"insight": response.text.strip()})
    except Exception as e:
        return jsonify({"error": str(e)}), 500


if __name__ == "__main__":
    app.run(debug=True)
