NO EMOJIS - This is a professional application. Do not include any emojis in the UI, documentation, or user-facing content.

# Phase 01 Appendix: Dashboard and Navigation System

## Overview

This appendix defines the **Dashboard (Home Screen)** and **Navigation System** that unifies all app features. The Dashboard serves as the central hub that ties together Notes, Tasks, Diet Tracking, and Chat into a cohesive product experience.

## Design Principle

**The Chat interface is ONE of many entry points, NOT the only interface.** Users should be able to interact with their data through dedicated UIs for each feature, with the Dashboard providing a unified overview.

---

## 01.A Navigation System

### 01.A.1 Bottom Navigation Bar

The app uses a **5-tab bottom navigation bar** as the primary navigation:

| Tab | Icon                | Label | Destination Screen     |
| --- | ------------------- | ----- | ---------------------- |
| 1   | `Icons.home`        | Home  | Dashboard/Home Screen  |
| 2   | `Icons.chat_bubble` | Chat  | AI Conversation List   |
| 3   | `Icons.task_alt`    | Tasks | Task List (Today view) |
| 4   | `Icons.restaurant`  | Diet  | Daily Diet View        |
| 5   | `Icons.note`        | Notes | Notes List             |

### 01.A.2 Navigation Implementation Tasks

- [ ] Create `MainScaffold` widget with `BottomNavigationBar`
- [ ] Implement `IndexedStack` or `PageView` for tab persistence
- [ ] Store current tab index in state provider
- [ ] Preserve scroll position when switching tabs
- [ ] Add badge indicators for:
  - [ ] Tasks: Number of overdue/due today
  - [ ] Diet: If no meals logged today (warning dot)
  - [ ] Chat: Unread AI responses (if applicable)
- [ ] Implement smooth tab transitions
- [ ] Handle deep links to specific tabs
- [ ] Add haptic feedback on tab switch

### 01.A.3 Secondary Navigation

- [ ] Profile/Settings access via app bar avatar or menu
- [ ] Analytics access from Dashboard "See All" or dedicated tab (optional)
- [ ] Search access via app bar search icon
- [ ] Quick action FAB (floating) on Dashboard

---

## 01.B Dashboard (Home Screen)

### 01.B.1 Purpose

The Dashboard is the **first screen users see after login**. It provides:

- At-a-glance summary of everything important
- Quick access to all features
- Unified view of the day's status
- Fast entry point for new data via AI

### 01.B.2 Dashboard Layout (Top to Bottom)

```
┌──────────────────────────────────────────┐
│ [App Bar] GoalMate          [Avatar/Menu]│
├──────────────────────────────────────────┤
│ [Greeting]                               │
│ Good morning, {User Name}                │
│ {Today's Date}                           │
├──────────────────────────────────────────┤
│ [Daily Summary Card]                     │
│ ┌────────┐ ┌────────┐ ┌────────┐        │
│ │Calories│ │ Tasks  │ │ Notes  │        │
│ │1,200/  │ │ 3/7    │ │   5    │        │
│ │2,000   │ │ done   │ │ today  │        │
│ └────────┘ └────────┘ └────────┘        │
├──────────────────────────────────────────┤
│ [Upcoming Tasks] (next 3 hours)         │
│ ○ Task 1             Due 10:30 AM       │
│ ○ Task 2             Due 12:00 PM       │
│                        [See All →]       │
├──────────────────────────────────────────┤
│ [Today's Meals]                          │
│ Breakfast: 450 cal                       │
│ Lunch: Not logged                        │
│ Dinner: Not logged                       │
│ [Log Meal →]                             │
├──────────────────────────────────────────┤
│ [Recent Notes] (last 3)                  │
│ • Meeting notes - 2h ago                 │
│ • Project ideas - yesterday              │
│                        [See All →]       │
├──────────────────────────────────────────┤
│ [Streak & Progress]                      │
│ 7-day streak | 85% task completion      │
└──────────────────────────────────────────┘
         [+] (Quick Action FAB)
```

### 01.B.3 Dashboard Components Specification

#### Greeting Section

- [ ] Display time-based greeting (Good morning/afternoon/evening)
- [ ] Show user's first name
- [ ] Display today's date (e.g., "Wednesday, January 29")

#### Daily Summary Card

Three stat boxes side-by-side:

**Calorie Box:**

- [ ] Show consumed/goal (e.g., "1,200 / 2,000")
- [ ] Progress ring or bar
- [ ] Tap opens Diet tab
- [ ] Color: Green if on track, orange if over

**Tasks Box:**

- [ ] Show completed/total for today (e.g., "3 / 7 done")
- [ ] Progress ring or bar
- [ ] Tap opens Tasks tab

**Notes Box:**

- [ ] Show notes created today count
- [ ] Tap opens Notes tab

#### Upcoming Tasks Section

- [ ] List next 3 time-sensitive tasks (within 3 hours)
- [ ] Show task title and due time
- [ ] Checkbox to complete inline
- [ ] "See All" link opens Tasks tab
- [ ] If no upcoming: show "No time-sensitive tasks" message

#### Today's Meals Section

- [ ] Show meal slots: Breakfast, Lunch, Dinner, Snacks
- [ ] For each: show total calories if logged, or "Not logged"
- [ ] "Log Meal" button opens chat or diet logging modal
- [ ] Tap on logged meal opens meal detail

#### Recent Notes Section

- [ ] Show last 3 notes (title + relative time)
- [ ] Tap opens note detail
- [ ] "See All" link opens Notes tab

#### Streak & Progress Section

- [ ] Show current streak (consecutive days using app)
- [ ] Show task completion percentage (7-day average)
- [ ] Optional: calories adherence percentage

#### Quick Action FAB

- [ ] Floating action button at bottom right
- [ ] On tap: opens AI chat input modal or navigates to Chat
- [ ] Alternative: Speed dial with options:
  - [ ] "Chat with AI"
  - [ ] "Quick Note"
  - [ ] "Log Food"
  - [ ] "Add Task"

### 01.B.4 Dashboard Data Requirements

The Dashboard needs API endpoints or local queries for:

| Data                 | Source                 | API Endpoint                |
| -------------------- | ---------------------- | --------------------------- |
| User name            | User profile           | GET /users/me               |
| Today's calories     | Diet goals + meal logs | GET /diet/today             |
| Tasks due today      | Tasks table            | GET /tasks?due=today        |
| Notes created today  | Notes table            | GET /notes?created=today    |
| Current streak       | Analytics              | GET /analytics/streak       |
| Task completion rate | Analytics              | GET /analytics/productivity |

### 01.B.5 Dashboard Implementation Tasks

#### Backend API

- [ ] Create GET /dashboard endpoint returning all summary data
- [ ] Optimize query to fetch all data in single call
- [ ] Cache dashboard data in Redis (TTL: 5 minutes)
- [ ] Invalidate cache on data changes

#### Flutter UI

- [ ] Create `DashboardScreen` widget
- [ ] Implement `DashboardProvider` for state management
- [ ] Build `DailySummaryCard` widget with 3 stat boxes
- [ ] Build `UpcomingTasksSection` widget
- [ ] Build `TodaysMealsSection` widget
- [ ] Build `RecentNotesSection` widget
- [ ] Build `StreakProgressSection` widget
- [ ] Create `QuickActionFAB` widget
- [ ] Add pull-to-refresh functionality
- [ ] Implement shimmer loading states
- [ ] Add empty state messaging
- [ ] Handle error states with retry

### 01.B.6 Dashboard Success Criteria

- [ ] Dashboard loads in under 500ms
- [ ] All data is accurate and up-to-date
- [ ] Tapping any section navigates correctly
- [ ] Pull-to-refresh updates all data
- [ ] Works smoothly on all screen sizes
- [ ] Accessibility: screen reader compatible

---

## 01.C Cross-Feature Integration Points

The Dashboard enforces cohesion by requiring these features to work together:

### Data Relationships

- **Tasks ↔ Notes**: `linkedNotes` on Task model (already in schema)
- **Meals ↔ Time**: Meal timing affects "Next meal" suggestions
- **All Features ↔ Analytics**: Streaks, completion rates across features

### Unified Actions

- Quick Action FAB → AI Chat → Creates item → Updates Dashboard
- Dashboard → Tap Task → Task Detail → Link to Note
- Dashboard → Tap Meal → Diet View → See nutritional breakdown

### Notification Coordination (Phase 08)

- Task due notifications
- Meal reminder notifications
- Daily summary notification (aggregates all features)

---

## 01.D File Structure

```
app/lib/features/
├── dashboard/
│   ├── screens/
│   │   └── dashboard_screen.dart
│   ├── providers/
│   │   └── dashboard_provider.dart
│   └── widgets/
│       ├── daily_summary_card.dart
│       ├── upcoming_tasks_section.dart
│       ├── todays_meals_section.dart
│       ├── recent_notes_section.dart
│       ├── streak_progress_section.dart
│       └── quick_action_fab.dart
├── navigation/
│   ├── main_scaffold.dart
│   └── bottom_nav_bar.dart
```

---

## Summary

This appendix ensures that:

1. **Navigation** binds all features into one coherent app
2. **Dashboard** provides a unified home showing data from all features
3. **Cross-feature integration** is designed from the start
4. The app feels like a **cohesive product**, not disconnected features

Implement this after Phase 01 core is complete, before Phase 02 or alongside it.
