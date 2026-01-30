import { Router, Request, Response } from 'express';
import multer from 'multer';
import path from 'path';
import { voiceService } from '../services/voice.service.js';
import { z } from 'zod';

const router = Router();

// Configure multer for audio file uploads
const storage = multer.diskStorage({
  destination: (_req, _file, cb) => {
    cb(null, 'uploads/audio/');
  },
  filename: (_req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1e9);
    cb(null, 'audio-' + uniqueSuffix + path.extname(file.originalname));
  },
});

const upload = multer({
  storage: storage,
  limits: {
    fileSize: 25 * 1024 * 1024, // 25MB limit (Whisper's max)
  },
  fileFilter: (_req, file, cb) => {
    if (voiceService.validateAudioFormat(file.originalname)) {
      cb(null, true);
    } else {
      cb(new Error('Invalid audio format. Supported: mp3, mp4, mpeg, mpga, m4a, wav, webm'));
    }
  },
});

// Validation schemas
const transcribeQuerySchema = z.object({
  language: z.string().optional(),
});

const ttsBodySchema = z.object({
  text: z.string().min(1).max(4096),
  voice: z.enum(['alloy', 'echo', 'fable', 'onyx', 'nova', 'shimmer']).optional(),
});

/**
 * POST /api/voice/transcribe
 * Upload audio file and get transcription
 */
router.post('/transcribe', upload.single('audio'), async (req: Request, res: Response) => {
  const file = req.file as Express.Multer.File | undefined;
  
  try {
    if (!file) {
      return res.status(400).json({ error: 'No audio file provided' });
    }

    const queryValidation = transcribeQuerySchema.safeParse(req.query);
    if (!queryValidation.success) {
      if (file) await voiceService.cleanupAudioFile(file.path);
      return res.status(400).json({ error: 'Invalid query parameters', details: queryValidation.error });
    }

    const { language } = queryValidation.data;

    // Transcribe the audio
    const transcription = await voiceService.transcribeAudio(file.path, language);

    // Clean up the uploaded file
    await voiceService.cleanupAudioFile(file.path);

    return res.json({
      success: true,
      transcription,
      language: language || 'auto-detected',
    });
  } catch (error) {
    // Clean up file if it exists
    if (file) {
      await voiceService.cleanupAudioFile(file.path);
    }

    console.error('Transcription error:', error);
    return res.status(500).json({
      error: 'Failed to transcribe audio',
      message: error instanceof Error ? error.message : 'Unknown error',
    });
  }
});

/**
 * POST /api/voice/tts
 * Convert text to speech (optional feature)
 */
router.post('/tts', async (req: Request, res: Response) => {
  try {
    // Validate request body
    const bodyValidation = ttsBodySchema.safeParse(req.body);
    if (!bodyValidation.success) {
      return res.status(400).json({ error: 'Invalid request body', details: bodyValidation.error });
    }

    const { text, voice = 'alloy' } = bodyValidation.data;

    // Generate unique filename
    const filename = `tts-${Date.now()}.mp3`;
    const outputPath = path.join('uploads/audio/', filename);

    // Generate speech
    const audioPath = await voiceService.textToSpeech(text, voice, outputPath);

    // Send the audio file
    return res.sendFile(path.resolve(audioPath), (err) => {
      if (err) {
        console.error('Error sending audio file:', err);
      }
      // Clean up after sending
      voiceService.cleanupAudioFile(audioPath);
    });
  } catch (error) {
    console.error('TTS error:', error);
    res.status(500).json({
      error: 'Failed to generate speech',
      message: error instanceof Error ? error.message : 'Unknown error',
    });
  }
});

/**
 * GET /api/voice/health
 * Health check for voice service
 */
router.get('/health', (_req: Request, res: Response) => {
  const hasApiKey = !!process.env.OPENAI_API_KEY;
  return res.json({
    status: hasApiKey ? 'healthy' : 'missing_api_key',
    service: 'voice',
    features: {
      stt: hasApiKey,
      tts: hasApiKey,
    },
  });
});

export default router;
