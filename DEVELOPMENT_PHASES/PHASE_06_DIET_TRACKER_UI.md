NO EMOJIS - This is a professional application. Do not include any emojis in the UI, documentation, or user-facing content.

# Phase 06: Diet Tracker UI & Features

## Overview

Build the user interface for the diet tracking system, including daily view, meal logging, food history, and analytics.

## Prerequisites

- Phase 00: Project Setup completed
- Phase 01: Core Architecture completed
- Phase 02: AI Integration completed
- Phase 03: Food Processing Pipeline completed

## Tasks

### 06.1 Daily Diet View

- [ ] Design daily overview layout
- [ ] Create large calorie progress ring/gauge visualization
- [ ] Implement macro breakdown component (protein, carbs, fat)
- [ ] Add progress bars for each macronutrient
- [ ] Create micronutrient tracking section (sodium, potassium, fiber)
- [ ] Design meal section cards (Breakfast, Lunch, Dinner, Snacks)
- [ ] Add meal time indicators
- [ ] Implement "add food to meal" quick action button
- [ ] Create water intake tracker (optional)
- [ ] Add next meal recommendation with timing

### 06.2 Meal Logging Components

- [ ] Create meal card component showing:
  - [ ] Meal name and time
  - [ ] List of food items with quantities
  - [ ] Per-item calorie display
  - [ ] Meal total calories and macros
  - [ ] Edit and delete buttons
- [ ] Implement meal edit modal
- [ ] Add individual food item editing
- [ ] Create quantity adjustment controls
- [ ] Build food item removal from meal
- [ ] Implement meal deletion with confirmation
- [ ] Add "save as favorite meal" functionality

### 06.3 Food Logging Interface

- [ ] Create quick log floating button on daily view
- [ ] Build food logging modal/dialog
- [ ] Implement voice input button
- [ ] Add text input for manual entry
- [ ] Create meal type selector (breakfast, lunch, dinner, snack)
- [ ] Show real-time AI processing indicator
- [ ] Display parsed food items before confirmation
- [ ] Add edit capability before saving
- [ ] Implement multi-item logging confirmation
- [ ] Show nutritional preview before saving

### 06.4 Food History Database Page

- [ ] Create food history list view
- [ ] Implement search bar with autocomplete
- [ ] Add filters: branded vs generic, most used, recently added
- [ ] Create source filters (manual, OpenFoodFacts, web search)
- [ ] Design food item cards showing:
  - [ ] Food name and brand
  - [ ] Serving size
  - [ ] Calorie and protein snapshot
  - [ ] Source indicator badge
  - [ ] Last used date and frequency count
  - [ ] Quick add button
  - [ ] Edit and delete options
- [ ] Implement pagination or infinite scroll
- [ ] Add sort options (alphabetical, most used, recently added)
- [ ] Create food detail modal with full nutritional breakdown

### 06.5 Food Item Editing

- [ ] Build food editor modal
- [ ] Create editable fields for:
  - [ ] Food name
  - [ ] Brand name
  - [ ] Serving size and unit
  - [ ] Calories
  - [ ] Protein, carbs, fat
  - [ ] Micronutrients (sodium, fiber, etc.)
- [ ] Add nutritional data validation
- [ ] Implement save and cancel actions
- [ ] Add delete food from history option
- [ ] Create duplicate food item detection

### 06.6 Goal Management UI

- [ ] Create diet goals settings page
- [ ] Implement daily calorie goal input
- [ ] Add macro target inputs (protein, carbs, fat)
- [ ] Create percentage vs grams toggle for macros
- [ ] Build micronutrient goals section (optional)
- [ ] Add meal timing preferences
- [ ] Implement dietary restrictions/preferences tags
- [ ] Create weight goal tracking (optional)
- [ ] Add activity level selector
- [ ] Implement goal calculation helpers (TDEE calculator)

### 06.7 Analytics & History Views

- [ ] Design analytics dashboard layout
- [ ] Create weekly calorie trend graph
- [ ] Implement monthly nutrient adherence charts
- [ ] Build meal timing visualization
- [ ] Create most consumed foods list with frequency
- [ ] Add streak tracking display (consecutive days logged)
- [ ] Implement date range selector for analytics
- [ ] Create calorie adherence percentage display
- [ ] Add meal skip detection visualization
- [ ] Build comparison views (this week vs last week)

### 06.8 Charts & Visualizations

- [ ] Implement calorie trend line chart (fl_chart - 7-day, 30-day, 90-day)
- [ ] Create macro distribution pie chart
- [ ] Build daily calorie bar chart for week view
- [ ] Add nutrient adherence radar/spider chart
- [ ] Implement weight trend line chart (if tracking weight)
- [ ] Create meal timing consistency chart
- [ ] Add interactive tooltips on all charts
- [ ] Implement chart export functionality (screenshot)

### 06.9 Meal Templates & Favorites

- [ ] Create favorite meals list
- [ ] Implement quick log from favorites
- [ ] Add edit favorite meal capability
- [ ] Create meal templates library
- [ ] Build custom template creation
- [ ] Implement template sharing (future consideration)
- [ ] Add template categorization

### 06.10 Mobile Optimization

- [ ] Optimize calorie ring for all screen sizes
- [ ] Create swipeable meal cards (Dismissible widget)
- [ ] Implement responsive macro progress bars
- [ ] Add bottom sheet for quick logging (showModalBottomSheet)
- [ ] Optimize charts for small screens
- [ ] Create condensed food history view for mobile
- [ ] Implement pull-to-refresh (RefreshIndicator)

### 06.11 Data Export & Reports

- [ ] Create export options (CSV, PDF, JSON)
- [ ] Build printable daily/weekly/monthly reports
- [ ] Implement email report functionality
- [ ] Add data date range selection for export
- [ ] Create formatted PDF reports with charts

### 06.12 Testing & Optimization

- [ ] Test food logging flow end-to-end
- [ ] Verify calorie and macro calculations
- [ ] Test meal editing and deletion
- [ ] Validate food history search and filtering
- [ ] Test goal setting and updates
- [ ] Verify analytics charts with various data sets
- [ ] Performance test with large food history (500+ items)
- [ ] Test responsive design on all screen sizes
- [ ] Verify accessibility (keyboard navigation, screen readers)

### 06.13 Documentation

- [ ] Create user guide for diet tracking features
- [ ] Document how to log food (voice and text)
- [ ] Write guide for setting diet goals
- [ ] Create FAQ for common diet tracking questions
- [ ] Document food history management
- [ ] Write analytics interpretation guide

## Success Criteria

- Daily view clearly shows calorie and macro progress
- Food logging is intuitive and fast
- Meal editing works smoothly
- Food history is easily searchable
- Goals are configurable and clear
- Analytics provide meaningful insights
- Charts are accurate and visually appealing
- UI performs well with large datasets
- Mobile experience is excellent
- All features are well-documented

## Deliverables

- Complete diet tracker UI
- Daily calorie and macro tracking view
- Meal logging interface (voice and text)
- Food history database with search and filtering
- Goal management interface
- Analytics dashboard with charts
- Meal templates and favorites
- Data export functionality
- Mobile-optimized responsive design
- Comprehensive user documentation
