import { Request, Response } from 'express';
import { db } from '../config/index.js';
import { nutrientCalculationService } from '../services/nutrient-calculation.service.js';
import { analyticsService, AnalyticsEventType } from '../services/analytics.service.js';

// Helper to update meal totals
async function updateMealTotals(mealId: string) {
  const items = await db.mealLogItem.findMany({ where: { mealLogId: mealId } });
  
  const totals = items.reduce((acc, item) => ({
    calories: acc.calories + item.calories,
    protein: acc.protein + item.protein,
    carbs: acc.carbs + item.carbohydrates,
    fat: acc.fat + item.fat
  }), { calories: 0, protein: 0, carbs: 0, fat: 0 });

  await db.mealLog.update({
    where: { id: mealId },
    data: {
      totalCalories: totals.calories,
      totalProtein: totals.protein,
      totalCarbohydrates: totals.carbs,
      totalFat: totals.fat
    }
  });

  const meal = await db.mealLog.findUnique({ where: { id: mealId } });
  if (meal) {
      await updateDailyTotals(meal.userId, meal.loggedAt);
  }
}

async function updateDailyTotals(userId: string, dateObj: Date) {
    const dateStr = dateObj.toISOString().split('T')[0]!; // YYYY-MM-DD
    
    // Aggregate all meals for this day
    const startOfDay = new Date(dateStr);
    const endOfDay = new Date(dateStr);
    endOfDay.setDate(endOfDay.getDate() + 1);

    const meals = await db.mealLog.findMany({
        where: {
            userId,
            loggedAt: {
                gte: startOfDay,
                lt: endOfDay
            }
        }
    });

    const dailyTotals = meals.reduce((acc, meal) => ({
        calories: acc.calories + meal.totalCalories,
        protein: acc.protein + meal.totalProtein,
        carbs: acc.carbs + meal.totalCarbohydrates,
        fat: acc.fat + meal.totalFat
    }), { calories: 0, protein: 0, carbs: 0, fat: 0 });

    // Upsert DailyNutrientTotal
    await db.dailyNutrientTotal.upsert({
        where: {
            userId_date: {
                userId,
                date: dateStr
            }
        },
        create: {
            userId,
            date: dateStr,
            totalCalories: dailyTotals.calories,
            totalProtein: dailyTotals.protein,
            totalCarbohydrates: dailyTotals.carbs,
            totalFat: dailyTotals.fat
        },
        update: {
            totalCalories: dailyTotals.calories,
            totalProtein: dailyTotals.protein,
            totalCarbohydrates: dailyTotals.carbs,
            totalFat: dailyTotals.fat
        }
    });
}

export const logMeal = async (req: Request, res: Response) => {
  try {
    const { userId, mealType, loggedAt, notes, items } = req.body;

    if (!userId || typeof userId !== 'string') {
        res.status(400).json({ success: false, error: { message: 'UserId required' } });
        return;
    }

    if (!mealType || typeof mealType !== 'string') {
        res.status(400).json({ success: false, error: { message: 'MealType required' } });
        return;
    }

    const date = loggedAt ? new Date(String(loggedAt)) : new Date();

    const mealData: any = {
        userId,
        mealType,
        loggedAt: date,
        notes: notes ? String(notes) : null,
    };

    const meal = await db.mealLog.create({
      data: mealData
    });

    // Process items if provided
    if (items && Array.isArray(items)) {
        for (const item of items) {
            const foodId = String(item.foodId);
            const food = await db.foodItem.findUnique({ where: { id: foodId } });
            if (food) {
                const quantity = Number(item.quantity);
                const unit = String(item.unit);
                const nutrients = nutrientCalculationService.calculateNutrients(food, quantity, unit);
                if (nutrients) {
                    await db.mealLogItem.create({
                        data: {
                            mealLogId: meal.id,
                            foodItemId: foodId,
                            servings: quantity, 
                            calories: nutrients.calories,
                            protein: nutrients.protein,
                            carbohydrates: nutrients.carbohydrates,
                            fat: nutrients.fat
                        }
                    });

                    // Update usage stats
                    await db.foodItem.update({
                        where: { id: foodId },
                        data: {
                            useCount: { increment: 1 },
                            lastUsedAt: new Date()
                        }
                    });
                }
            }
        }
        await updateMealTotals(meal.id);
    }

    const updatedMeal = await db.mealLog.findUnique({ 
        where: { id: meal.id },
        include: { items: { include: { foodItem: true } } }
    });

    // Track event
    if (updatedMeal) {
      await analyticsService.trackEvent({
        userId: updatedMeal.userId,
        eventType: AnalyticsEventType.MEAL_LOGGED,
        eventData: { mealId: updatedMeal.id, totalCalories: updatedMeal.totalCalories }
      });
    }

    res.status(201).json({ success: true, data: updatedMeal });
  } catch (error) {
    console.error('Log meal error:', error);
    res.status(500).json({ success: false, error: { message: 'Failed to log meal' } });
  }
};

export const getMeals = async (req: Request, res: Response) => {
    try {
        const { date, userId } = req.query; // date YYYY-MM-DD
        if (!userId || typeof userId !== 'string') {
             res.status(400).json({error: 'UserId required'});
             return;
        }
        
        // Build where clause
        const where: any = { userId: userId };
        
        if (date && typeof date === 'string') {
            const start = new Date(date);
            const end = new Date(date);
            end.setDate(end.getDate() + 1);
            
            where.loggedAt = {
                gte: start,
                lt: end
            };
        }

        const meals = await db.mealLog.findMany({
            where,
            include: { items: { include: { foodItem: true } } },
            orderBy: { loggedAt: 'desc' }
        });

        res.json({ success: true, data: meals });
    } catch (error) {
        res.status(500).json({ success: false, error: { message: 'Failed to get meals' } });
    }
};

export const getDailyTotals = async (req: Request, res: Response) => {
    try {
        const { userId, date } = req.query; // date YYYY-MM-DD
        if (!userId || typeof userId !== 'string') {
            res.status(400).json({ success: false, error: { message: 'UserId required' } });
            return;
        }
        if (!date || typeof date !== 'string') {
            res.status(400).json({ success: false, error: { message: 'Date required' } });
            return;
        }

        const totals = await db.dailyNutrientTotal.findUnique({
            where: {
                userId_date: {
                    userId,
                    date
                }
            }
        });

        res.json({ success: true, data: totals });
    } catch (error) {
        res.status(500).json({ success: false, error: { message: 'Failed to get daily totals' } });
    }
};
