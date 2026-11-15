import { afterEach, describe, expect, it, vi } from 'vitest';
import { apiClient } from './api-client';

vi.mock('./config', () => ({ API_BASE_URL: '/api/v1' }));

describe('customer profile API', () => {
  afterEach(() => {
    apiClient.setAuthToken(null);
    vi.unstubAllGlobals();
  });

  it('fetches the signed-in customer profile from the Customer Service route', async () => {
    const customer = {
      id: 'customer-1',
      name: 'Alice',
      email: 'alice@example.com',
      phone: '5551234567',
      createdAt: '2026-11-13T00:00:00.000Z',
    };
    const fetchMock = vi.fn().mockResolvedValue({
      ok: true,
      status: 200,
      headers: { get: () => 'application/json' },
      json: async () => ({ success: true, data: customer }),
    });
    vi.stubGlobal('fetch', fetchMock);
    apiClient.setAuthToken('test-token');

    await expect(apiClient.getCustomerProfile()).resolves.toEqual({ customer });
    expect(fetchMock).toHaveBeenCalledWith(
      expect.stringMatching(/\/api\/v1\/customers\/me$/),
      expect.objectContaining({
        headers: expect.objectContaining({
          Authorization: 'Bearer test-token',
        }),
      })
    );
  });
});

describe('Gateway health API', () => {
  afterEach(() => {
    apiClient.setAuthToken(null);
    vi.unstubAllGlobals();
  });

  it('checks health at the same origin when the API base URL is relative', async () => {
    const fetchMock = vi.fn().mockResolvedValue({
      ok: true,
      status: 200,
      headers: { get: () => 'application/json' },
      json: async () => ({ status: 'UP' }),
    });
    vi.stubGlobal('fetch', fetchMock);

    await expect(apiClient.healthCheck()).resolves.toEqual({ status: 'UP' });

    expect(fetchMock).toHaveBeenCalledWith(
      `${window.location.origin}/health`,
      expect.objectContaining({ headers: expect.any(Object) }),
    );
  });
});
