import { configureStore } from '@reduxjs/toolkit';
import { describe, it, expect, beforeEach } from 'vitest';

import authReducer, { setUser, clearError } from './authSlice';

describe('authSlice', () => {
  let store: ReturnType<typeof configureStore>;

  beforeEach(() => {
    store = configureStore({
      reducer: {
        auth: authReducer,
      },
    });
  });

  it('should have initial state', () => {
    const state = store.getState().auth;
    expect(state.user).toBeNull();
    expect(state.session).toBeNull();
    expect(state.loading).toBe(false);
    expect(state.error).toBeNull();
    expect(state.isAuthenticated).toBe(false);
  });

  it('should set user', () => {
    const mockUser = {
      id: '123',
      email: 'test@example.com',
      created_at: new Date().toISOString(),
    };

    store.dispatch(setUser(mockUser as never));
    const state = store.getState().auth;

    expect(state.user).toEqual(mockUser);
    expect(state.isAuthenticated).toBe(true);
  });

  it('should clear error', () => {
    store.dispatch(clearError());
    const state = store.getState().auth;
    expect(state.error).toBeNull();
  });
});
