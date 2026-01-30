import OpenAI from 'openai';
import fs from 'fs';
import path from 'path';

export class VoiceService {
  private openai: OpenAI;

  constructor() {
    const apiKey = process.env.OPENAI_API_KEY;
    if (!apiKey) {
      throw new Error('OPENAI_API_KEY environment variable is required for voice service');
    }
    this.openai = new OpenAI({ apiKey });
  }

  /**
   * Transcribe audio file to text using OpenAI Whisper
   * @param audioFilePath Path to the audio file
   * @param language Optional language code (e.g., 'en', 'es')
   * @returns Transcribed text
   */
  async transcribeAudio(audioFilePath: string, language?: string): Promise<string> {
    try {
      // Validate file exists
      if (!fs.existsSync(audioFilePath)) {
        throw new Error(`Audio file not found: ${audioFilePath}`);
      }

      // Validate file size (Whisper has 25MB limit)
      const stats = fs.statSync(audioFilePath);
      const fileSizeInMB = stats.size / (1024 * 1024);
      if (fileSizeInMB > 25) {
        throw new Error(`Audio file too large: ${fileSizeInMB.toFixed(2)}MB (max 25MB)`);
      }

      // Create a read stream for the audio file
      const audioStream = fs.createReadStream(audioFilePath);

      // Call Whisper API
      const transcription = await this.openai.audio.transcriptions.create({
        file: audioStream,
        model: 'whisper-1',
        language: language,
        response_format: 'json',
      });

      return transcription.text;
    } catch (error) {
      console.error('Error transcribing audio:', error);
      throw new Error(`Failed to transcribe audio: ${error instanceof Error ? error.message : 'Unknown error'}`);
    }
  }

  /**
   * Convert text to speech using OpenAI TTS (optional feature)
   * @param text Text to convert to speech
   * @param voice Voice to use (alloy, echo, fable, onyx, nova, shimmer)
   * @param outputPath Path where to save the audio file
   * @returns Path to the generated audio file
   */
  async textToSpeech(
    text: string,
    voice: 'alloy' | 'echo' | 'fable' | 'onyx' | 'nova' | 'shimmer' = 'alloy',
    outputPath: string
  ): Promise<string> {
    try {
      const mp3 = await this.openai.audio.speech.create({
        model: 'tts-1',
        voice: voice,
        input: text,
      });

      const buffer = Buffer.from(await mp3.arrayBuffer());
      await fs.promises.writeFile(outputPath, buffer);

      return outputPath;
    } catch (error) {
      console.error('Error generating speech:', error);
      throw new Error(`Failed to generate speech: ${error instanceof Error ? error.message : 'Unknown error'}`);
    }
  }

  /**
   * Validate audio file format
   * Supported formats: mp3, mp4, mpeg, mpga, m4a, wav, webm
   */
  validateAudioFormat(filename: string): boolean {
    const supportedFormats = ['.mp3', '.mp4', '.mpeg', '.mpga', '.m4a', '.wav', '.webm'];
    const ext = path.extname(filename).toLowerCase();
    return supportedFormats.includes(ext);
  }

  /**
   * Clean up temporary audio files
   */
  async cleanupAudioFile(filePath: string): Promise<void> {
    try {
      if (fs.existsSync(filePath)) {
        await fs.promises.unlink(filePath);
      }
    } catch (error) {
      console.error('Error cleaning up audio file:', error);
      // Don't throw - cleanup errors shouldn't break the flow
    }
  }
}

// Export singleton instance
export const voiceService = new VoiceService();
