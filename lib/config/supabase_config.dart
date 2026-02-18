class SupabaseConfig {
  static const String supabaseUrl = 'https://vsbayecqbdqihpyngdjr.supabase.co';
  
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZzYmF5ZWNxYmRxaWhweW5nZGpyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzE0MDE4NTQsImV4cCI6MjA4Njk3Nzg1NH0.cp4GMC5VJgTzL4FhAeGHZa-INAsah14QcRB48dR_wSk';
  
  static bool get isConfigured {
    return supabaseUrl != 'https://vsbayecqbdqihpyngdjr.supabase.co' && 
           supabaseAnonKey != 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZzYmF5ZWNxYmRxaWhweW5nZGpyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzE0MDE4NTQsImV4cCI6MjA4Njk3Nzg1NH0.cp4GMC5VJgTzL4FhAeGHZa-INAsah14QcRB48dR_wSk';
  
  }
}
