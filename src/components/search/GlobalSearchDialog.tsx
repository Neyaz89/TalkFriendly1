'use client';

/**
 * Global Search Dialog
 * Unified search across users, communities, and listeners
 */

import { useState, useEffect, useCallback } from 'react';
import { Search, X, User, Users, Stethoscope, Loader2, MessageCircle, FileText, Heart, Activity, Radio, Calendar, Sparkles, UserPlus } from 'lucide-react';
import { useRouter } from 'next/navigation';
import { Avatar, AvatarFallback, AvatarImage } from '@/components/ui/avatar';

interface SearchResult {
  id: string;
  type: 'user' | 'community' | 'listener' | 'conversation' | 'post' | 'journal' | 'mood' | 'circle' | 'event' | 'affirmation';
  title: string;
  subtitle?: string;
  avatar?: string;
  url: string;
  date?: string;
}

interface GlobalSearchDialogProps {
  isOpen: boolean;
  onClose: () => void;
}

export default function GlobalSearchDialog({ isOpen, onClose }: GlobalSearchDialogProps) {
  const router = useRouter();
  const [query, setQuery] = useState('');
  const [results, setResults] = useState<SearchResult[]>([]);
  const [isLoading, setIsLoading] = useState(false);
  const [selectedIndex, setSelectedIndex] = useState(0);

  // Reset state when dialog opens/closes
  useEffect(() => {
    if (isOpen) {
      setQuery('');
      setResults([]);
      setSelectedIndex(0);
    }
  }, [isOpen]);

  // Debounced search
  useEffect(() => {
    if (!query.trim()) {
      setResults([]);
      return;
    }

    const timeoutId = setTimeout(async () => {
      try {
        setIsLoading(true);
        const response = await fetch(`/api/search?q=${encodeURIComponent(query)}`);
        
        if (!response.ok) {
          throw new Error('Search failed');
        }

        const data = await response.json();
        setResults(data.results || []);
        setSelectedIndex(0);
      } catch (error) {
        console.error('Search error:', error);
        setResults([]);
      } finally {
        setIsLoading(false);
      }
    }, 300);

    return () => clearTimeout(timeoutId);
  }, [query]);

  // Keyboard navigation
  const handleKeyDown = useCallback(
    (e: React.KeyboardEvent) => {
      if (e.key === 'Escape') {
        onClose();
      } else if (e.key === 'ArrowDown') {
        e.preventDefault();
        setSelectedIndex((prev) => (prev + 1) % results.length);
      } else if (e.key === 'ArrowUp') {
        e.preventDefault();
        setSelectedIndex((prev) => (prev - 1 + results.length) % results.length);
      } else if (e.key === 'Enter' && results.length > 0) {
        e.preventDefault();
        handleSelectResult(results[selectedIndex]);
      }
    },
    [results, selectedIndex, onClose]
  );

  const handleSelectResult = (result: SearchResult) => {
    router.push(result.url);
    onClose();
  };

  const getResultIcon = (type: string) => {
    switch (type) {
      case 'user':
        return <User className="h-4 w-4" />;
      case 'community':
        return <Users className="h-4 w-4" />;
      case 'listener':
        return <Stethoscope className="h-4 w-4" />;
      case 'conversation':
        return <MessageCircle className="h-4 w-4" />;
      case 'post':
        return <FileText className="h-4 w-4" />;
      case 'journal':
        return <FileText className="h-4 w-4" />;
      case 'mood':
        return <Activity className="h-4 w-4" />;
      case 'circle':
        return <Radio className="h-4 w-4" />;
      case 'event':
        return <Calendar className="h-4 w-4" />;
      case 'affirmation':
        return <Heart className="h-4 w-4" />;
      default:
        return <Search className="h-4 w-4" />;
    }
  };

  const getResultColor = (type: string) => {
    switch (type) {
      case 'user':
      case 'listener':
        return 'bg-blue-100 text-blue-600';
      case 'community':
      case 'circle':
        return 'bg-purple-100 text-purple-600';
      case 'conversation':
        return 'bg-green-100 text-green-600';
      case 'post':
        return 'bg-orange-100 text-orange-600';
      case 'journal':
        return 'bg-indigo-100 text-indigo-600';
      case 'mood':
        return 'bg-pink-100 text-pink-600';
      case 'event':
        return 'bg-red-100 text-red-600';
      case 'affirmation':
        return 'bg-yellow-100 text-yellow-600';
      default:
        return 'bg-gray-100 text-gray-600';
    }
  };

  const shouldShowAvatar = (type: string) => {
    return ['user', 'listener', 'conversation'].includes(type);
  };

  if (!isOpen) return null;

  return (
    <>
      {/* Backdrop */}
      <div
        className="fixed inset-0 bg-black/50 z-50 animate-in fade-in duration-200"
        onClick={onClose}
      />

      {/* Dialog */}
      <div className="fixed inset-0 z-50 flex items-start justify-center pt-[15vh] pointer-events-none">
        <div
          className="w-full max-w-2xl mx-4 bg-white rounded-2xl shadow-2xl pointer-events-auto animate-in zoom-in-95 duration-200"
          onClick={(e) => e.stopPropagation()}
        >
          {/* Search Input */}
          <div className="flex items-center gap-3 px-4 py-4 border-b border-border">
            <Search className="h-5 w-5 text-muted shrink-0" />
            <input
              type="text"
              placeholder="Search everything: users, messages, communities, events..."
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              onKeyDown={handleKeyDown}
              autoFocus
              className="flex-1 text-base outline-none placeholder:text-muted"
            />
            {isLoading && <Loader2 className="h-5 w-5 text-muted animate-spin shrink-0" />}
            <button
              onClick={onClose}
              className="p-1 rounded-lg hover:bg-secondary transition-colors shrink-0"
              aria-label="Close"
            >
              <X className="h-5 w-5 text-muted" />
            </button>
          </div>

          <div className="max-h-[60vh] overflow-y-auto">
            {!query.trim() ? (
              <div className="px-4 py-12 text-center">
                <div className="inline-flex items-center justify-center w-16 h-16 rounded-full bg-primary-50 mb-4">
                  <Search className="h-8 w-8 text-primary" />
                </div>
                <p className="text-muted text-sm">Start typing to search across all sections</p>
                <p className="text-muted text-xs mt-2">
                  Users • Listeners • Communities • Messages • Posts • Journal • Events & more
                </p>
              </div>
            ) : results.length === 0 && !isLoading ? (
              <div className="px-4 py-12 text-center text-muted text-sm">
                No results found for &quot;{query}&quot;
              </div>
            ) : (
              <div className="py-2">
                {results.map((result, index) => (
                  <button
                    key={`${result.type}-${result.id}`}
                    onClick={() => handleSelectResult(result)}
                    onMouseEnter={() => setSelectedIndex(index)}
                    className={`w-full flex items-center gap-3 px-4 py-3 text-left transition-colors ${
                      index === selectedIndex
                        ? 'bg-primary-50 border-l-2 border-primary'
                        : 'hover:bg-secondary border-l-2 border-transparent'
                    }`}
                  >
                    {/* Avatar or Icon */}
                    {shouldShowAvatar(result.type) ? (
                      <Avatar className="h-10 w-10 shrink-0">
                        <AvatarImage src={result.avatar} alt={result.title} />
                        <AvatarFallback>
                          {result.title
                            .split(' ')
                            .map((n) => n[0])
                            .join('')
                            .toUpperCase()
                            .slice(0, 2)}
                        </AvatarFallback>
                      </Avatar>
                    ) : (
                      <div className={`h-10 w-10 rounded-full flex items-center justify-center shrink-0 ${getResultColor(result.type)}`}>
                        {getResultIcon(result.type)}
                      </div>
                    )}

                    {/* Content */}
                    <div className="flex-1 min-w-0">
                      <div className="font-medium text-text truncate">{result.title}</div>
                      {result.subtitle && (
                        <div className="text-sm text-muted truncate">{result.subtitle}</div>
                      )}
                    </div>

                    {/* Type Badge */}
                    <div className="text-xs px-2 py-1 rounded-full bg-secondary text-muted capitalize shrink-0">
                      {result.type === 'conversation' ? 'message' : result.type}
                    </div>
                  </button>
                ))}
              </div>
            )}
          </div>

          {/* Footer Hint */}
          <div className="px-4 py-3 border-t border-border bg-secondary/30 text-xs text-muted flex items-center justify-between rounded-b-2xl">
            <div className="flex items-center gap-4">
              <span className="flex items-center gap-1">
                <kbd className="px-1.5 py-0.5 rounded bg-white border border-border text-[10px] font-mono">
                  ↑↓
                </kbd>
                Navigate
              </span>
              <span className="flex items-center gap-1">
                <kbd className="px-1.5 py-0.5 rounded bg-white border border-border text-[10px] font-mono">
                  Enter
                </kbd>
                Select
              </span>
            </div>
            <span className="flex items-center gap-1">
              <kbd className="px-1.5 py-0.5 rounded bg-white border border-border text-[10px] font-mono">
                Esc
              </kbd>
              Close
            </span>
          </div>
        </div>
      </div>
    </>
  );
}
