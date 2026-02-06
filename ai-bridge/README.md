# JRcalculator AI Bridge

Python server that provides natural language math processing via Ollama.

## Prerequisites

Per the [M1 Silicon Intelligence Guide](../docs/M1-sillicon-guide.md):

```bash
# Install Ollama
brew install ollama
brew services start ollama

# Pull the model (optimized for 8GB RAM)
ollama pull llama3.2:3b
```

## Setup

```bash
cd ai-bridge

# Create virtual environment (optional but recommended)
python3 -m venv venv
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt
```

## Running

```bash
python bridge.py
```

The server starts on `http://127.0.0.1:5001`

## API Endpoints

### Health Check
```bash
curl http://localhost:5001/health
```

### Calculate
```bash
curl -X POST http://localhost:5001/calculate \
  -H "Content-Type: application/json" \
  -d '{"query": "What is 15% tip on $85?"}'
```

Response:
```json
{
    "success": true,
    "expression": "85 * 0.15",
    "result": 12.75,
    "explanation": "15% of $85 is $12.75"
}
```

### Explain
```bash
curl -X POST http://localhost:5001/explain \
  -H "Content-Type: application/json" \
  -d '{"expression": "144 / 12", "result": 12}'
```

## Supported Queries

- "What's 15% tip on $85?"
- "Calculate 144 divided by 12"
- "What is 20% of 150?"
- "Add 25 and 75"
- "Multiply 8 by 9"
