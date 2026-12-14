// How VAB connects to its Supabase server.
//
// The publishable key is safe to ship inside the app: it can only do what the
// database's Row Level Security rules allow (for example, reading the list of
// constituencies). NEVER put the Supabase secret / service_role key in this
// file or anywhere in the app or on GitHub.

const String supabaseUrl = 'https://gfvffhoytyuhhrvsqxee.supabase.co';
const String supabasePublishableKey =
    'sb_publishable_5gWkI46QW3ZFUIejL8e8Sg_KPf4GdjC';

// The constituency this version of the app is launched for.
const String launchConstituencyCode = 'vemuru';
