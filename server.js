const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const rateLimit = require('express-rate-limit');
const { GoogleGenerativeAI } = require('@google/generative-ai');
const path = require('path');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3001;

// Initialize Gemini AI
const genAI = new GoogleGenerativeAI(process.env.GEMINI_API_KEY || 'AIzaSyDxgGwrWX2vdLW94yp9BD7yvCPtKWiA_p4');

// Middleware
app.use(helmet({
  contentSecurityPolicy: false,
}));
app.use(cors());
app.use(express.json({ limit: '10mb' }));
app.use(morgan('combined'));

// Rate limiting
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100 // limit each IP to 100 requests per windowMs
});
app.use('/api/', limiter);

// Serve static files from React app
app.use(express.static(path.join(__dirname, 'client/build')));

// API Routes
app.post('/api/generate-code', async (req, res) => {
  try {
    const { prompt, language = 'javascript', context = '' } = req.body;

    if (!prompt) {
      return res.status(400).json({ error: 'Prompt is required' });
    }

    const model = genAI.getGenerativeModel({ model: 'gemini-1.5-flash' });

    const enhancedPrompt = `
      You are an expert code assistant. Generate clean, well-commented, and efficient code.
      
      Programming Language: ${language}
      Context: ${context}
      
      User Request: ${prompt}
      
      Please provide:
      1. The complete code solution
      2. Brief explanation of the approach
      3. Any important notes or considerations
      
      Format your response with clear sections.
    `;

    const result = await model.generateContent(enhancedPrompt);
    const response = await result.response;
    const text = response.text();

    res.json({
      success: true,
      code: text,
      language: language,
      timestamp: new Date().toISOString()
    });

  } catch (error) {
    console.error('Error generating code:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to generate code',
      message: error.message
    });
  }
});

app.post('/api/explain-code', async (req, res) => {
  try {
    const { code, language = 'javascript' } = req.body;

    if (!code) {
      return res.status(400).json({ error: 'Code is required' });
    }

    const model = genAI.getGenerativeModel({ model: 'gemini-1.5-flash' });

    const prompt = `
      Please explain the following ${language} code in detail:
      
      \`\`\`${language}
      ${code}
      \`\`\`
      
      Provide:
      1. Overall purpose of the code
      2. Step-by-step explanation
      3. Key concepts used
      4. Potential improvements or best practices
    `;

    const result = await model.generateContent(prompt);
    const response = await result.response;
    const text = response.text();

    res.json({
      success: true,
      explanation: text,
      timestamp: new Date().toISOString()
    });

  } catch (error) {
    console.error('Error explaining code:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to explain code',
      message: error.message
    });
  }
});

app.post('/api/debug-code', async (req, res) => {
  try {
    const { code, error, language = 'javascript' } = req.body;

    if (!code) {
      return res.status(400).json({ error: 'Code is required' });
    }

    const model = genAI.getGenerativeModel({ model: 'gemini-1.5-flash' });

    const prompt = `
      Debug the following ${language} code:
      
      Code:
      \`\`\`${language}
      ${code}
      \`\`\`
      
      ${error ? `Error message: ${error}` : 'Check for potential issues'}
      
      Please provide:
      1. Identified issues
      2. Root cause analysis
      3. Fixed code
      4. Explanation of changes
    `;

    const result = await model.generateContent(prompt);
    const response = await result.response;
    const text = response.text();

    res.json({
      success: true,
      debugInfo: text,
      timestamp: new Date().toISOString()
    });

  } catch (error) {
    console.error('Error debugging code:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to debug code',
      message: error.message
    });
  }
});

app.post('/api/optimize-code', async (req, res) => {
  try {
    const { code, language = 'javascript', focus = 'performance' } = req.body;

    if (!code) {
      return res.status(400).json({ error: 'Code is required' });
    }

    const model = genAI.getGenerativeModel({ model: 'gemini-1.5-flash' });

    const prompt = `
      Optimize the following ${language} code for ${focus}:
      
      \`\`\`${language}
      ${code}
      \`\`\`
      
      Focus areas: ${focus} (performance, readability, maintainability, memory)
      
      Provide:
      1. Optimized code
      2. List of improvements made
      3. Performance impact explanation
      4. Best practices applied
    `;

    const result = await model.generateContent(prompt);
    const response = await result.response;
    const text = response.text();

    res.json({
      success: true,
      optimizedCode: text,
      timestamp: new Date().toISOString()
    });

  } catch (error) {
    console.error('Error optimizing code:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to optimize code',
      message: error.message
    });
  }
});

// Health check endpoint
app.get('/api/health', (req, res) => {
  res.json({
    status: 'healthy',
    timestamp: new Date().toISOString(),
    service: 'AI Code Assistant API'
  });
});

// The "catchall" handler: for any request that doesn't
// match one above, send back React's index.html file.
app.get('*', (req, res) => {
  res.sendFile(path.join(__dirname, 'client/build', 'index.html'));
});

app.listen(PORT, () => {
  console.log(`Server is running on port ${PORT}`);
  console.log(`API Key configured: ${process.env.GEMINI_API_KEY ? 'Yes' : 'Using default'}`);
});