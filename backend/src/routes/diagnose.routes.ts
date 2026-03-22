import { Router } from 'express';
import { uploadMiddleware } from '../middlewares/upload';
import { diagnoseImage } from '../controllers/diagnose.controller';

const router = Router();

router.post('/diagnose', uploadMiddleware.single('image'), diagnoseImage);

export default router;
