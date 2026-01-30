
import { FoodItem } from '../types/index.js';

export class NutrientCalculationService {
  // Conversion factors to GRAMS
  private static UNIT_TO_GRAMS: Record<string, number> = {
    'g': 1,
    'gram': 1,
    'kg': 1000,
    'kilogram': 1000,
    'oz': 28.3495,
    'ounce': 28.3495,
    'lb': 453.592,
    'pound': 453.592,
    'mg': 0.001,
    'milligram': 0.001,
  };

  // Volume conversions (assuming density of water approx)
  private static UNIT_TO_ML: Record<string, number> = {
    'ml': 1,
    'l': 1000,
    'liter': 1000,
    'cup': 236.588,
    'tsp': 4.92892,
    'tbsp': 14.7868,
    'tablespoon': 14.7868,
    'teaspoon': 4.92892,
    'fl oz': 29.5735,
    'pint': 473.176,
    'quart': 946.353,
    'gallon': 3785.41,
  };

  /**
   * Convert any quantity/unit to grams if possible.
   * If volume, assumes density=1 (water) unless overridden.
   */
  convertToGrams(quantity: number, unit: string): number | null {
    const normUnit = unit.toLowerCase().trim();
    
    if (NutrientCalculationService.UNIT_TO_GRAMS[normUnit]) {
      return quantity * NutrientCalculationService.UNIT_TO_GRAMS[normUnit];
    }
    
    if (NutrientCalculationService.UNIT_TO_ML[normUnit]) {
      // Approximation: 1ml = 1g
      return quantity * NutrientCalculationService.UNIT_TO_ML[normUnit];
    }

    return null;
  }

  /**
   * Calculate nutrients for a specific serving amount based on reference food item
   */
  calculateNutrients(
    foodItem: Partial<FoodItem>,
    amount: number,
    unit: string
  ): { calories: number, protein: number, carbohydrates: number, fat: number } | null {
    if (!foodItem.servingSize || !foodItem.servingUnit) return null;

    // We need to convert (amount, unit) to the same basis as (foodItem.servingSize, foodItem.servingUnit)
    // Or convert both to grams.
    
    const inputGrams = this.convertToGrams(amount, unit);
    const refGrams = this.convertToGrams(foodItem.servingSize, foodItem.servingUnit);

    if (inputGrams !== null && refGrams !== null) {
      const ratio = inputGrams / refGrams;
      return {
        calories: (foodItem.calories || 0) * ratio,
        protein: (foodItem.protein || 0) * ratio,
        carbohydrates: (foodItem.carbohydrates || 0) * ratio,
        fat: (foodItem.fat || 0) * ratio,
      };
    }
    
    // Fallback: if units match
    if (unit.toLowerCase() === foodItem.servingUnit.toLowerCase()) {
        const ratio = amount / foodItem.servingSize;
        return {
            calories: (foodItem.calories || 0) * ratio,
            protein: (foodItem.protein || 0) * ratio,
            carbohydrates: (foodItem.carbohydrates || 0) * ratio,
            fat: (foodItem.fat || 0) * ratio,
        };
    }

    return null;
  }
}

export const nutrientCalculationService = new NutrientCalculationService();
