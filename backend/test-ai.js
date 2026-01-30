// Test AI Integration
// Quick test script to verify OpenRouter integration works

import { getAIProvider } from './src/services/ai/factory.js';
import { AI_TOOLS, buildPrompt } from './src/services/ai/prompts.js';

async function testAIIntegration() {
  console.log('🧪 Testing AI Integration...\n');

  try {
    const aiProvider = getAIProvider();
    console.log(`✅ AI Provider: ${aiProvider.getName()}`);
    console.log(`✅ Model: ${aiProvider.getDefaultModel()}\n`);

    // Test 1: Simple conversation
    console.log('📝 Test 1: Simple Greeting');
    const messages = [
      { role: 'system', content: buildPrompt() },
      { role: 'user', content: 'Hello! What can you help me with?' },
    ];

    const response1 = await aiProvider.chat(messages);
    console.log(`Response: ${response1.content}`);
    console.log(`Tokens: ${response1.tokensUsed ?? 'N/A'}`);
    console.log(`Model: ${response1.model ?? 'N/A'}\n`);

    // Test 2: Tool use - create a note
    console.log('📝 Test 2: Create Note with AI');
    const messages2 = [
      { role: 'system', content: buildPrompt() },
      { role: 'user', content: 'Remember that the team standup is every day at 9am' },
    ];

    const response2 = await aiProvider.chat(messages2, {}, AI_TOOLS);
    console.log(`Response: ${response2.content}`);
    if (response2.toolCalls && response2.toolCalls.length > 0) {
      console.log(`✅ Tool Calls: ${response2.toolCalls.length}`);
      response2.toolCalls.forEach((tc) => {
        console.log(`  - ${tc.name}: ${JSON.stringify(tc.arguments)}`);
      });
    }
    console.log(`Tokens: ${response2.tokensUsed ?? 'N/A'}\n`);

    // Test 3: Multi-intent
    console.log('📝 Test 3: Multi-Intent Detection');
    const messages3 = [
      { role: 'system', content: buildPrompt() },
      {
        role: 'user',
        content:
          'Add a note that John recommended the book 1984, and remind me to buy it tomorrow at 2pm',
      },
    ];

    const response3 = await aiProvider.chat(messages3, {}, AI_TOOLS);
    console.log(`Response: ${response3.content}`);
    if (response3.toolCalls && response3.toolCalls.length > 0) {
      console.log(`✅ Tool Calls: ${response3.toolCalls.length}`);
      response3.toolCalls.forEach((tc) => {
        console.log(`  - ${tc.name}: ${JSON.stringify(tc.arguments)}`);
      });
    }
    console.log(`Tokens: ${response3.tokensUsed ?? 'N/A'}\n`);

    console.log('✅ All tests passed successfully!');
  } catch (error) {
    console.error('❌ Error during testing:', error);
    process.exit(1);
  }
}

testAIIntegration();
