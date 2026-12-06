/**
 * API Route: Global Search
 * GET /api/search
 * Searches across users, communities, and listeners
 */

import { NextRequest, NextResponse } from 'next/server';
import { createServerClient } from '@supabase/ssr';
import { cookies } from 'next/headers';

interface SearchResult {
  id: string;
  type: 'user' | 'community' | 'listener' | 'conversation' | 'post' | 'journal' | 'mood' | 'circle' | 'event' | 'affirmation';
  title: string;
  subtitle?: string;
  avatar?: string;
  url: string;
  date?: string;
}

export async function GET(request: NextRequest) {
  try {
    const searchParams = request.nextUrl.searchParams;
    const query = searchParams.get('q') || '';

    if (!query.trim()) {
      return NextResponse.json({ results: [] });
    }

    // Create Supabase client
    const cookieStore = await cookies();
    const supabase = createServerClient(
      process.env.NEXT_PUBLIC_SUPABASE_URL!,
      process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
      {
        cookies: {
          getAll() {
            return cookieStore.getAll();
          },
          setAll(cookiesToSet) {
            cookiesToSet.forEach(({ name, value, options }) =>
              cookieStore.set(name, value, options)
            );
          },
        },
      }
    );

    // Check authentication
    const { data: { user } } = await supabase.auth.getUser();

    if (!user) {
      return NextResponse.json(
        { error: 'Not authenticated' },
        { status: 401 }
      );
    }

    const results: SearchResult[] = [];

    // Search users (profiles)
    const { data: users } = await supabase
      .from('profiles')
      .select('id, username, full_name, avatar_url, profession')
      .neq('id', user.id) // Exclude current user
      .or(`username.ilike.%${query}%,full_name.ilike.%${query}%`)
      .limit(3);

    if (users) {
      users.forEach((profile) => {
        results.push({
          id: profile.id,
          type: 'user',
          title: profile.full_name || profile.username || 'Unknown User',
          subtitle: profile.profession || `@${profile.username || 'user'}`,
          avatar: profile.avatar_url || undefined,
          url: `/profile/${profile.id}`,
        });
      });
    }

    // Search communities
    const { data: communities } = await supabase
      .from('communities')
      .select('id, name, description, image_url, member_count')
      .or(`name.ilike.%${query}%,description.ilike.%${query}%`)
      .eq('privacy', 'public') // Only show public communities
      .limit(3);

    if (communities) {
      communities.forEach((community) => {
        results.push({
          id: community.id,
          type: 'community',
          title: community.name,
          subtitle: community.description || `${community.member_count || 0} members`,
          avatar: community.image_url || undefined,
          url: `/communities/${community.id}`,
        });
      });
    }

    // Search listeners
    const { data: listeners } = await supabase
      .from('listeners')
      .select('id, name, professional_title, avatar_url, specialization')
      .eq('verification_status', 'verified')
      .eq('is_available', true)
      .or(`name.ilike.%${query}%,professional_title.ilike.%${query}%,specialization.ilike.%${query}%`)
      .limit(3);

    if (listeners) {
      listeners.forEach((listener) => {
        results.push({
          id: listener.id,
          type: 'listener',
          title: listener.name,
          subtitle: listener.professional_title || listener.specialization || 'Professional Listener',
          avatar: listener.avatar_url || undefined,
          url: `/listeners/${listener.id}`,
        });
      });
    }

    // Search conversations (messages)
    const { data: conversations } = await supabase
      .from('conversations')
      .select(`
        id,
        last_message,
        updated_at,
        conversation_participants!inner(
          profiles!inner(id, full_name, username, avatar_url)
        )
      `)
      .or(`last_message.ilike.%${query}%`)
      .order('updated_at', { ascending: false })
      .limit(3);

    if (conversations) {
      conversations.forEach((conv: any) => {
        const participant = conv.conversation_participants?.[0]?.profiles;
        if (participant && participant.id !== user.id) {
          results.push({
            id: conv.id,
            type: 'conversation',
            title: participant.full_name || participant.username || 'Unknown',
            subtitle: conv.last_message || 'No messages yet',
            avatar: participant.avatar_url || undefined,
            url: `/messages?conversation=${conv.id}`,
            date: conv.updated_at,
          });
        }
      });
    }

    // Search feed posts
    const { data: posts } = await supabase
      .from('posts')
      .select('id, content, created_at, profiles!inner(id, full_name, username, avatar_url)')
      .ilike('content', `%${query}%`)
      .order('created_at', { ascending: false })
      .limit(3);

    if (posts) {
      posts.forEach((post: any) => {
        results.push({
          id: post.id,
          type: 'post',
          title: `Post by ${post.profiles.full_name || post.profiles.username}`,
          subtitle: post.content?.substring(0, 80) + (post.content?.length > 80 ? '...' : ''),
          avatar: post.profiles.avatar_url || undefined,
          url: `/feed?post=${post.id}`,
          date: post.created_at,
        });
      });
    }

    // Search journal entries
    const { data: journals } = await supabase
      .from('journal_entries')
      .select('id, title, content, created_at')
      .eq('user_id', user.id)
      .or(`title.ilike.%${query}%,content.ilike.%${query}%`)
      .order('created_at', { ascending: false })
      .limit(3);

    if (journals) {
      journals.forEach((journal) => {
        results.push({
          id: journal.id,
          type: 'journal',
          title: journal.title || 'Untitled Entry',
          subtitle: journal.content?.substring(0, 80) + (journal.content?.length > 80 ? '...' : ''),
          url: `/journal/${journal.id}`,
          date: journal.created_at,
        });
      });
    }

    // Search mood entries
    const { data: moods } = await supabase
      .from('mood_entries')
      .select('id, mood, notes, created_at')
      .eq('user_id', user.id)
      .or(`mood.ilike.%${query}%,notes.ilike.%${query}%`)
      .order('created_at', { ascending: false })
      .limit(3);

    if (moods) {
      moods.forEach((mood) => {
        results.push({
          id: mood.id,
          type: 'mood',
          title: `Mood: ${mood.mood || 'Unknown'}`,
          subtitle: mood.notes?.substring(0, 80) || 'No notes',
          url: `/moods?entry=${mood.id}`,
          date: mood.created_at,
        });
      });
    }

    // Search listening circles
    const { data: circles } = await supabase
      .from('listening_circles')
      .select('id, name, description, image_url, member_count')
      .or(`name.ilike.%${query}%,description.ilike.%${query}%`)
      .limit(3);

    if (circles) {
      circles.forEach((circle) => {
        results.push({
          id: circle.id,
          type: 'circle',
          title: circle.name,
          subtitle: circle.description || `${circle.member_count || 0} members`,
          avatar: circle.image_url || undefined,
          url: `/circles/${circle.id}`,
        });
      });
    }

    // Search events
    const { data: events } = await supabase
      .from('events')
      .select('id, title, description, image_url, start_time')
      .or(`title.ilike.%${query}%,description.ilike.%${query}%`)
      .gte('start_time', new Date().toISOString()) // Only future events
      .order('start_time', { ascending: true })
      .limit(3);

    if (events) {
      events.forEach((event) => {
        const eventDate = new Date(event.start_time).toLocaleDateString();
        results.push({
          id: event.id,
          type: 'event',
          title: event.title,
          subtitle: `${eventDate} - ${event.description?.substring(0, 50) || 'No description'}`,
          avatar: event.image_url || undefined,
          url: `/events/${event.id}`,
          date: event.start_time,
        });
      });
    }

    // Search affirmations
    const { data: affirmations } = await supabase
      .from('affirmations')
      .select('id, text, category, created_at')
      .or(`text.ilike.%${query}%,category.ilike.%${query}%`)
      .limit(3);

    if (affirmations) {
      affirmations.forEach((affirmation) => {
        results.push({
          id: affirmation.id,
          type: 'affirmation',
          title: affirmation.text?.substring(0, 60) + (affirmation.text?.length > 60 ? '...' : ''),
          subtitle: `Category: ${affirmation.category || 'General'}`,
          url: `/affirmations?id=${affirmation.id}`,
          date: affirmation.created_at,
        });
      });
    }

    // Sort results by relevance and recency
    // Priority: exact matches first, then by type, then by date
    results.sort((a, b) => {
      // Prioritize exact title matches
      const aExact = a.title.toLowerCase() === query.toLowerCase();
      const bExact = b.title.toLowerCase() === query.toLowerCase();
      if (aExact && !bExact) return -1;
      if (!aExact && bExact) return 1;

      // Then by type priority
      const typeOrder = { 
        user: 0, 
        listener: 1, 
        conversation: 2, 
        community: 3, 
        circle: 4,
        event: 5,
        post: 6, 
        journal: 7, 
        mood: 8, 
        affirmation: 9 
      };
      const typeCompare = typeOrder[a.type] - typeOrder[b.type];
      if (typeCompare !== 0) return typeCompare;

      // Finally by date (most recent first)
      if (a.date && b.date) {
        return new Date(b.date).getTime() - new Date(a.date).getTime();
      }
      return 0;
    });

    return NextResponse.json({ results: results.slice(0, 20) }); // Limit total results
  } catch (error) {
    console.error('Global search error:', error);
    return NextResponse.json(
      { error: 'Search failed', results: [] },
      { status: 500 }
    );
  }
}
