// PASS: using LoggerPort (injected) is the correct pattern
export function createAdapter(logger: LoggerPort) {
  logger.info('adapter created');
  logger.error('something went wrong', { context: 'test' });
}

// PASS: console is fine in test files (excluded by paths)
