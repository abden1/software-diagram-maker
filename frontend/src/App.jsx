import React, { useState, useEffect, useRef } from 'react';
import axios from 'axios';
import mermaid from 'mermaid';
import { FileText, Sparkles, Download, Copy, Check, Loader2, AlertCircle } from 'lucide-react';

// Backend API URL - always use localhost:5555
const API_BASE = 'http://localhost:5555/api';

function App() {
  const [inputText, setInputText] = useState('');
  const [mermaidCode, setMermaidCode] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [copied, setCopied] = useState(false);
  const [diagramUrl, setDiagramUrl] = useState('');
  const mermaidRef = useRef(null);

  useEffect(() => {
    mermaid.initialize({
      startOnLoad: true,
      theme: 'default',
      securityLevel: 'loose',
    });
  }, []);

  useEffect(() => {
    if (mermaidCode && mermaidRef.current) {
      renderDiagram();
    }
  }, [mermaidCode]);

  const renderDiagram = async () => {
    try {
      const element = mermaidRef.current;
      if (!element) return;
      
      element.innerHTML = mermaidCode;
      element.removeAttribute('data-processed');
      
      await mermaid.run({
        nodes: [element],
      });
    } catch (err) {
      console.error('Mermaid rendering error:', err);
      setError('Failed to render diagram. Please check the Mermaid code syntax.');
    }
  };

  const handleGenerate = async () => {
    if (!inputText.trim()) {
      setError('Please enter some text to generate a diagram');
      return;
    }

    setLoading(true);
    setError('');
    setMermaidCode('');
    setDiagramUrl('');

    try {
      console.log('Sending request to backend...');
      
      const response = await axios.post(`${API_BASE}/generate`, {
        text: inputText,
        create_diagram: true
      }, {
        timeout: 60000 // 60 second timeout for AI generation
      });

      console.log('Response received:', response.data);

      if (response.data.success && response.data.mermaid_code) {
        // Set the Mermaid code
        setMermaidCode(response.data.mermaid_code);
        console.log('Mermaid code set:', response.data.mermaid_code.substring(0, 100));
        
        // Handle diagram URL from local renderer
        if (response.data.diagram && response.data.diagram.png_url) {
          const pngUrl = `http://localhost:5555${response.data.diagram.png_url}`;
          setDiagramUrl(pngUrl);
          console.log('Diagram URL set:', pngUrl);
        }
      } else {
        setError(response.data.error || 'Failed to generate diagram - no Mermaid code returned');
        console.error('Generation failed:', response.data);
      }
    } catch (err) {
      console.error('Request error:', err);
      const errorMsg = err.response?.data?.error 
        || err.message 
        || 'Failed to connect to backend. Make sure it is running on port 5000.';
      setError(errorMsg);
    } finally {
      setLoading(false);
    }
  };

  const handleCopyCode = () => {
    navigator.clipboard.writeText(mermaidCode);
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  };

  const handleDownloadSVG = async () => {
    try {
      const svg = mermaidRef.current?.querySelector('svg');
      if (!svg) return;

      const svgData = new XMLSerializer().serializeToString(svg);
      const blob = new Blob([svgData], { type: 'image/svg+xml' });
      const url = URL.createObjectURL(blob);
      
      const link = document.createElement('a');
      link.href = url;
      link.download = 'diagram.svg';
      link.click();
      
      URL.revokeObjectURL(url);
    } catch (err) {
      console.error('Download error:', err);
      setError('Failed to download diagram');
    }
  };

  const handleDownloadPNG = async () => {
    try {
      const svg = mermaidRef.current?.querySelector('svg');
      if (!svg) {
        console.error('No SVG found');
        return;
      }

      // Clone the SVG to avoid modifying the original
      const clonedSvg = svg.cloneNode(true);
      
      // Get dimensions
      const bbox = svg.getBBox();
      const width = bbox.width || 800;
      const height = bbox.height || 600;
      
      // Set proper SVG attributes for standalone rendering
      clonedSvg.setAttribute('width', width);
      clonedSvg.setAttribute('height', height);
      clonedSvg.setAttribute('viewBox', `${bbox.x} ${bbox.y} ${width} ${height}`);
      clonedSvg.setAttribute('xmlns', 'http://www.w3.org/2000/svg');
      
      // Serialize SVG to string
      const svgData = new XMLSerializer().serializeToString(clonedSvg);
      
      // Create canvas
      const canvas = document.createElement('canvas');
      const ctx = canvas.getContext('2d');
      
      // Set canvas size (2x for better quality)
      const scale = 2;
      canvas.width = width * scale;
      canvas.height = height * scale;
      
      // Create image from SVG data URL (avoids CORS issues)
      const img = new Image();
      
      img.onload = () => {
        // Fill white background
        ctx.fillStyle = 'white';
        ctx.fillRect(0, 0, canvas.width, canvas.height);
        
        // Draw SVG image scaled
        ctx.scale(scale, scale);
        ctx.drawImage(img, 0, 0);
        
        // Convert to PNG and download
        canvas.toBlob((blob) => {
          if (blob) {
            const pngUrl = URL.createObjectURL(blob);
            const link = document.createElement('a');
            link.href = pngUrl;
            link.download = 'mermaid-diagram.png';
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
            URL.revokeObjectURL(pngUrl);
          }
        }, 'image/png');
      };
      
      img.onerror = (e) => {
        console.error('Image load error:', e);
        setError('Failed to convert diagram to PNG');
      };
      
      // Use data URL instead of blob URL to avoid CORS
      const svgDataUrl = 'data:image/svg+xml;base64,' + btoa(unescape(encodeURIComponent(svgData)));
      img.src = svgDataUrl;
      
    } catch (err) {
      console.error('PNG Download error:', err);
      setError('Failed to download PNG: ' + err.message);
    }
  };

  const examplePrompts = [
    "Create a flowchart for a user login process with authentication",
    "Draw a sequence diagram for an API request-response cycle",
    "Make a class diagram for an e-commerce system with products, orders, and customers"
  ];

  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 via-white to-purple-50">
      {/* Header */}
      <header className="bg-white shadow-sm border-b border-gray-200">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-6">
          <div className="flex items-center gap-3">
            <div className="p-2 bg-gradient-to-br from-blue-500 to-purple-600 rounded-lg">
              <Sparkles className="w-6 h-6 text-white" />
            </div>
            <div>
              <h1 className="text-3xl font-bold text-gray-900">AI Mermaid Diagram Generator</h1>
              <p className="text-sm text-gray-600 mt-1">Convert text to beautiful diagrams using AI</p>
            </div>
          </div>
        </div>
      </header>

      {/* Main Content */}
      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
          {/* Input Section */}
          <div className="space-y-6">
            <div className="bg-white rounded-xl shadow-lg p-6 border border-gray-200">
              <div className="flex items-center gap-2 mb-4">
                <FileText className="w-5 h-5 text-blue-600" />
                <h2 className="text-xl font-semibold text-gray-900">Input Text</h2>
              </div>
              
              <textarea
                className="w-full h-64 p-4 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-transparent resize-none font-mono text-sm"
                placeholder="Enter your description, script, or document here...&#10;&#10;Example:&#10;Create a flowchart showing the steps of online shopping:&#10;1. Browse products&#10;2. Add to cart&#10;3. Checkout&#10;4. Payment&#10;5. Order confirmation"
                value={inputText}
                onChange={(e) => setInputText(e.target.value)}
              />

              <button
                onClick={handleGenerate}
                disabled={loading || !inputText.trim()}
                className="w-full mt-4 px-6 py-3 bg-gradient-to-r from-blue-600 to-purple-600 text-white font-semibold rounded-lg hover:from-blue-700 hover:to-purple-700 disabled:opacity-50 disabled:cursor-not-allowed transition-all duration-200 flex items-center justify-center gap-2 shadow-md hover:shadow-lg"
              >
                {loading ? (
                  <>
                    <Loader2 className="w-5 h-5 animate-spin" />
                    Generating...
                  </>
                ) : (
                  <>
                    <Sparkles className="w-5 h-5" />
                    Generate Diagram
                  </>
                )}
              </button>
            </div>

            {/* Example Prompts */}
            <div className="bg-white rounded-xl shadow-lg p-6 border border-gray-200">
              <h3 className="text-lg font-semibold text-gray-900 mb-3">Example Prompts</h3>
              <div className="space-y-2">
                {examplePrompts.map((prompt, index) => (
                  <button
                    key={index}
                    onClick={() => setInputText(prompt)}
                    className="w-full text-left p-3 text-sm text-gray-700 bg-gray-50 hover:bg-blue-50 rounded-lg transition-colors duration-200 border border-gray-200 hover:border-blue-300"
                  >
                    {prompt}
                  </button>
                ))}
              </div>
            </div>
          </div>

          {/* Output Section */}
          <div className="space-y-6">
            {/* Mermaid Code */}
            {mermaidCode && (
              <div className="bg-white rounded-xl shadow-lg p-6 border border-gray-200">
                <div className="flex items-center justify-between mb-4">
                  <h2 className="text-xl font-semibold text-gray-900">Mermaid Code</h2>
                  <button
                    onClick={handleCopyCode}
                    className="px-4 py-2 text-sm bg-gray-100 hover:bg-gray-200 text-gray-700 rounded-lg transition-colors duration-200 flex items-center gap-2"
                  >
                    {copied ? (
                      <>
                        <Check className="w-4 h-4 text-green-600" />
                        Copied!
                      </>
                    ) : (
                      <>
                        <Copy className="w-4 h-4" />
                        Copy
                      </>
                    )}
                  </button>
                </div>
                
                <pre className="bg-gray-50 p-4 rounded-lg overflow-x-auto text-sm font-mono border border-gray-200">
                  <code className="text-gray-800">{mermaidCode}</code>
                </pre>
              </div>
            )}

            {/* Diagram Preview */}
            {mermaidCode && (
              <div className="bg-white rounded-xl shadow-lg p-6 border border-gray-200">
                <div className="flex items-center justify-between mb-4">
                  <h2 className="text-xl font-semibold text-gray-900">Diagram Preview</h2>
                  <div className="flex gap-2">
                    <button
                      onClick={handleDownloadPNG}
                      className="px-4 py-2 text-sm bg-green-600 hover:bg-green-700 text-white rounded-lg transition-colors duration-200 flex items-center gap-2"
                    >
                      <Download className="w-4 h-4" />
                      Download PNG
                    </button>
                    <button
                      onClick={handleDownloadSVG}
                      className="px-4 py-2 text-sm bg-blue-600 hover:bg-blue-700 text-white rounded-lg transition-colors duration-200 flex items-center gap-2"
                    >
                      <Download className="w-4 h-4" />
                      Download SVG
                    </button>
                  </div>
                </div>
                
                <div className="bg-gray-50 p-6 rounded-lg border border-gray-200 overflow-x-auto">
                  <div ref={mermaidRef} className="mermaid flex justify-center items-center min-h-[200px]">
                    {mermaidCode}
                  </div>
                </div>

                {diagramUrl && (
                  <div className="mt-4 space-y-3">
                    <div className="p-3 bg-green-50 border border-green-200 rounded-lg">
                      <p className="text-sm text-green-800 font-semibold">
                        ✅ Diagram rendered locally! (No external API needed)
                      </p>
                    </div>
                    <div className="bg-white border-2 border-gray-300 rounded-lg p-4">
                      <p className="text-xs text-gray-500 mb-2 font-semibold">High-Resolution PNG:</p>
                      <img 
                        src={diagramUrl} 
                        alt="Generated Diagram" 
                        className="w-full h-auto rounded border border-gray-200"
                        onError={(e) => {
                          console.error('Image failed to load:', diagramUrl);
                          e.target.style.display = 'none';
                          setError('Failed to load diagram image from backend');
                        }}
                        onLoad={() => console.log('Image loaded successfully')}
                      />
                    </div>
                  </div>
                )}
              </div>
            )}

            {/* Error Message */}
            {error && (
              <div className="bg-red-50 border border-red-200 rounded-xl p-4 flex items-start gap-3">
                <AlertCircle className="w-5 h-5 text-red-600 flex-shrink-0 mt-0.5" />
                <div>
                  <h3 className="text-sm font-semibold text-red-900">Error</h3>
                  <p className="text-sm text-red-700 mt-1">{error}</p>
                </div>
              </div>
            )}

            {/* Empty State */}
            {!mermaidCode && !loading && !error && (
              <div className="bg-white rounded-xl shadow-lg p-12 border border-gray-200 text-center">
                <div className="inline-block p-4 bg-gray-100 rounded-full mb-4">
                  <Sparkles className="w-8 h-8 text-gray-400" />
                </div>
                <h3 className="text-lg font-semibold text-gray-900 mb-2">No Diagram Yet</h3>
                <p className="text-gray-600">Enter some text and click "Generate Diagram" to see the magic!</p>
              </div>
            )}
          </div>
        </div>
      </main>

      {/* Footer */}
      <footer className="mt-16 py-8 border-t border-gray-200 bg-white">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 text-center text-sm text-gray-600">
          <p>Powered by Qwen2.5-7B AI Model & Local Playwright Renderer</p>
        </div>
      </footer>
    </div>
  );
}

export default App;
