import { Request, Response } from 'express';
import { analyzeCropImage } from '../services/ai.service';
import { prisma } from '../services/db.service';

export const diagnoseImage = async (req: Request, res: Response): Promise<void> => {
  try {
    if (!req.file) {
      res.status(400).json({ error: 'No image file provided' });
      return;
    }

    const { mimetype, buffer } = req.file;

    // 1. Process image with Gemini API
    const aiResult = await analyzeCropImage(mimetype, buffer);

    // 2. Save result to Database
    const userId = req.body.userId || 'anonymous';
    
    const historyRecord = await prisma.diagnosisHistory.create({
      data: {
        userId,
        cropName: aiResult.crop_name,
        detectedDisease: aiResult.detected_disease,
        confidenceScore: aiResult.confidence_score,
        remedySteps: aiResult.remedy_steps,
      }
    });

    // 3. Return JSON diagnosis
    res.status(200).json({
      success: true,
      data: {
        id: historyRecord.id,
        ...aiResult
      }
    });
  } catch (error: any) {
    console.error('Error diagnosing image:', error);
    res.status(500).json({ error: error.message || 'Internal Server Error' });
  }
};
