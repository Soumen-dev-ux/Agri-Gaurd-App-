import { GoogleGenerativeAI } from '@google/generative-ai';
import dotenv from 'dotenv';
dotenv.config();

const genAI = new GoogleGenerativeAI(process.env.GEMINI_API_KEY || '');

export const analyzeCropImage = async (mimeType: string, imageBuffer: Buffer): Promise<any> => {
  const model = genAI.getGenerativeModel({ model: 'gemini-2.5-flash' });

  const prompt = `
    You are an expert agricultural AI. 
    Analyze this crop image and provide a diagnosis in valid JSON format ONLY. 
    The JSON must have the following keys:
    - "crop_name": (string) the name of the crop shown
    - "detected_disease": (string) the name of the disease (or "None" if healthy)
    - "confidence_score": (number) your confidence from 0 to 1
    - "remedy_steps": (array of strings) steps to treat it (or preventative tips if healthy).
    Do not wrap the output in markdown blocks like \`\`\`json, just return raw JSON text.
  `;

  const imagePart = {
    inlineData: {
      data: imageBuffer.toString('base64'),
      mimeType
    }
  };

  try {
    const result = await model.generateContent([prompt, imagePart]);
    const responseText = result.response.text();
    // Use regex to strip any possible markdown formatting
    const cleanJson = responseText.replace(/```json\n?|```/g, '').trim();
    return JSON.parse(cleanJson);
  } catch (error) {
    console.error("Gemini API Error:", error);
    throw new Error("Failed to analyze image with AI");
  }
};
