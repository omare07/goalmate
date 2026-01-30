
import { describe, it, expect } from 'vitest';
import { foodParsingService } from '../../src/services/food-parsing.service';

describe('FoodParsingService', () => {
  it('should parse simple quantity and food name', async () => {
    const result = await foodParsingService.parse('2 eggs');
    expect(result).toHaveLength(1);
    expect(result[0]).toMatchObject({
      quantity: 2,
      foodName: 'egg', // singularized
    });
  });

  it('should parse quantity with unit', async () => {
    const result = await foodParsingService.parse('1 cup of milk');
    expect(result[0]).toMatchObject({
      quantity: 1,
      unit: 'cup',
      foodName: 'milk',
    });
  });

  it('should parse fractions', async () => {
    const result = await foodParsingService.parse('1/2 avocado');
    expect(result[0]).toMatchObject({
      quantity: 0.5,
      foodName: 'avocado',
    });
  });

  it('should parse mixed numbers', async () => {
    const result = await foodParsingService.parse('1 1/2 bananas');
    expect(result[0]).toMatchObject({
      quantity: 1.5,
      foodName: 'banana',
    });
  });

  it('should handle "a" or "an"', async () => {
    const result = await foodParsingService.parse('an apple');
    expect(result[0]).toMatchObject({
      quantity: 1,
      foodName: 'apple',
    });
  });

  it('should parse multiple items', async () => {
    const result = await foodParsingService.parse('2 eggs and 1 slice of toast');
    expect(result).toHaveLength(2);
    expect(result[0]).toMatchObject({ quantity: 2, foodName: 'egg' });
    expect(result[1]).toMatchObject({ quantity: 1, unit: 'slice', foodName: 'toast' });
  });

  it('should normalize units', async () => {
    const result = await foodParsingService.parse('100g chicken');
    expect(result[0]).toMatchObject({
      quantity: 100,
      unit: 'gram',
      foodName: 'chicken',
    });
  });
});
