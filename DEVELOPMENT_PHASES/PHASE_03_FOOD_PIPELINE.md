NO EMOJIS - This is a professional application. Do not include any emojis in the UI, documentation, or user-facing content.

# Phase 03: Food Processing Pipeline

## Overview

Build the intelligent food processing pipeline with multi-source nutritional data lookup and natural language parsing.

## Prerequisites

- Phase 00: Project Setup completed
- Phase 01: Core Architecture completed
- Phase 02: AI Integration completed
- OpenFoodFacts API access (free, no key required)

## Tasks

### 03.1 Food Data Model

- [ ] Create Food_History table schema with all nutrients
- [ ] Create Meal_Logs table schema
- [ ] Create Meal_Items junction table
- [ ] Create Daily_Nutrient_Totals table
- [ ] Create User_Goals table for diet goals
- [ ] Define all nutritional fields (calories, protein, carbs, fat, etc.)
- [ ] Add micronutrient fields (sodium, fiber, potassium, etc.)
- [ ] Create indexes for food name search
- [ ] Implement database migrations
- [ ] Seed database with common foods (optional)

### 03.2 Food Parsing Service

- [ ] Create food parsing utility
- [ ] Implement natural language food item extraction
- [ ] Add quantity detection and parsing
- [ ] Implement serving size recognition
- [ ] Add unit normalization (cups, oz, g, ml, etc.)
- [ ] Create brand name detection
- [ ] Implement plural to singular conversion
- [ ] Add synonym mapping (e.g., "soda" → "soft drink")
- [ ] Create manual nutrition data extraction
- [ ] Test parsing with various input formats

### 03.3 Local Food History Database

- [ ] Implement food search by name
- [ ] Create fuzzy matching algorithm
- [ ] Add brand matching logic
- [ ] Implement serving size equivalence
- [ ] Create popularity ranking (most used foods)
- [ ] Add recent foods tracking
- [ ] Implement food deduplication
- [ ] Create food editing capabilities
- [ ] Add food deletion with safeguards

### 03.4 OpenFoodFacts API Integration

- [ ] Install OpenFoodFacts API client or use fetch
- [ ] Implement product search by name
- [ ] Add barcode lookup (for future barcode scanning)
- [ ] Parse nutritional data from API response
- [ ] Normalize data from per-100g to per-serving
- [ ] Handle missing nutritional fields gracefully
- [ ] Implement data validation
- [ ] Add source attribution
- [ ] Cache API responses
- [ ] Test API integration with various products

### 03.5 Web Search Integration

- [ ] Choose web search API (SerpAPI, Brave Search, or Claude's native)
- [ ] Implement search query construction
- [ ] Create search result parsing
- [ ] Implement AI-based nutrition extraction from search results
- [ ] Add multi-source cross-referencing
- [ ] Create confidence scoring
- [ ] Implement source URL tracking
- [ ] Handle varied data formats
- [ ] Add fallback mechanisms
- [ ] Test with uncommon foods

### 03.6 Food Lookup Waterfall System

- [ ] Implement Priority 1: Local food history lookup
- [ ] Implement Priority 2: Manual user entry detection
- [ ] Implement Priority 3: OpenFoodFacts API lookup
- [ ] Implement Priority 4: Web search + AI extraction
- [ ] Create waterfall orchestration logic
- [ ] Add timeout handling for each step
- [ ] Implement fallback strategies
- [ ] Add lookup result caching
- [ ] Create lookup analytics tracking
- [ ] Test complete waterfall with various foods

### 03.7 Serving Size Normalization

- [ ] Create unit conversion utilities (oz to g, cups to ml, etc.)
- [ ] Implement per-100g to per-serving conversion
- [ ] Add fractional serving handling ("half a bowl")
- [ ] Create portion size estimation
- [ ] Implement household measure conversion (1 cup, 1 tbsp)
- [ ] Add quantity validation (reasonable ranges)
- [ ] Test normalization accuracy

### 03.8 Nutritional Data Validation

- [ ] Implement calorie range validation
- [ ] Add macro sum validation (protein + carbs + fat ≈ calories)
- [ ] Create unrealistic value detection
- [ ] Add missing data flagging
- [ ] Implement AI-based sanity checks
- [ ] Create user confirmation for unusual values
- [ ] Add data quality scoring
- [ ] Test validation with edge cases

### 03.9 Meal Logging API

- [ ] Create POST /meals endpoint (log meal)
- [ ] Implement GET /meals endpoint (get meals by date range)
- [ ] Create GET /meals/:id endpoint (get single meal)
- [ ] Implement PATCH /meals/:id endpoint (edit meal)
- [ ] Create DELETE /meals/:id endpoint
- [ ] Add POST /meals/:id/items endpoint (add food to meal)
- [ ] Create DELETE /meals/:id/items/:itemId endpoint
- [ ] Implement meal type classification (breakfast, lunch, dinner, snack)
- [ ] Add meal timing tracking
- [ ] Create meal favorites system

### 03.10 Daily Totals Calculation

- [ ] Implement automatic daily totals aggregation
- [ ] Create GET /nutrition/daily endpoint (get totals for date)
- [ ] Add real-time total updates on meal changes
- [ ] Implement deficit/surplus calculation
- [ ] Create goal progress calculation
- [ ] Add macro percentage calculation
- [ ] Implement nutrient goal comparison
- [ ] Cache daily totals for performance

### 03.11 Food History Management API

- [ ] Create GET /foods endpoint (search food history)
- [ ] Implement GET /foods/:id endpoint
- [ ] Create POST /foods endpoint (manual food entry)
- [ ] Implement PATCH /foods/:id endpoint (edit food)
- [ ] Create DELETE /foods/:id endpoint
- [ ] Add food popularity tracking
- [ ] Implement recent foods endpoint
- [ ] Create food source filtering
- [ ] Add food export functionality

### 03.12 Goal Management System

- [ ] Create goals table if not exists
- [ ] Implement POST /goals endpoint (set goals)
- [ ] Create GET /goals endpoint (get current goals)
- [ ] Add PATCH /goals endpoint (update goals)
- [ ] Implement TDEE calculator
- [ ] Create macro target calculator (percentages to grams)
- [ ] Add weight goal tracking
- [ ] Implement goal history tracking
- [ ] Create goal suggestion system

### 03.13 AI Food Logging Tool

- [ ] Create food logging tool definition for Claude
- [ ] Implement food parsing in AI context
- [ ] Add meal type inference from conversation
- [ ] Create food item extraction with quantities
- [ ] Implement automatic unit detection
- [ ] Add brand detection from natural language
- [ ] Create confirmation message generation
- [ ] Test AI food logging with various inputs

### 03.14 Nutrition Analytics

- [ ] Implement weekly nutrient trend calculation
- [ ] Create monthly adherence reporting
- [ ] Add meal timing pattern analysis
- [ ] Implement most consumed foods tracking
- [ ] Create nutrient deficiency detection
- [ ] Add calorie consistency scoring
- [ ] Implement streak calculation
- [ ] Create analytics API endpoints

### 03.15 Data Quality & Optimization

- [ ] Implement food data deduplication
- [ ] Create data quality scoring
- [ ] Add automated data cleanup jobs
- [ ] Implement cache warming for popular foods
- [ ] Optimize database queries
- [ ] Create batch food lookup
- [ ] Add request rate limiting
- [ ] Monitor API costs

### 03.16 Error Handling

- [ ] Handle API timeouts gracefully
- [ ] Create fallback for API failures
- [ ] Implement user-friendly error messages
- [ ] Add retry logic for transient failures
- [ ] Create error logging and monitoring
- [ ] Implement partial success handling
- [ ] Add error recovery suggestions

### 03.17 Testing

- [ ] Write unit tests for food parsing
- [ ] Test lookup waterfall with various foods
- [ ] Test serving size normalization
- [ ] Validate nutritional data validation
- [ ] Test meal logging API endpoints
- [ ] Test daily totals calculation
- [ ] Write integration tests for complete flow
- [ ] Test error handling scenarios
- [ ] Perform load testing on food lookup

### 03.18 Documentation

- [ ] Document food processing architecture
- [ ] Create API documentation for meal endpoints
- [ ] Document food lookup waterfall logic
- [ ] Write guide for adding manual foods
- [ ] Document supported units and conversions
- [ ] Create troubleshooting guide for food logging
- [ ] Document nutrition data sources

## Success Criteria

- Food items can be parsed from natural language
- Lookup waterfall successfully finds nutrition data
- Serving sizes are accurately normalized
- Meal logging API works correctly
- Daily totals calculate accurately
- Food history database is functional
- AI can log food via conversation
- Performance is acceptable
- Error handling is robust
- Data quality is maintained

## Deliverables

- Complete food processing pipeline
- Multi-source nutritional data lookup
- Natural language food parsing
- Meal logging API
- Daily totals calculation system
- Food history database
- Goal management system
- AI food logging tool integration
- Nutrition analytics
- Comprehensive test coverage
- Complete API documentation
