import express from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import diagnoseRoutes from './routes/diagnose.routes';

dotenv.config();

const app = express();
const port = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// Routes
app.use('/api/v1', diagnoseRoutes);

app.get('/health', (req, res) => {
  res.status(200).json({ status: 'OK' });
});

app.listen(port, () => {
  console.log(`Server is running on port ${port}`);
});

export default app;
