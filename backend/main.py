import asyncio
import os
from typing import Optional
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from dotenv import load_dotenv
from agents import Agent, Runner, function_tool, set_tracing_disabled
from agents.extensions.models.litellm_model import LitellmModel

# Load environment variables
load_dotenv()

# Disable tracing for production
set_tracing_disabled(disabled=True)

# Configuration
MODEL = os.getenv('GEMINI_MODEL', 'gemini/gemini-2.0-flash')
GEMINI_API_KEY = os.environ.get('GEMINI_API_KEY')

if not GEMINI_API_KEY:
    raise ValueError("GEMINI_API_KEY environment variable is not set")

# Initialize FastAPI app
app = FastAPI(
    title="AI Math Tutor API",
    description="Backend API for AI Math Tutor powered by Gemini",
    version="1.0.0"
)

# CORS configuration
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Configure appropriately for production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# Define function tools for the AI agent
@function_tool
def add(x: int, y: int) -> int:
    """Add two numbers together"""
    return x + y


@function_tool
def multiply(x: int, y: int) -> int:
    """Multiply two numbers together"""
    return x * y


@function_tool
def subtract(x: int, y: int) -> int:
    """Subtract y from x"""
    return x - y


@function_tool
def divide(x: float, y: float) -> float:
    """Divide x by y"""
    if y == 0:
        raise ValueError("Cannot divide by zero")
    return x / y


# Request/Response models
class ChatRequest(BaseModel):
    message: str
    session_id: Optional[str] = None


class ChatResponse(BaseModel):
    response: str
    session_id: Optional[str] = None


class HealthResponse(BaseModel):
    status: str
    model: str
    api_configured: bool


# Health check endpoint
@app.get("/health", response_model=HealthResponse)
async def health_check():
    """Health check endpoint for load balancer"""
    return HealthResponse(
        status="healthy",
        model=MODEL,
        api_configured=bool(GEMINI_API_KEY)
    )


# Main chat endpoint
@app.post("/api/chat", response_model=ChatResponse)
async def chat(request: ChatRequest):
    """
    Process chat messages using the AI Math Tutor agent
    """
    try:
        # Create the math tutor agent
        math_tutor_agent = Agent(
            name="Math Tutor",
            instructions="""You are a helpful math tutor. Your job is to:
1. Help users solve math problems step by step
2. Use the available tools (add, multiply, subtract, divide) to perform calculations
3. Explain your reasoning clearly
4. Provide educational context when helpful
5. Be encouraging and patient

When solving problems:
- Break down complex problems into smaller steps
- Use the appropriate tools for calculations
- Show your work
- Verify your answers make sense
""",
            model=LitellmModel(model=MODEL, api_key=GEMINI_API_KEY),
            tools=[add, multiply, subtract, divide]
        )

        # Run the agent with the user's message
        result = await Runner.run(math_tutor_agent, request.message)

        return ChatResponse(
            response=result.final_output,
            session_id=request.session_id
        )

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"Error processing request: {str(e)}"
        )


# Root endpoint
@app.get("/")
async def root():
    """Root endpoint"""
    return {
        "message": "AI Math Tutor API",
        "version": "1.0.0",
        "docs": "/docs"
    }


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8000,
        reload=True
    )
