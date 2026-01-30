# Security Implementation Guidelines

## Authentication

### JWT Strategy

- Use RS256 algorithm for production
- Token expiration: 15 minutes for access tokens, 7 days for refresh tokens
- Store refresh tokens in HTTP-only cookies
- Rotate refresh tokens on each use

### Password Requirements

- Minimum 8 characters
- At least one uppercase, lowercase, number, and special character
- Hash using bcrypt with cost factor 12
- Never store or log plain text passwords

## Authorization

### Role-Based Access Control

- User: Standard access to own data
- Admin: Full system access (future)

### Resource Ownership

- Users can only access their own data
- Validate ownership on every request
- Use middleware for consistent checks

## API Security

### Headers

```typescript
// helmet configuration
helmet({
  contentSecurityPolicy: true,
  crossOriginEmbedderPolicy: false,
  crossOriginOpenerPolicy: true,
  crossOriginResourcePolicy: true,
  dnsPrefetchControl: true,
  frameguard: true,
  hidePoweredBy: true,
  hsts: true,
  ieNoOpen: true,
  noSniff: true,
  originAgentCluster: true,
  permittedCrossDomainPolicies: true,
  referrerPolicy: true,
  xssFilter: true,
});
```

### Rate Limiting

- Standard endpoints: 100 req/min
- Auth endpoints: 5 req/min
- AI endpoints: 10 req/min
- Use Redis for distributed rate limiting

### CORS

- Whitelist specific origins
- Restrict methods and headers
- Enable credentials only when needed

## Data Security

### Encryption

- HTTPS only (TLS 1.3)
- Encrypt sensitive data at rest (API keys, tokens)
- Use environment variables for secrets

### Input Validation

- Validate all input on server side
- Sanitize before database operations
- Use parameterized queries (Prisma handles this)

### SQL Injection

- Use Prisma ORM exclusively
- Never concatenate user input into queries
- Validate data types

## Mobile App Security

### Secure Storage

- Use flutter_secure_storage for tokens
- Never store sensitive data in SharedPreferences
- Clear storage on logout

### API Communication

- Certificate pinning for production
- No sensitive data in URLs
- Validate SSL certificates

## Logging

### What to Log

- Authentication attempts
- Authorization failures
- Rate limit hits
- API errors

### What NOT to Log

- Passwords or tokens
- Full credit card numbers
- Personal health data
- Session identifiers

## Incident Response

1. Detect and identify the incident
2. Contain the breach
3. Notify affected users if required
4. Document and analyze
5. Implement preventive measures

## Third-Party Security

- Review dependencies regularly
- Use npm audit for vulnerability scanning
- Pin major versions
- Monitor for security advisories

## Compliance

### GDPR

- Provide data export functionality
- Implement right to deletion
- Get explicit consent for data processing
- Document data processing activities

### CCPA

- Provide opt-out for data selling (N/A for this app)
- Disclose data collection practices
- Honor deletion requests within 45 days
