/// Rough token count by model (for context window management).
int estimateTokenCount(String text, {String model = 'gemini-2.5-flash'}) {
  switch (model) {
    case 'gemini-2.5-flash':
      return (text.length / 4).ceil();
    default:
      return (text.length / 4).ceil();
  }
}
