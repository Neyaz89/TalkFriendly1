'use client';

/**
 * Custom Alert Dialog Component
 * Reusable modal for alerts and confirmations
 */

import React, { useState, createContext, useContext } from 'react';
import { AlertCircle, CheckCircle, XCircle, Info, X } from 'lucide-react';

interface AlertDialogContextType {
  showAlert: (options: AlertOptions) => void;
  showConfirm: (options: ConfirmOptions) => Promise<boolean>;
}

interface AlertOptions {
  title?: string;
  message: string;
  type?: 'success' | 'error' | 'warning' | 'info';
}

interface ConfirmOptions {
  title?: string;
  message: string;
  confirmText?: string;
  cancelText?: string;
  type?: 'danger' | 'warning' | 'info';
}

const AlertDialogContext = createContext<AlertDialogContextType | null>(null);

export function useAlertDialog() {
  const context = useContext(AlertDialogContext);
  if (!context) {
    throw new Error('useAlertDialog must be used within AlertDialogProvider');
  }
  return context;
}

interface AlertDialogState {
  isOpen: boolean;
  title: string;
  message: string;
  type: 'success' | 'error' | 'warning' | 'info';
  mode: 'alert' | 'confirm';
  confirmText: string;
  cancelText: string;
  onConfirm?: () => void;
  onCancel?: () => void;
}

export function AlertDialogProvider({ children }: { children: React.ReactNode }) {
  const [state, setState] = useState<AlertDialogState>({
    isOpen: false,
    title: '',
    message: '',
    type: 'info',
    mode: 'alert',
    confirmText: 'OK',
    cancelText: 'Cancel',
  });

  const showAlert = ({ title, message, type = 'info' }: AlertOptions) => {
    setState({
      isOpen: true,
      title: title || getDefaultTitle(type),
      message,
      type,
      mode: 'alert',
      confirmText: 'OK',
      cancelText: 'Cancel',
    });
  };

  const showConfirm = ({
    title,
    message,
    confirmText = 'Confirm',
    cancelText = 'Cancel',
    type = 'info',
  }: ConfirmOptions): Promise<boolean> => {
    return new Promise((resolve) => {
      setState({
        isOpen: true,
        title: title || 'Confirm Action',
        message,
        type: type === 'danger' ? 'error' : type === 'warning' ? 'warning' : 'info',
        mode: 'confirm',
        confirmText,
        cancelText,
        onConfirm: () => {
          setState((prev) => ({ ...prev, isOpen: false }));
          resolve(true);
        },
        onCancel: () => {
          setState((prev) => ({ ...prev, isOpen: false }));
          resolve(false);
        },
      });
    });
  };

  const handleClose = () => {
    if (state.mode === 'alert') {
      setState((prev) => ({ ...prev, isOpen: false }));
    } else if (state.onCancel) {
      state.onCancel();
    }
  };

  const handleConfirm = () => {
    if (state.onConfirm) {
      state.onConfirm();
    } else {
      setState((prev) => ({ ...prev, isOpen: false }));
    }
  };

  const getIcon = () => {
    switch (state.type) {
      case 'success':
        return <CheckCircle className="h-6 w-6 text-green-600" />;
      case 'error':
        return <XCircle className="h-6 w-6 text-red-600" />;
      case 'warning':
        return <AlertCircle className="h-6 w-6 text-yellow-600" />;
      default:
        return <Info className="h-6 w-6 text-blue-600" />;
    }
  };

  const getDefaultTitle = (type: string) => {
    switch (type) {
      case 'success':
        return 'Success';
      case 'error':
        return 'Error';
      case 'warning':
        return 'Warning';
      default:
        return 'Information';
    }
  };

  return (
    <AlertDialogContext.Provider value={{ showAlert, showConfirm }}>
      {children}

      {/* Modal */}
      {state.isOpen && (
        <>
          {/* Backdrop */}
          <div
            className="fixed inset-0 bg-black/50 z-50 animate-in fade-in duration-200"
            onClick={handleClose}
          />

          {/* Dialog */}
          <div className="fixed inset-0 z-50 flex items-center justify-center p-4 pointer-events-none">
            <div
              className="bg-white rounded-2xl shadow-2xl max-w-md w-full pointer-events-auto animate-in zoom-in-95 duration-200"
              onClick={(e) => e.stopPropagation()}
            >
              {/* Header */}
              <div className="flex items-start gap-4 p-6 pb-4">
                <div className="flex-shrink-0 mt-0.5">{getIcon()}</div>
                <div className="flex-1 min-w-0">
                  <h3 className="text-lg font-semibold text-gray-900 mb-1">
                    {state.title}
                  </h3>
                  <p className="text-sm text-gray-600 whitespace-pre-wrap">
                    {state.message}
                  </p>
                </div>
                <button
                  onClick={handleClose}
                  className="flex-shrink-0 p-1 rounded-lg hover:bg-gray-100 transition-colors"
                  aria-label="Close"
                >
                  <X className="h-5 w-5 text-gray-400" />
                </button>
              </div>

              {/* Footer */}
              <div className="flex items-center justify-end gap-3 px-6 py-4 bg-gray-50 rounded-b-2xl">
                {state.mode === 'confirm' && (
                  <button
                    onClick={state.onCancel}
                    className="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-lg hover:bg-gray-50 transition-colors"
                  >
                    {state.cancelText}
                  </button>
                )}
                <button
                  onClick={handleConfirm}
                  className={`px-4 py-2 text-sm font-medium text-white rounded-lg transition-colors ${
                    state.type === 'error'
                      ? 'bg-red-600 hover:bg-red-700'
                      : state.type === 'warning'
                      ? 'bg-yellow-600 hover:bg-yellow-700'
                      : state.type === 'success'
                      ? 'bg-green-600 hover:bg-green-700'
                      : 'bg-primary-600 hover:bg-primary-700'
                  }`}
                >
                  {state.confirmText}
                </button>
              </div>
            </div>
          </div>
        </>
      )}
    </AlertDialogContext.Provider>
  );
}
