// Email Service
// Handles email sending with template support
// Note: Requires email provider configuration (SendGrid, Postmark, AWS SES)


export interface EmailOptions {
  to: string;
  subject: string;
  html: string;
  text?: string;
}

export interface EmailTemplate {
  subject: string;
  html: string;
  text: string;
}

/**
 * Send email
 * Note: This is a placeholder until email provider is configured
 */
export async function sendEmail(options: EmailOptions): Promise<void> {
  console.log('Email would be sent:', {
    to: options.to,
    subject: options.subject,
  });

  // TODO: Implement actual email sending when provider is configured
  // Example with SendGrid:
  // const sgMail = require('@sendgrid/mail');
  // sgMail.setApiKey(process.env.SENDGRID_API_KEY);
  // await sgMail.send({
  //   to: options.to,
  //   from: config.EMAIL_FROM,
  //   subject: options.subject,
  //   html: options.html,
  //   text: options.text,
  // });
}

/**
 * Email Templates
 */
export const EmailTemplates = {
  welcome: (name: string): EmailTemplate => ({
    subject: 'Welcome to GoalMate',
    html: `
      <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
        <h1 style="color: #333;">Welcome to GoalMate!</h1>
        <p>Hi ${name},</p>
        <p>Thank you for joining GoalMate, your AI-powered personal assistant for notes, tasks, and diet tracking.</p>
        <p>Get started by:</p>
        <ul>
          <li>Setting up your preferences</li>
          <li>Creating your first note or task</li>
          <li>Logging your meals</li>
        </ul>
        <p>Have questions? Reply to this email and we'll be happy to help.</p>
        <p>Best regards,<br>The GoalMate Team</p>
      </div>
    `,
    text: `Welcome to GoalMate!

Hi ${name},

Thank you for joining GoalMate, your AI-powered personal assistant for notes, tasks, and diet tracking.

Get started by:
- Setting up your preferences
- Creating your first note or task
- Logging your meals

Have questions? Reply to this email and we'll be happy to help.

Best regards,
The GoalMate Team`,
  }),

  emailVerification: (name: string, verificationLink: string): EmailTemplate => ({
    subject: 'Verify your GoalMate email',
    html: `
      <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
        <h1 style="color: #333;">Verify your email address</h1>
        <p>Hi ${name},</p>
        <p>Please verify your email address by clicking the button below:</p>
        <p style="margin: 30px 0;">
          <a href="${verificationLink}" style="background-color: #007bff; color: white; padding: 12px 30px; text-decoration: none; border-radius: 5px; display: inline-block;">
            Verify Email
          </a>
        </p>
        <p>Or copy and paste this link into your browser:</p>
        <p style="color: #666; word-break: break-all;">${verificationLink}</p>
        <p>This link will expire in 24 hours.</p>
        <p>If you didn't create a GoalMate account, you can safely ignore this email.</p>
      </div>
    `,
    text: `Verify your email address

Hi ${name},

Please verify your email address by clicking this link:
${verificationLink}

This link will expire in 24 hours.

If you didn't create a GoalMate account, you can safely ignore this email.`,
  }),

  passwordReset: (name: string, resetLink: string): EmailTemplate => ({
    subject: 'Reset your GoalMate password',
    html: `
      <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
        <h1 style="color: #333;">Password Reset Request</h1>
        <p>Hi ${name},</p>
        <p>We received a request to reset your password. Click the button below to create a new password:</p>
        <p style="margin: 30px 0;">
          <a href="${resetLink}" style="background-color: #007bff; color: white; padding: 12px 30px; text-decoration: none; border-radius: 5px; display: inline-block;">
            Reset Password
          </a>
        </p>
        <p>Or copy and paste this link into your browser:</p>
        <p style="color: #666; word-break: break-all;">${resetLink}</p>
        <p>This link will expire in 1 hour.</p>
        <p>If you didn't request a password reset, please ignore this email or contact support if you have concerns.</p>
      </div>
    `,
    text: `Password Reset Request

Hi ${name},

We received a request to reset your password. Click this link to create a new password:
${resetLink}

This link will expire in 1 hour.

If you didn't request a password reset, please ignore this email or contact support if you have concerns.`,
  }),

  passwordChanged: (name: string): EmailTemplate => ({
    subject: 'Your GoalMate password was changed',
    html: `
      <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
        <h1 style="color: #333;">Password Changed</h1>
        <p>Hi ${name},</p>
        <p>This email confirms that your GoalMate password was successfully changed.</p>
        <p>If you didn't make this change, please contact support immediately.</p>
        <p>Best regards,<br>The GoalMate Team</p>
      </div>
    `,
    text: `Password Changed

Hi ${name},

This email confirms that your GoalMate password was successfully changed.

If you didn't make this change, please contact support immediately.

Best regards,
The GoalMate Team`,
  }),
};

/**
 * Send welcome email
 */
export async function sendWelcomeEmail(to: string, name: string): Promise<void> {
  const template = EmailTemplates.welcome(name);
  await sendEmail({
    to,
    subject: template.subject,
    html: template.html,
    text: template.text,
  });
}

/**
 * Send verification email
 */
export async function sendVerificationEmail(
  to: string,
  name: string,
  verificationLink: string
): Promise<void> {
  const template = EmailTemplates.emailVerification(name, verificationLink);
  await sendEmail({
    to,
    subject: template.subject,
    html: template.html,
    text: template.text,
  });
}

/**
 * Send password reset email
 */
export async function sendPasswordResetEmail(
  to: string,
  name: string,
  resetLink: string
): Promise<void> {
  const template = EmailTemplates.passwordReset(name, resetLink);
  await sendEmail({
    to,
    subject: template.subject,
    html: template.html,
    text: template.text,
  });
}

/**
 * Send password changed confirmation email
 */
export async function sendPasswordChangedEmail(to: string, name: string): Promise<void> {
  const template = EmailTemplates.passwordChanged(name);
  await sendEmail({
    to,
    subject: template.subject,
    html: template.html,
    text: template.text,
  });
}
