
import { Request, Response } from 'express';
import { foodLookupService } from '../services/food-lookup.service.js';
import { db } from '../config/index.js';

export const searchFoods = async (req: Request, res: Response) => {
  try {
    const { q } = req.query;
    if (!q || typeof q !== 'string') {
      res.status(400).json({ success: false, error: { message: 'Query parameter "q" is required' } });
      return;
    }
    
    const results = await foodLookupService.search(q, 10);
    res.json({ success: true, data: results });
  } catch (error) {
    console.error('Search error:', error);
    res.status(500).json({ success: false, error: { message: 'Failed to search foods' } });
  }
};

export const getFoodById = async (req: Request, res: Response) => {
  try {
    const id = req.params.id as string;
    if (!id) {
        res.status(400).json({ success: false, error: { message: 'ID required' } });
        return;
    }

    const food = await db.foodItem.findUnique({ where: { id } });
    
    if (!food) {
      res.status(404).json({ success: false, error: { message: 'Food not found' } });
      return;
    }
    
    res.json({ success: true, data: food });
  } catch (error) {
    res.status(500).json({ success: false, error: { message: 'Failed to get food' } });
  }
};

export const createCustomFood = async (req: Request, res: Response) => {
  try {
    // Assuming auth middleware populates req.user
    // const userId = req.user?.id;
    const userId = req.body.userId as string; // temporary fallback

    if (!userId) {
        res.status(400).json({ success: false, error: { message: 'User ID required' } });
        return;
    }

    const data = req.body;
    // validation would be good here
    
    // safe destructuring to avoid passing unknown fields or undefined userId
    const { name, brand, servingSize, servingUnit, calories, protein, carbohydrates, fat, fiber, sodium, sourceUrl } = data;

    const food = await db.foodItem.create({
      data: {
        name,
        brand,
        servingSize: Number(servingSize),
        servingUnit: String(servingUnit),
        calories: Number(calories),
        protein: Number(protein),
        carbohydrates: Number(carbohydrates),
        fat: Number(fat),
        fiber: fiber ? Number(fiber) : null,
        sodium: sodium ? Number(sodium) : null,
        source: 'manual',
        sourceUrl: sourceUrl || null,
        userId: userId, 
        useCount: 1,
        lastUsedAt: new Date(),
      }
    });

    res.status(201).json({ success: true, data: food });
  } catch (error) {
    console.error('Create food error:', error);
    res.status(500).json({ success: false, error: { message: 'Failed to create food' } });
  }
};
