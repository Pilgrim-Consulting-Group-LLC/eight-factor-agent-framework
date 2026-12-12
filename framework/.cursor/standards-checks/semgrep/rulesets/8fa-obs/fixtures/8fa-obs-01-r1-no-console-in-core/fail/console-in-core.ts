// FAIL: direct console calls in _core/ bypass LoggerPort and redact.ts

export function badAdapter() {
  console.log('this leaks to stdout unredacted');
  console.error('error details:', { apiKey: 'sk-leaked-secret' });
  console.warn('some warning');
}
