FROM python:3.12

WORKDIR /app

COPY requirements.txt .
COPY pfee_llm.sh .
COPY . .

RUN pip install --no-cache-dir -r requirements.txt
RUN chmod +x ./pfee_llm.sh

ENTRYPOINT ["./pfee_llm.sh", "-h"]
