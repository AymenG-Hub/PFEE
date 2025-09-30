#!/bin/sh

# Fonction pour afficher l'aide
show_help() {
    echo "Usage: ./pfee_llm.sh [COMMAND] [ARGS...]"
    echo ""
    echo "Commands:"
    echo "  -dl, --download                           Download and install the Ollama library"
    echo "  -c, --create NAME MODEL_FILE              Create a model by importing a GGUF file"
    echo "  -r, --run MODEL                           Run the specified model"
    echo "  -R, --run_app APPLICATION MODEL           Run the specified application with the specified model"
    echo "  -do, --dockerize MODEL                    Create and manage a Docker container for the specified model"
    echo "  -h, --help                                Show this help message"
    echo "  -s, --stop                                Stop server and application"
    echo "  -s, --stop CONTAINER                      Stop Docker container"
    echo "  -cl, --clear CONTAINER                    Stop Docker container, and remove Docker container and image"
    echo ""
    echo "Models available for download:"
    echo "  Ministral (8B)           =>  cas/ministral-8b-instruct-2410_q4km"
    echo "  Llama 3.2 (1B)           =>  llama3.2:1b"
    echo "  Llama 3.1 (8B)           =>  llama3.1"
    echo "  Llama 3.2 (3B)           =>  llama3.2"
    echo "  Llama 3.1 (70B)          =>  llama3.1:70b"
    echo "  Phi 3 Mini (3.8B)        =>  phi3"
    echo "  Phi 3 Instruct (3.82B)   =>  phi3:instruct"
    echo "  Phi 3 Medium (14B)       =>  phi3:medium"
    echo "  Gemma 2 (2B)             =>  gemma2:2b"
    echo "  Gemma 2 (9B)             =>  gemma2"
    echo "  Gemma 2 (27B)            =>  gemma2:27b"
    echo "  Mistral (7B)             =>  mistral"
    echo "  Moondream 2 (1.4B)       =>  moondream"
    echo "  Neural Chat (7B)         =>  neural-chat"
    echo "  Starling (7B)            =>  starling-lm"
    echo "  Code Llama (7B)          =>  codellama"
    echo "  Llama 2 Uncensored (7B)  =>  llama2-uncensored"
    echo "  LLaVA (7B)               =>  llava"
    echo "  Solar (10.7B)            =>  solar"
    echo "  ... and more!"
    echo ""
    echo "Note: You should have at least 8 GB of RAM available to run the 7B models, 16 GB to run the 13B models, and 32 GB to run the 33B models (..B the number of parameters)."
}

# Fonction pour télécharger la librairie ollama
download_ollama() {
    curl -fsSL https://ollama.com/install.sh | sh
}

# Fonction pour exécuter un modèle
run_model() {
    model=$1
    ollama run $model
}

run_app() {
    app=$1
    model=$2

    pip install virtualenv
    virtualenv -p python3 pfee_env
    source ./pfee_env/bin/activate

    pip install -r requirements.txt

    # Vérifier si le modèle est déjà téléchargé
    if [ ! -d "/usr/share/ollama/.ollama/models/manifests/registry.ollama.ai/library/$model" ]; then
        echo "Model $model not found, but will be downloaded now."
        ollama pull $model
    fi

    start() {
        echo ""
        echo "Starting the app..."
        # Commande pour démarrer le serveur backend (Flask)
        python3 chat.py &
        BACKEND_PID=$!
        
        # Commande pour démarrer le frontend (Gradio)
        python3 $app $model &
        FRONTEND_PID=$!
        
        echo "App started: backend PID=$BACKEND_PID, frontend PID=$FRONTEND_PID"
        echo ""
    }

    stop() {
        echo "Stopping the app..."
        # Stopper le backend
        kill $BACKEND_PID
        # Stopper le frontend
        kill $FRONTEND_PID
        echo "App stopped"
    }

    # Démarrer les applications
    start

    # Boucle pour surveiller l'entrée utilisateur
    while true; do
        read -p "Type 'exit' to stop the app: " input
        if [ "$input" = "exit" ]; then
            stop
            break
        fi
        sleep 1
    done
}

# Fonction pour créer un modèle en important un fichier GGUF
create_model() {
    model_name=$1
    model_file=$2
    if [ -f "$model_file" ]; then
        echo "FROM $model_file" > Modelfile
        ollama create $model_name -f Modelfile
    else
        echo "Model file not found: $model_file"
        echo "Please specify a GGUF file to import"
        exit 1
    fi
}

dockerize_model() {
    model=$1
    container_name="ollama_${model}"
    echo "Creating Docker image for model: $model"
    docker build -t $container_name .
    # docker run -d -v ollama:/root/.ollama -p 11435:11434 --name $image_name ollama/ollama
    echo "Docker image created with name: $container_name"
    sleep 2
    docker run --name $container_name -d $container_name
    if docker ps -a --format '{{.Names}}' | grep -q $container_name; then
        echo "Docker container created with name: $container_name"
    else
        echo "Failed to create Docker container $container_name"
    fi
    echo ""
    echo "To start a shell inside the container, run: docker exec -it $container_name bash"
    echo "To stop the container, run: docker stop $container_name"
    echo "To remove the container, run: docker rm $container_name"
}

stop() {
    # Arrêter le serveur et l'application
    server_pid=$(lsof -t -i :"8000")
    app_pid=$(lsof -t -i :"7860")

    if [ -z "$server_pid" ]; then
        echo "No process found using port 8000."
    else
        kill -9 `lsof -t -i:8000`
    fi

    if [ -z "$app_pid" ]; then
        echo "No process found using port 7860."
    else
        kill -9 `lsof -t -i:7860`
    fi
}

stop_container() {
    container_name=$1

    # Arrêter le conteneur Docker s'il est en cours d'exécution
    if docker ps -a --format '{{.Names}}' | grep -q $container_name; then
        docker stop $container_name > /dev/null 2>&1 || true
        if ! docker inspect -f '{{.State.Running}}' $container_name > /dev/null 2>&1; then
            echo "Could not stop Docker container $container_name"
        else
            echo "Docker container $container_name isn't running anymore"
        fi
    else
        echo "Docker container $container_name doesn't exist"
    fi
}

clear_resources() {
    container_name=$1
    # Arrêter le serveur, l'application et le conteneur
    stop $container_name

    # Supprimer le conteneur Docker s'il existe
    if docker ps -a --format '{{.Names}}' | grep -q $container_name; then
        docker rm -f $container_name > /dev/null 2>&1 || true
        if docker ps -a --format '{{.Names}}' | grep -q $container_name; then
            echo "Could not delete Docker container $container_name"
        else
            echo "Docker container $container_name successfully deleted"
        fi
    fi

    # Supprimer l'image Docker s'il existe (l'image a le même nom que le conteneur)
    if docker images --format '{{.Repository}}:{{.Tag}}' | grep -q $container_name; then
        docker rmi -f $container_name > /dev/null 2>&1 || true
        if docker images --format '{{.Repository}}:{{.Tag}}' | grep -q $container_name; then
            echo "Could not delete Docker image $container_name"
        else
            echo "Docker image $container_name successfully deleted"
        fi
    else
        echo "Docker image $container_name doesn't exist"
    fi
}

# Main script

if [ $# -lt 1 ]; then
    echo "Error: No command provided."
    show_help
    exit 1
fi

command=$1
shift

case $command in
    "-dl" | "--download")
        if [ $# -gt 0 ]; then
            echo "Error: To many arguments."
            show_help
            exit 1
        else
            download_ollama
        fi
        ;;
    "-c" | "--create")
        if [ $# -lt 2 ]; then
            echo "Error: No model name and/or model specified for creation."
            show_help
            exit 1
        elif [ $# -gt 2 ]; then
            echo "Error: To many arguments."
            show_help
            exit 1
        else
            create_model $1 $2
        fi
        ;;
    "-r" | "--run")
        if [ $# -lt 1 ]; then
            echo "Error: No model specified to run."
            show_help
            exit 1
        elif [ $# -gt 1 ]; then
            echo "Error: To many arguments."
            show_help
            exit 1
        else
            run_model $1        
        fi
        ;;
    "-R" | "--run_app")
        if [ $# -lt 2 ]; then
            echo "Error: No model name and/or model specified for creation."
            show_help
            exit 1
        elif [ $# -gt 2 ]; then
            echo "Error: To many arguments."
            show_help
            exit 1
        else
            run_app $1 $2
        fi
        ;;
    "-do" | "--dockerize")
        if [ $# -lt 1 ]; then
            echo "Error: No model specified for dockerization."
            show_help
            exit 1
        elif [ $# -gt 1 ]; then
            echo "Error: To many arguments."
            show_help
            exit 1
        else
            dockerize_model $1
        fi
        ;;
    "-s" | "--stop")
        if [ $# -lt 1 ]; then
            stop
        elif [ $# -e 1 ]; then
            stop_container $1
        else
            echo "Error: To many arguments."
            show_help
            exit 1
        fi
        ;;
    "-cl" | "--clear")
        if [ $# -lt 1 ]; then
            echo "Error: No model specified."
            show_help
            exit 1
        elif [ $# -gt 1 ]; then
            echo "Error: To many arguments."
            show_help
            exit 1
        else
            clear_resources $1
        fi
        ;;
    "-h" | "--help")
        if [ $# -gt 0 ]; then
            echo "Error: To many arguments."
            show_help
            exit 1
        else
            show_help
        fi
        ;;
    *)
        echo "./pfee_llm.sh" requires at least 1 argument.
        echo "See './pfee_llm.sh --help'."
        echo ""
        echo "Usage: ./pfee_llm.sh [COMMAND] [ARGS...]"
        ;;
esac
