# PFEE-LLM: Platform for Code Analysis and Enhanced using LLMs

## Description
**PFEE-LLM** is a platform designed to leverage Large Language Models (LLMs) for code analysis and enhancement tasks. This project integrates LangChain and Ollama to provide users with a powerful toolset for detecting syntax errors, identifying security vulnerabilities, suggesting code improvements, and generating comments or documentation. With a streamlined interface built using Flask and Gradio, users can easily interact with the models to analyze and enhance their codebases.

## Table of Contents

- [Features](#features)
- [Installation](#installation)
- [Usage](#usage)
- [Architecture](#architecture)
- [Configuration](#configuration)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [License](#license)
- [Acknowledgments](#acknowledgments)

## Features
- **Syntax Error Detection**: Automatically identifies syntax errors in code and provides suggestions for correction.
- **Security Vulnerability Identification**: Analyzes code for common security flaws and provides recommendations for mitigation.
- **Code Commenting and Documentation**: Generates comments and documentation to improve code readability and maintainability.
- **Interactive Prompt Preprocessing**: Preprocesses prompts by re-synthesizing questions, proposing new exploration angles, or predicting potential issues.
- **Multiple Language Models**: Supports various LLMs via LangChain, allowing users to choose models best suited for their specific tasks.
- **User-Friendly Interface**: Utilizes Gradio for a clean and interactive UI to facilitate code analysis and interaction with models.
- **Conversational Retrieval**: Employs Conversational Retrieval Chain for efficient access and analysis of code documents.

## Installation
### Steps
1. **Clone the Repository**

   ```bash
   git clone https://gitlab.cri.epita.fr/aymen.gassem
   cd pfee-llm
   ```

2. **Set Up a Virtual Environment**

A virtual environment is created automatically, but you can also create one manually:

   ```bash
   pip install --user virtualenv
   virtualenv -p python3 pfee_env
   source ./pfee_env/bin/activate
   ```

3. **Install Dependencies**

All dependencies are automatically added, but you can add them manually:

   ```bash
   pip install -r requirements.txt
   ```

4. **Install Ollama CLI**

Follow the official instructions to install the Ollama CLI tool.
You can also use:

   ```bash
   ./pfee_llm.sh --download
   ```

5. Pull Required Models

Before running the application, ensure that the models are pulled using Ollama:

   ```bash
   ollama pull MODEL
   ```

### Requirements
All required python libraries are listed in the ``requirements.txt``.
If you want to dockerize the application, the requirements are installed automatically.

To dockerize the application you'll need Docker: ``https://docs.docker.com/get-docker/``

Different models can be used for the application:
-  Ministral (8B)           =>  cas/ministral-8b-instruct-2410_q4km"
-  Llama 3.2 (1B)           =>  llama3.2:1b"
-  Llama 3.1 (8B)           =>  llama3.1"
-  Llama 3.2 (3B)           =>  llama3.2"
-  Llama 3.1 (70B)          =>  llama3.1:70b"
-  Phi 3 Mini (3.8B)        =>  phi3"
-  Phi 3 Instruct (3.82B)   =>  phi3:instruct"
-  Phi 3 Medium (14B)       =>  phi3:medium"
-  Gemma 2 (2B)             =>  gemma2:2b"
-  Gemma 2 (9B)             =>  gemma2"
-  Gemma 2 (27B)            =>  gemma2:27b"
-  Mistral (7B)             =>  mistral
-  Moondream 2 (1.4B)       =>  moondream
-  Neural Chat (7B)         =>  neural-chat
-  Starling (7B)            =>  starling-lm
-  Code Llama (7B)          =>  codellama
-  Llama 2 Uncensored (7B)  =>  llama2-uncensored
-  LLaVA (7B)               =>  llava
-  Solar (10.7B)            =>  solar
   ... and more!

All models are available here: ``https://github.com/ollama/ollama``

You should have at least 8 GB of RAM available to run the 7B models, 16 GB to run the 13B models, and 32 GB to run the 33B models (xB the number of parameters).

## Usage
### Running the Application
To start the application, run the following command:
   ```bash
   ./pfee_llm.sh -R front_chat.py YOUR_PULLED_MODEL
   ```
You can also type the name of another model. It will be downloaded automatically.


More information available with:
   ```bash
   ./pfee_llm.sh -h
   ```

It is possible to run the application separately with:
- Start the Flask Server: 
   ```bash
   python3 chat.py
   ```
- Open the Gradio Interface:
   ```bash
   python3 run front_chat.py
   ```

### Stop the Application
Simply type 'exit' in your command prompt (press the Enter key and try again if necessary).

**Access the Application**

Open your web browser and go to [http://127.0.0.1:7860](http://127.0.0.1:7860) to use the Gradio interface.

## Functionalities
- **Upload Files**: Upload your Python files to analyze.
- **Chat with Models**: Enter code snippets and interact with models for analysis.
- **Save Responses**: Store the responses for later review or documentation.
- **Login/Registration**: Manage user accounts with login and registration features.

## Architecture
The PFEE-LLM platform consists of two main components:

1. **Backend**: The backend is built using Flask and Ollama to handle requests and interact with language models for code analysis tasks. It is responsible for managing the input, processing it with LLMs, and returning results.

2. **Frontend**: The frontend is developed using Gradio to provide a user-friendly interface for users to interact with the platform. It offers functionalities for file upload, chat interface, and result visualization.

### Backend
- **Flask Server**: Handles HTTP requests and communicates with the LLMs.
- **Ollama Integration**: Manages model interaction and execution.

### Frontend
- **Gradio**: Provides an interactive web interface for users to upload code, receive analysis, and interact with LLMs.

## Troubleshooting
### Common issues

- **Model Not Found**: Ensure you have pulled the necessary models using the Ollama CLI.

   ```bash
   ollama pull MODEL
   ```

- **Connection Errors**: Verify that both the Flask server and Gradio interface are running correctly and listening on the appropriate ports.

### Logs and Debugging

For debugging, you can check the logs generated by Flask and Gradio for detailed information about any issues.

- **Flask Logs**: Check the terminal running ``chat.py``.
- **Gradio Logs**: Check the terminal running ``front_chat.py``.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments
- **LangChain**: For providing powerful language model integration.
- **Ollama**: For seamless model management and execution.
- **Gradio**: For creating a clean and interactive user interface.
