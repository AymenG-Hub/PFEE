from flask import Flask, request, jsonify
import ollama

app = Flask(__name__)

@app.route('/api/chat', methods=['POST'])
def chat():
    data = request.json
    response = ollama.chat(model=data.get("model"), messages=data.get("messages"))
    return jsonify({"response": response['message']['content']})

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=8000)
