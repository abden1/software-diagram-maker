from flask import Flask, request, jsonify, send_file
from flask_cors import CORS
from llama_cpp import Llama
import requests
import os
import json
from pathlib import Path
import ctypes

# Disable Playwright renderer - use frontend Mermaid.js instead
# Playwright is causing timeouts on Windows
RENDERER_AVAILABLE = False
print("ℹ️  Using frontend-only rendering (Mermaid.js)")
print("   This is faster and more reliable!")

app = Flask(__name__)
CORS(app)

# Initialize local diagram renderer if available
if RENDERER_AVAILABLE:
    try:
        renderer = DiagramRenderer(output_dir="diagrams")
        print("✅ Renderer initialized")
    except Exception as e:
        RENDERER_AVAILABLE = False
        print(f"❌ Renderer initialization failed: {e}")
        renderer = None
else:
    renderer = None

def get_short_path_name(long_name):
    """Convert long path to short (8.3) format to avoid Unicode issues"""
    output_buf_size = 0
    while True:
        output_buf = ctypes.create_unicode_buffer(output_buf_size)
        needed = ctypes.windll.kernel32.GetShortPathNameW(long_name, output_buf, output_buf_size)
        if output_buf_size >= needed:
            return output_buf.value
        else:
            output_buf_size = needed

# Configuration
MODEL_PATH = r"C:\Users\abdal\OneDrive\المستندات\pppjjdiagram\models\Qwen2.5-7B-Instruct-Q4_K_M.gguf"
print(f"Model path: {MODEL_PATH}")
print(f"Model exists: {Path(MODEL_PATH).exists()}")
MERMAID_API_KEY = "b63cb5fd-6efb-4fb4-a693-78cca00278eb.e6f4327cdfeba4b746272628cccc843322ab0029b31d956ca601ca6cc6c4ae7d718e4add9e671385107cf3d6891eeb364f69202680f0c1d7238723700cb02369fb4e0d002dfa638df321a2473072b3a056beb2bbefdb319d1d97c27c19cf4620beb1731c91f54d087a9b4eb748453a2bbecea87e3d1dbf4e7105ea87a03621ebbbebc876338a5cfc90aaa4773183ec39ab60603d5b5f059f1a4365e6d3449e5c333c21f6b83dbd49c9319755b64de3043ad638ddd25bc8217e330028e52b9b1886634c77f8b4590ab4a86bcc592ab1260fa5c0dd73ad1a56301a9b464549cdc95d63ad400066a2c2aab7e211595974a4ea0983aedae3da4955e9bd35a9beafbe"
MERMAID_API_BASE = "https://api.mermaidchart.com/v1"

# Initialize the model
print("Loading AI model... (this may take 30-60 seconds)")
llm = Llama(
    model_path=MODEL_PATH,
    n_ctx=4096,
    n_threads=8,
    n_gpu_layers=0,  # Set to 35+ if you have a GPU with enough VRAM
    verbose=False
)
print("✅ Model loaded successfully!")

def generate_mermaid_code(input_text):
    """Generate Mermaid diagram code from input text using the AI model"""
    
    prompt = f"""You are a Mermaid diagram expert. Generate valid Mermaid code for the following description.
Output ONLY the Mermaid code, starting directly with the diagram type (graph, sequenceDiagram, etc).
Do NOT include markdown code blocks or explanations.

Description: {input_text}

Mermaid code:
"""

    print(f"   Calling AI model with prompt length: {len(prompt)}")
    
    try:
        response = llm(
            prompt,
            max_tokens=2048,
            temperature=0.7,
            top_p=0.9,
            stop=["\n\n", "Description:", "User:"],  # Changed stop sequences
            echo=False
        )
        
        print(f"   AI response type: {type(response)}")
        print(f"   AI response keys: {response.keys() if isinstance(response, dict) else 'Not a dict'}")
        
        if 'choices' in response and len(response['choices']) > 0:
            # Debug: Print full choice structure
            choice = response['choices'][0]
            print(f"   Choice keys: {choice.keys()}")
            print(f"   Choice text field: '{choice.get('text', 'NO TEXT KEY')}'")
            
            # Try to get text from the choice
            mermaid_code = choice.get('text', '').strip()
            
            print(f"   Generated code length: {len(mermaid_code)}")
            if mermaid_code:
                print(f"   First 100 chars: {mermaid_code[:100]}")
            else:
                print(f"   ⚠️ Text is empty! Full choice: {choice}")
        else:
            print(f"   ❌ No choices in response!")
            print(f"   Full response: {response}")
            mermaid_code = ""
        
        # Clean up the output - remove markdown code blocks and junk
        original_code = mermaid_code
        
        # Remove markdown code blocks but preserve diagram type
        if mermaid_code.startswith("```"):
            lines = mermaid_code.split('\n')
            first_line = lines[0]
            
            # Check if diagram type is on same line as backticks: ```sequenceDiagram
            if len(first_line) > 3:
                diagram_type = first_line[3:].strip()  # Remove ``` prefix
                
                # Skip if it's just "mermaid" (markdown language hint, not diagram type)
                if diagram_type.lower() == "mermaid":
                    # Skip this line, diagram type is on next line
                    mermaid_code = '\n'.join(lines[1:])
                else:
                    # Valid diagram type on same line (sequenceDiagram, graph, etc)
                    rest_of_code = '\n'.join(lines[1:])
                    mermaid_code = diagram_type + '\n' + rest_of_code if rest_of_code else diagram_type
            else:
                # Backticks on separate line, just skip it
                mermaid_code = '\n'.join(lines[1:])
        
        # Remove trailing backticks
        if "```" in mermaid_code:
            mermaid_code = mermaid_code.split("```")[0]
        
        # Remove any text after common prompt artifacts
        for artifact in ["Human:", "Description:", "User:", "Assistant:", "Input:"]:
            if artifact in mermaid_code:
                mermaid_code = mermaid_code.split(artifact)[0]
        
        mermaid_code = mermaid_code.strip()
        
        print(f"   ✅ Final cleaned code length: {len(mermaid_code)}")
        if mermaid_code:
            first_line = mermaid_code.split('\n')[0] if '\n' in mermaid_code else mermaid_code[:50]
            print(f"   ✅ First line: {first_line}")
        else:
            print(f"   ⚠️ Cleaned code is EMPTY!")
        
        return mermaid_code
        
    except Exception as e:
        print(f"   ❌ AI generation error: {str(e)}")
        import traceback
        traceback.print_exc()
        return ""

def create_mermaid_diagram(mermaid_code, theme="default"):
    """Create a diagram using LOCAL renderer (optional - frontend can also render)"""
    
    if not RENDERER_AVAILABLE or not renderer:
        return {
            "success": False,
            "error": "Renderer not available - frontend will render with Mermaid.js",
            "frontend_render": True
        }
    
    try:
        print("   Attempting Playwright render...")
        # Render to PNG using Playwright  
        png_bytes, png_path = renderer.render_to_png(mermaid_code, theme=theme)
        
        # Also create SVG version
        svg_content, svg_path = renderer.render_to_svg(mermaid_code, theme=theme)
        
        # Get filename for URL
        filename = Path(png_path).name
        
        return {
            "success": True,
            "png_url": f"/api/diagram/{filename}",
            "svg_url": f"/api/diagram/{Path(svg_path).name}",
            "png_path": png_path,
            "svg_path": svg_path,
            "message": "Diagram rendered locally with Playwright!"
        }
    
    except Exception as e:
        print(f"   ❌ Playwright render failed: {str(e)}")
        return {
            "success": False,
            "error": str(e),
            "frontend_render": True
        }

@app.route('/api/health', methods=['GET'])
def health_check():
    """Health check endpoint"""
    return jsonify({
        "status": "healthy", 
        "model": "Qwen2.5-7B-Instruct",
        "port": 5555,
        "renderer": "Frontend Mermaid.js (fast & reliable)"
    })

@app.route('/api/generate', methods=['POST'])
def generate_diagram():
    """Generate Mermaid code and create diagram"""
    
    try:
        data = request.get_json()
        input_text = data.get('text', '')
        
        if not input_text:
            return jsonify({"error": "No input text provided"}), 400
        
        # Step 1: Generate Mermaid code using AI
        print(f"Generating Mermaid code for input: {input_text[:100]}...")
        mermaid_code = generate_mermaid_code(input_text)
        print(f"Generated Mermaid code: {mermaid_code[:100]}...")
        
        # Step 2: Create diagram using MermaidChart API
        create_diagram = data.get('create_diagram', True)
        
        result = {
            "mermaid_code": mermaid_code,
            "success": True
        }
        
        if create_diagram and mermaid_code:
            if RENDERER_AVAILABLE:
                print("   Attempting backend render (Playwright)...")
                try:
                    diagram_result = create_mermaid_diagram(mermaid_code)
                    result["diagram"] = diagram_result
                    if diagram_result.get('success'):
                        print(f"   ✅ Backend render success: {diagram_result.get('png_url')}")
                    else:
                        print(f"   ⚠️  Backend render failed, frontend will render")
                except Exception as e:
                    print(f"   ❌ Render error: {str(e)}")
                    result["diagram"] = {"error": str(e), "success": False, "frontend_render": True}
            else:
                print("   ℹ️  Using frontend-only rendering (Mermaid.js)")
                result["diagram"] = {"frontend_render": True}
        
        return jsonify(result)
    
    except Exception as e:
        print(f"Error: {str(e)}")
        return jsonify({"error": str(e), "success": False}), 500

@app.route('/api/mermaid-to-diagram', methods=['POST'])
def mermaid_to_diagram():
    """Convert Mermaid code directly to diagram"""
    
    try:
        data = request.get_json()
        mermaid_code = data.get('code', '')
        
        if not mermaid_code:
            return jsonify({"error": "No Mermaid code provided"}), 400
        
        diagram_result = create_mermaid_diagram(mermaid_code)
        
        return jsonify({
            "diagram": diagram_result,
            "success": True
        })
    
    except Exception as e:
        return jsonify({"error": str(e), "success": False}), 500

@app.route('/api/diagram/<filename>', methods=['GET'])
def serve_diagram(filename):
    """Serve generated diagram files (PNG/SVG)"""
    try:
        diagram_path = Path("diagrams") / filename
        if not diagram_path.exists():
            return jsonify({"error": "Diagram not found"}), 404
        
        # Determine mimetype
        if filename.endswith('.svg'):
            mimetype = 'image/svg+xml'
        elif filename.endswith('.png'):
            mimetype = 'image/png'
        else:
            mimetype = 'application/octet-stream'
        
        return send_file(diagram_path, mimetype=mimetype)
    
    except Exception as e:
        return jsonify({"error": str(e)}), 500

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5555)
