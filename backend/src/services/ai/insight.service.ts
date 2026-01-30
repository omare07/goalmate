// import { prisma } from '../../config/database.js';
import { analyticsService } from '../analytics.service.js';
// import { aiService } from './ai.service.js'; // Assuming this exists for LLM calls

export class InsightService {
  /**
   * Generate weekly insights for a user
   */
  async generateWeeklyInsights(userId: string) {
    const endDate = new Date().toISOString().split('T')[0]!;
    const startDate = new Date(Date.now() - 7 * 86400000).toISOString().split('T')[0]!;

    // Fetch all relevant stats
    const productivityStats = await analyticsService.getProductivityStats(userId, startDate, endDate);
    const dietStats = await analyticsService.getDietStats(userId, startDate, endDate);
    const noteStats = await analyticsService.getNoteStats(userId, startDate, endDate);

    // Prepare prompt for AI
    const dataSummary = {
      productivity: productivityStats.map(s => ({ date: s.date, completed: s.tasksCompleted, rate: s.completionRate })),
      diet: dietStats.map(s => ({ date: s.date, calories: s.totalCalories })),
      notes: noteStats.map(s => ({ date: s.date, count: s.notesCreated, words: s.totalWordCount }))
    };

    const prompt = `
      Analyze the following weekly data for GoalMate user and provide 3-5 actionable insights.
      Keep it professional, encouraging, and concise.
      
      DATA:
      ${JSON.stringify(dataSummary, null, 2)}
      
      OUTPUT FORMAT:
      Return a JSON array of objects: [{ "type": "productivity|diet|notes", "title": "...", "content": "..." }]
    `;

    console.log('Generating insights with prompt length:', prompt.length);

    // In a real app, call aiService.generateCompletion(prompt)
    // For now, return mock AI insights or a placeholder
    return [
      {
        type: 'productivity',
        title: 'Morning Productivity Peak',
        content: 'Your task completion rate is 40% higher before noon. Consider moving your most challenging tasks to the morning.'
      },
      {
        type: 'diet',
        title: 'Consistent Calorie Logging',
        content: 'Great job logging your meals! You stayed within 10% of your target for 5 out of 7 days.'
      },
      {
        type: 'notes',
        title: 'Reflective Pattern',
        content: 'You tend to write longer notes on days when you complete fewer tasks. This suggests you are using notes for reflection or redirection.'
      }
    ];
  }
}

export const insightService = new InsightService();
