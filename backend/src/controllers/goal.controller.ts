
import { Request, Response } from 'express';
import { db } from '../config/index.js';

export const getGoals = async (req: Request, res: Response) => {
  try {
    const userId = req.query.userId as string;
    if (!userId || typeof userId !== 'string') {
        res.status(400).json({ success: false, error: { message: 'UserId required' } });
        return;
    }

    const goals = await db.dietGoals.findUnique({ where: { userId } });
    res.json({ success: true, data: goals || null });
  } catch (error) {
    res.status(500).json({ success: false, error: { message: 'Failed to get goals' } });
  }
};

export const updateGoals = async (req: Request, res: Response) => {
  try {
    const userId = req.body.userId;
    if (!userId || typeof userId !== 'string') {
        res.status(400).json({ success: false, error: { message: 'UserId required' } });
        return;
    }

    const { dailyCalories, proteinGrams, carbohydratesGrams, fatGrams, fiberGrams, sodiumMg, waterMl } = req.body;

    const createData: any = {
        userId,
        dailyCalories: Number(dailyCalories) || 2000,
        proteinGrams: Number(proteinGrams) || 150,
        carbohydratesGrams: Number(carbohydratesGrams) || 200,
        fatGrams: Number(fatGrams) || 60,
    };
    if (fiberGrams !== undefined) createData.fiberGrams = Number(fiberGrams);
    if (sodiumMg !== undefined) createData.sodiumMg = Number(sodiumMg);
    if (waterMl !== undefined) createData.waterMl = Number(waterMl);

    const updateData: any = {};
    if (dailyCalories !== undefined) updateData.dailyCalories = Number(dailyCalories);
    if (proteinGrams !== undefined) updateData.proteinGrams = Number(proteinGrams);
    if (carbohydratesGrams !== undefined) updateData.carbohydratesGrams = Number(carbohydratesGrams);
    if (fatGrams !== undefined) updateData.fatGrams = Number(fatGrams);
    if (fiberGrams !== undefined) updateData.fiberGrams = Number(fiberGrams);
    if (sodiumMg !== undefined) updateData.sodiumMg = Number(sodiumMg);
    if (waterMl !== undefined) updateData.waterMl = Number(waterMl);

    const goals = await db.dietGoals.upsert({
      where: { userId },
      create: createData,
      update: updateData // Prisma accepts Partial<DietGoalsUpdateInput> so missing keys are fine
    });

    res.json({ success: true, data: goals });
  } catch (error) {
    console.error('Update goals error:', error);
    res.status(500).json({ success: false, error: { message: 'Failed to update goals' } });
  }
};

export const calculateTDEE = (req: Request, res: Response) => {
    // Mifflin-St Jeor Equation
    const { weightKg, heightCm, age, gender, activityLevel } = req.body;
    
    if (!weightKg || !heightCm || !age || !gender || !activityLevel) {
        res.status(400).json({ success: false, error: { message: 'Missing parameters' } });
        return;
    }

    let bmr = 10 * Number(weightKg) + 6.25 * Number(heightCm) - 5 * Number(age);
    if (gender === 'male') {
        bmr += 5;
    } else {
        bmr -= 161;
    }

    const activityMultipliers: Record<string, number> = {
        sedentary: 1.2,
        light: 1.375,
        moderate: 1.55,
        active: 1.725,
        very_active: 1.9
    };

    const multiplier = activityMultipliers[String(activityLevel)] || 1.2;
    const tdee = Math.round(bmr * multiplier);

    res.json({ success: true, data: { tdee, bmr } });
};
