import gradio as gr
from ollama import chat
from ollama import ChatResponse
from ollama import Client
import sys
import json

PREPROMPT = "You are a chatbot and your goad is to provide the best answer to the user. You have access to the history of the conversation for context but have to respond only to the last user message. Do not comment how the user talks with you. Go straight to the point."

EXPLAIN_CODE_INSTRUCTION = "Explain the code. If there is no code, say that you can't do your analysis."
ADD_COMMENTS_INSTRUCTION = "Add comments to the code. Don't say anything else. If there is no code, say that you can't do anything."
REWRITE_CODE_INSTRUCTION = "Rewrite the code applying the best coding style and using the most optimized algorithms methods. If there is no code, say that you can't do anything."

# Simple user database (in-memory) with a field for saved responses
users_db = {
    "admin": {
        "password": "admin",
        "saved_responses": []
    }
}

args = sys.argv

if len(args) > 1:
    model = args[1]

def get_model_response(input_text, model):
    client = Client(
        host='http://localhost:8000'
    )
    response: ChatResponse = client.chat(model=model, messages=[{'role': 'user', 'content': input_text}])
    
    if response:
        print(response)
        return response['response']
    else:
        return "Error: Unable to get response from " + model + " model."


# Authentication functions
def login(username, password):
    global current_user
    if username in users_db and users_db[username]["password"] == password:
        current_user = username
        return gr.update(visible=False), gr.update(visible=True), ""
    else:
        return gr.update(visible=True), gr.update(visible=False), "Invalid credentials"

def register(username, password):
    if username in users_db:
        return "Username already exists"
    users_db[username] = {"password": password, "saved_responses": []}
    return "Registration successful"

def save_response(chat_history):
    global current_user
    if current_user and chat_history:
        users_db[current_user]["saved_responses"].append(chat_history[-1][1])
        return f"Response saved! Total saved responses: {len(users_db[current_user]['saved_responses'])}"
    return "No response to save or user not logged in."

def upload_file(uploaded_file):
    if uploaded_file:
        with open(uploaded_file.name, "r") as file:
            file_content = file.read()
        return file_content, f"Uploaded file: {uploaded_file.name}"
    return "", "No file uploaded"

def save_file_content(file_content, uploaded_file_display):
    file_name = uploaded_file_display.replace("Uploaded file: ", "")
    if file_name:
        with open(file_name, "w") as file:
            file.write(file_content)
        return "File saved successfully!"
    return "No file to save."

def analyze_file_with_instruction(instruction, file_content):
    if file_content:
        full_prompt = f"{instruction}\n\nFile content:\n{file_content}"
        response = get_model_response(full_prompt, model)
        return response
    return "No content to analyze."

with gr.Blocks() as demo:
    # Login and Registration Blocks
    """""with gr.Blocks(visible=False) as auth_block:
        with gr.Tabs():
            with gr.TabItem("Login"):
                login_username = gr.Textbox(label="Username")
                login_password = gr.Textbox(label="Password", type="password")
                login_btn = gr.Button("Login")
                login_msg = gr.Markdown()

            with gr.TabItem("Register"):
                register_username = gr.Textbox(label="Username")
                register_password = gr.Textbox(label="Password", type="password")
                register_btn = gr.Button("Register")
                register_msg = gr.Markdown()"""""

    # Main App Block (initially hidden)
    with gr.Blocks(visible=False) as app_block:
        with gr.Column(scale=1):
            file_upload = gr.File(label="Upload a file")
            uploaded_file_display = gr.Markdown("No file uploaded")
            upload_btn = gr.Button("Upload File")
            file_content_box = gr.Textbox(label="File Content", lines=10)
            explain_code_btn = gr.Button("Explain code")
            explain_code_msg = gr.Markdown()
            add_comments_btn = gr.Button("Add comments")
            add_comments_msg = gr.Markdown()
            rewrite_code_btn = gr.Button("Rewrite code")
            rewrite_code_msg = gr.Markdown()

        with gr.Column(scale=1):
            chatbot = gr.Chatbot(height=600)
            txt = gr.Textbox(show_label=False, placeholder="Enter your message here...", lines=1)
            submit_btn = gr.Button("Send")
            save_response_btn = gr.Button("Save Response")
            save_response_msg = gr.Markdown()


        def respond(message, chat_history, uploaded_file):
            file_display_text = "No file uploaded"
            if uploaded_file:
                with open(uploaded_file.name, "r") as file:
                    file_content = file.read()
                    message += f"\n\nFile content:\n{file_content}"
                    file_display_text = f"Uploaded file: {uploaded_file.name}"

            # Update to include chat history in the prompt
            full_prompt = "\n".join([f"User: {msg[0]}\nBot: {msg[1]}" for msg in chat_history]) + f"\nUser: {message}"
            full_prompt = PREPROMPT + full_prompt
            print(full_prompt)
            response = get_model_response(full_prompt, model)
            chat_history.append((message, response))
            return "", chat_history, file_display_text

        txt.submit(respond, [txt, chatbot, file_upload], [txt, chatbot, uploaded_file_display])
        submit_btn.click(respond, [txt, chatbot, file_upload], [txt, chatbot, uploaded_file_display])
        upload_btn.click(upload_file, [file_upload], [file_content_box, uploaded_file_display])

        explain_code_btn.click(analyze_file_with_instruction, [gr.State(EXPLAIN_CODE_INSTRUCTION), file_content_box], [explain_code_msg])
        add_comments_btn.click(analyze_file_with_instruction, [gr.State(ADD_COMMENTS_INSTRUCTION), file_content_box], [add_comments_msg])
        rewrite_code_btn.click(analyze_file_with_instruction, [gr.State(REWRITE_CODE_INSTRUCTION), file_content_box], [rewrite_code_msg])

    # Bind authentication buttons
    #login_btn.click(login, [login_username, login_password], [auth_block, app_block, login_msg])
    #register_btn.click(register, [register_username, register_password], [register_msg])

demo.launch()