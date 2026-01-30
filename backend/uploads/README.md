# Uploads Directory

This directory stores temporary files uploaded by users.

## Structure

- `audio/` - Temporary audio files for voice transcription
  - Files are automatically deleted after processing
  - Maximum file size: 25MB
  - Supported formats: mp3, mp4, mpeg, mpga, m4a, wav, webm

## Important Notes

- All files in this directory are temporary
- Files are cleaned up automatically after processing
- This directory should be added to `.gitignore`
- In production, consider using cloud storage (S3, GCS) instead of local storage
