
import { FoodItem } from '../types/index.js';

interface OFFProduct {
  product_name?: string;
  brands?: string;
  serving_size?: string; // "30 g"
  serving_quantity?: string | number; // 30
  product_quantity_unit?: string; // "g" 
  nutriments?: {
    'energy-kcal_100g'?: number;
    'proteins_100g'?: number;
    'carbohydrates_100g'?: number;
    'fat_100g'?: number;
    'fiber_100g'?: number;
    'sodium_100g'?: number; // In grams
    [key: string]: any;
  };
  url?: string;
}

export class OpenFoodFactsService {
  private static BASE_URL = 'https://world.openfoodfacts.org';

  async searchProduct(query: string): Promise<Partial<FoodItem>[]> {
    try {
      const url = `${OpenFoodFactsService.BASE_URL}/cgi/search.pl?search_terms=${encodeURIComponent(
        query
      )}&search_simple=1&action=process&json=1&page_size=5`;
      
      const response = await fetch(url, {
        headers: {
          'User-Agent': 'GoalMate/1.0 (goalmate.ai)',
        },
      });

      if (!response.ok) {
        return [];
      }

      const data = await response.json() as any;
      if (!data.products) return [];

      return data.products.map((product: OFFProduct) => this.mapProductToFoodItem(product));
    } catch (error) {
      console.error('OpenFoodFacts search error:', error);
      return [];
    }
  }

  async getProductByBarcode(barcode: string): Promise<Partial<FoodItem> | null> {
    try {
      const url = `${OpenFoodFactsService.BASE_URL}/api/v0/product/${barcode}.json`;
      const response = await fetch(url, {
         headers: {
          'User-Agent': 'GoalMate/1.0 (goalmate.ai)',
        },
      });

      if (!response.ok) return null;

      const data = await response.json() as any;
      if (data.status === 1 && data.product) {
        return this.mapProductToFoodItem(data.product);
      }
      return null;
    } catch (error) {
      console.error('OpenFoodFacts barcode error:', error);
      return null;
    }
  }

  private mapProductToFoodItem(product: OFFProduct): Partial<FoodItem> {
    // extract nutrients per 100g/100ml
    const nutrients = product.nutriments || {};
    
    // Determine serving size
    let servingSize = 100;
    let servingUnit = 'g';

    if (product.serving_quantity) {
        servingSize = Number(product.serving_quantity);
    }
    
    // Attempt to parse unit from serving_size string if not explicit
    if (product.serving_size) {
        // e.g. "30 g", "2 biscuits (30g)"
        const match = product.serving_size.match(/(\d+(\.\d+)?)\s*([a-zA-Z]+)/);
        if (match) {
           // If we didn't get quanity from field, use this
           if (!product.serving_quantity) {
               servingSize = parseFloat(match[1] || '0');
           }
           servingUnit = match[3] || 'g';
        }
    } else if (product.product_quantity_unit) {
        servingUnit = product.product_quantity_unit;
    }

    // Nutrients in OFF are usually standard per 100g (suffix _100g).
    // Our FoodItem model stores "nutrients per servingSize".
    // So we must convert from 100g to servingSize.
    
    const ratio = servingSize / 100; 

    // Safety checks for NaN
    const safeMult = (val: number | undefined) => (val ? Number(val) * ratio : 0);

    // Sodium in OFF is usually grams. We want mg? 
    // Wait, DB schema says `sodium` (Float). Usually mg is standard for display but storage might be ambiguous.
    // GoalController uses `sodiumMg` in DietGoals.
    // Let's assume FoodItem `sodium` is MG to match `sodiumMg`.
    // OFF `sodium_100g` is in GRAMS. So * 1000 for mg.
    
    const sodiumGrams = nutrients['sodium_100g'] || 0;
    const sodiumMg = sodiumGrams * 1000 * ratio;

    return {
      name: product.product_name || 'Unknown Product',
      brand: product.brands || null,
      servingSize: servingSize,
      servingUnit: servingUnit,
      calories: safeMult(nutrients['energy-kcal_100g']),
      protein: safeMult(nutrients['proteins_100g']),
      carbohydrates: safeMult(nutrients['carbohydrates_100g']),
      fat: safeMult(nutrients['fat_100g']),
      fiber: safeMult(nutrients['fiber_100g']) || null,
      sodium: sodiumMg || null,
      
      source: 'openfoodfacts',
      sourceUrl: product.url || null,
    };
  }
}

export const openFoodFactsService = new OpenFoodFactsService();
