
import { db } from '../config/index.js';
import { FoodItem } from '../types/index.js'; // This is the interface
import { openFoodFactsService } from './openfoodfacts.service.js';
import { foodParsingService } from './food-parsing.service.js';

export class FoodLookupService {
  /**
   * Search for food items using the waterfall strategy.
   * @param query Search query (e.g., "apple", "2 eggs")
   * @param limit limit per source
   */
  async search(query: string, limit = 5): Promise<any[]> {
    // 1. Check if it's a natural language query with quantity
    const parsed = await foodParsingService.parse(query);
    let searchQuery = query;
    if (parsed.length > 0 && parsed[0]) {
        searchQuery = parsed[0].foodName;
    }

    console.log(`Searching for: ${searchQuery}`);

    // 1. Local Database Lookup (Priority 1)
    const localResults = await db.foodItem.findMany({
      where: {
        name: {
          contains: searchQuery,
          mode: 'insensitive',
        },
      },
      take: limit,
      orderBy: {
        useCount: 'desc',
      },
    });

    if (localResults.length >= 3) {
      return localResults;
    }

    // 2. OpenFoodFacts Lookup (Priority 3)
    const offResults = await openFoodFactsService.searchProduct(searchQuery);
    
    // Combine results
    const combined = [
        ...localResults,
        ...offResults.map(r => ({ ...r, source: 'openfoodfacts' }))
    ];

    return combined.slice(0, limit * 2);
  }

  /**
   * Save a food item to local history (e.g. after selecting from OFF)
   */
  async saveToHistory(item: Partial<FoodItem>, userId?: string): Promise<any> {
    return db.foodItem.create({
      data: {
        name: item.name || 'Unknown',
        brand: item.brand || null,
        servingSize: item.servingSize || 100,
        servingUnit: item.servingUnit || 'g',
        calories: item.calories || 0,
        protein: item.protein || 0,
        carbohydrates: item.carbohydrates || 0,
        fat: item.fat || 0,
        fiber: item.fiber || null,
        sodium: item.sodium || null,
        source: item.source || 'manual',
        sourceUrl: item.sourceUrl || null,
        userId: userId || null,
        useCount: 1,
        lastUsedAt: new Date(),
      }
    });
  }
}

export const foodLookupService = new FoodLookupService();
