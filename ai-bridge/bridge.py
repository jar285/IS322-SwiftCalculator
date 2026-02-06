#!/usr/bin/env python3
"""
JRcalculator AI Bridge Server
Provides natural language math processing via Ollama.

Reference: M1 Silicon Intelligence Guide - Section 3.3
Model: llama3.2:3b (optimized for 8GB RAM)
"""

from flask import Flask, request, jsonify
from pydantic import BaseModel
from ollama import chat
import json
import re

app = Flask(__name__)

# Configuration
MODEL_NAME = "llama3.2:3b"
BRIDGE_PORT = 5001


class CalculationResult(BaseModel):
    """Structured output for math calculations."""
    expression: str
    result: float
    explanation: str


# System prompt for math parsing
MATH_SYSTEM_PROMPT = """You are a math assistant. Parse natural language math queries and return JSON.

Rules:
1. Extract the mathematical expression from the query
2. Calculate the result
3. Provide a brief explanation

Output format (JSON only, no markdown):
{
    "expression": "the math expression like 85 * 0.15",
    "result": the numeric result,
    "explanation": "brief explanation of what was calculated"
}

Examples:
- "What's 15% tip on $85?" -> {"expression": "85 * 0.15", "result": 12.75, "explanation": "15% of $85 is $12.75"}
- "Calculate 144 divided by 12" -> {"expression": "144 / 12", "result": 12, "explanation": "144 divided by 12 equals 12"}
- "What is 20% of 150?" -> {"expression": "150 * 0.20", "result": 30, "explanation": "20% of 150 is 30"}
"""


@app.route('/health', methods=['GET'])
def health_check():
    """Health check endpoint."""
    return jsonify({
        "status": "healthy",
        "model": MODEL_NAME,
        "version": "1.0.0"
    })


@app.route('/calculate', methods=['POST'])
def calculate():
    """
    Process natural language math query.
    
    Request body:
        {"query": "What's 15% tip on $85?"}
    
    Response:
        {
            "success": true,
            "expression": "85 * 0.15",
            "result": 12.75,
            "explanation": "15% of $85 is $12.75"
        }
    """
    try:
        data = request.get_json()
        query = data.get('query', '')
        
        if not query:
            return jsonify({
                "success": False,
                "error": "No query provided"
            }), 400
        
        # Call Ollama with structured output prompt
        response = chat(
            model=MODEL_NAME,
            messages=[
                {'role': 'system', 'content': MATH_SYSTEM_PROMPT},
                {'role': 'user', 'content': query}
            ]
        )
        
        content = response.message.content.strip()
        
        # Try to parse JSON from response
        try:
            # Handle potential markdown code blocks
            if '```' in content:
                json_match = re.search(r'```(?:json)?\s*(\{.*?\})\s*```', content, re.DOTALL)
                if json_match:
                    content = json_match.group(1)
            
            result_data = json.loads(content)
            
            return jsonify({
                "success": True,
                "expression": result_data.get("expression", ""),
                "result": float(result_data.get("result", 0)),
                "explanation": result_data.get("explanation", "")
            })
            
        except json.JSONDecodeError:
            # If JSON parsing fails, return the raw response
            return jsonify({
                "success": False,
                "error": "Could not parse math expression",
                "raw_response": content
            }), 422
            
    except Exception as e:
        return jsonify({
            "success": False,
            "error": str(e)
        }), 500


@app.route('/explain', methods=['POST'])
def explain():
    """
    Get explanation for a calculation.
    
    Request body:
        {"expression": "85 * 0.15", "result": 12.75}
    
    Response:
        {"explanation": "Detailed explanation..."}
    """
    try:
        data = request.get_json()
        expression = data.get('expression', '')
        result = data.get('result', '')
        
        prompt = f"Explain this calculation in simple terms: {expression} = {result}"
        
        response = chat(
            model=MODEL_NAME,
            messages=[
                {'role': 'user', 'content': prompt}
            ]
        )
        
        return jsonify({
            "success": True,
            "explanation": response.message.content.strip()
        })
        
    except Exception as e:
        return jsonify({
            "success": False,
            "error": str(e)
        }), 500


if __name__ == '__main__':
    print(f"🧮 JRcalculator AI Bridge starting on port {BRIDGE_PORT}")
    print(f"📦 Using model: {MODEL_NAME}")
    print(f"📖 Reference: M1 Silicon Intelligence Guide - Section 3.3")
    print("-" * 50)
    app.run(host='127.0.0.1', port=BRIDGE_PORT, debug=True)
