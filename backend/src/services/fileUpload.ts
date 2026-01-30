// File Upload Service
// Handles file uploads with validation and storage

import { Request, Response, NextFunction } from 'express';
import { randomBytes } from 'crypto';
import { writeFile, mkdir } from 'fs/promises';
import { join, extname } from 'path';
import { existsSync } from 'fs';

const UPLOAD_DIR = join(process.cwd(), 'uploads');
const MAX_FILE_SIZE = 10 * 1024 * 1024; // 10MB
const ALLOWED_IMAGE_TYPES = ['image/jpeg', 'image/png', 'image/gif', 'image/webp'];
const ALLOWED_AUDIO_TYPES = ['audio/mpeg', 'audio/wav', 'audio/webm', 'audio/ogg'];

export interface UploadedFile {
  filename: string;
  originalName: string;
  mimeType: string;
  size: number;
  url: string;
  path: string;
}

/**
 * Ensure upload directory exists
 */
async function ensureUploadDir(): Promise<void> {
  if (!existsSync(UPLOAD_DIR)) {
    await mkdir(UPLOAD_DIR, { recursive: true });
  }

  // Create subdirectories
  const subdirs = ['avatars', 'audio', 'images'];
  for (const subdir of subdirs) {
    const subdirPath = join(UPLOAD_DIR, subdir);
    if (!existsSync(subdirPath)) {
      await mkdir(subdirPath, { recursive: true });
    }
  }
}

/**
 * Generate unique filename
 */
function generateFilename(originalName: string): string {
  const ext = extname(originalName);
  const random = randomBytes(16).toString('hex');
  const timestamp = Date.now();
  return `${timestamp}-${random}${ext}`;
}

/**
 * Validate file type
 */
function isAllowedFileType(mimeType: string, category: 'image' | 'audio'): boolean {
  const allowedTypes = category === 'image' ? ALLOWED_IMAGE_TYPES : ALLOWED_AUDIO_TYPES;
  return allowedTypes.includes(mimeType);
}

/**
 * File upload configuration
 */
export interface FileUploadConfig {
  category: 'avatar' | 'audio' | 'image';
  maxSize?: number;
}

/**
 * Upload file handler
 * Note: This is a basic implementation using multipart form data
 * For production, consider using multer or busboy
 */
export async function uploadFile(
  buffer: Buffer,
  originalName: string,
  mimeType: string,
  config: FileUploadConfig
): Promise<UploadedFile> {
  await ensureUploadDir();

  // Validate file size
  const maxSize = config.maxSize ?? MAX_FILE_SIZE;
  if (buffer.length > maxSize) {
    throw new Error(`File size exceeds maximum allowed size of ${maxSize} bytes`);
  }

  // Validate file type
  const category = config.category === 'avatar' ? 'image' : config.category;
  if (!isAllowedFileType(mimeType, category)) {
    throw new Error(`File type ${mimeType} not allowed for ${category}s`);
  }

  // Generate filename and path
  const filename = generateFilename(originalName);
  const subdir = config.category === 'avatar' ? 'avatars' : `${config.category}s`;
  const filePath = join(UPLOAD_DIR, subdir, filename);
  const url = `/uploads/${subdir}/${filename}`;

  // Save file
  await writeFile(filePath, buffer);

  return {
    filename,
    originalName,
    mimeType,
    size: buffer.length,
    url,
    path: filePath,
  };
}

/**
 * Delete file
 */
export async function deleteFile(filePath: string): Promise<void> {
  const { unlink } = await import('fs/promises');
  try {
    await unlink(filePath);
  } catch (error) {
    console.error('Failed to delete file:', error);
  }
}

/**
 * Middleware to parse multipart form data (basic implementation)
 * For production, use multer or busboy
 */
export function parseMultipartForm() {
  return async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    const contentType = req.headers['content-type'];

    if (!contentType || !contentType.includes('multipart/form-data')) {
      next();
      return;
    }

    // This is a placeholder for actual multipart parsing
    // In production, use multer or busboy
    res.status(501).json({
      success: false,
      error: {
        message: 'Multipart file upload not yet fully implemented',
        code: 'NOT_IMPLEMENTED',
      },
    });
  };
}

/**
 * Get file type from extension
 */
export function getFileType(extension: string): string {
  const ext = extension.toLowerCase().replace('.', '');
  const imageExts = ['jpg', 'jpeg', 'png', 'gif', 'webp'];
  const audioExts = ['mp3', 'wav', 'webm', 'ogg'];

  if (imageExts.includes(ext)) return 'image';
  if (audioExts.includes(ext)) return 'audio';
  return 'unknown';
}
